class_name MapRenderer
extends Node2D

enum Shape {
	FILL,
	EDGE_V,
	EDGE_H,
	OUTER,
	INNER,
}

const RENDER_SCALE := 2

const SOUTH := Vector2i(0, 1) # S
const NORTH := Vector2i(0, -1)

const QUADRANTS := [
	{ "offset": Vector2i(0, 0), "v": Vector2i(0, -1), "h": Vector2i(-1, 0), "c": Vector2i(-1, -1) }, # NW
	{ "offset": Vector2i(1, 0), "v": Vector2i(0, -1), "h": Vector2i(1, 0), "c": Vector2i(1, -1) }, # NE
	{ "offset": Vector2i(0, 1), "v": Vector2i(0, 1), "h": Vector2i(-1, 0), "c": Vector2i(-1, 1) }, # SW
	{ "offset": Vector2i(1, 1), "v": Vector2i(0, 1), "h": Vector2i(1, 0), "c": Vector2i(1, 1) }, # SE
]

#which atlas tiles to draw, swap this for a different tileset
@export var skin: TileSkin = preload("res://data/tilesets/craftpix_skin.tres")

var map_tiles: Array[MapTile]
var map_width: int
var map_height: int
var props_layer := Node2D.new()

@onready var floor_layer: TileMapLayer = $Floor
@onready var close_wall_layer: TileMapLayer = $CloseWall
@onready var far_wall_layer: TileMapLayer = $FarWall
@onready var singleton_layer: TileMapLayer = $SingletonTiles


func _ready() -> void:
	if skin.tile_set:
		for layer in [floor_layer, close_wall_layer, far_wall_layer, singleton_layer]:
			layer.tile_set = skin.tile_set
	# above the far walls so torches show on the wall faces
	props_layer.name = "Props"
	props_layer.z_index = 3
	add_child(props_layer)


func render_map(new_map: CombatMap) -> void:
	floor_layer.clear()
	close_wall_layer.clear()
	far_wall_layer.clear()
	singleton_layer.clear()
	for prop in props_layer.get_children():
		prop.queue_free()

	map_tiles = new_map.tiles
	map_width = new_map.width
	map_height = new_map.height

	for y in range(new_map.height):
		for x in range(new_map.width):
			render_tile(Vector2i(x, y))
	for cell in new_map.props:
		render_prop(cell, new_map.props[cell])


func render_tile(pos: Vector2i) -> void:
	var tile := get_tile(pos)
	if tile == null or tile.type == null:
		return
	match tile.type.render_type:
		tile.RenderType.FLOOR:
			render_floor(pos, tile)
		tile.RenderType.WALL:
			render_wall(pos)
		tile.RenderType.SINGLETON:
			render_singleton(pos, tile)


func render_floor(pos: Vector2i, tile: MapTile):
	var base := pos * RENDER_SCALE
	for oy in RENDER_SCALE:
		for ox in RENDER_SCALE:
			var cell := base + Vector2i(ox, oy)
			if tile.type.terrain == MapTile.Terrain.STONE:
				floor_layer.set_cell(cell, skin.source_id, pick_floor(skin.stone_floor, skin.stone_details, cell))
			elif tile.type.terrain == MapTile.Terrain.WOOD:
				floor_layer.set_cell(cell, skin.wood_source, pick_floor(skin.wood_floor, skin.wood_details, cell))
			elif tile.type.terrain == MapTile.Terrain.WATER:
				floor_layer.set_cell(cell, skin.water_source, skin.water, skin.water_alternative)
	if tile.type.terrain != MapTile.Terrain.WATER:
		render_edges(pos)


# floor next to water or a chasm gets a raised edge, drawn over the water or chasm so its outside shows
func render_edges(pos: Vector2i) -> void:
	var base := pos * RENDER_SCALE
	for q in 4:
		var def: Dictionary = QUADRANTS[q]
		var cell: Vector2i = base + def.offset
		var water := get_shape(is_water(pos + def.v), is_water(pos + def.h), is_water(pos + def.c))
		var chasm := get_shape(is_chasm(pos + def.v), is_chasm(pos + def.h), is_chasm(pos + def.c))
		if water != Shape.FILL and not skin.shore_nw.is_empty():
			floor_layer.set_cell(cell, skin.water_source, skin.water, skin.water_alternative)
			singleton_layer.set_cell(cell, skin.water_source, skin.shore_piece(q, water))
		elif chasm != Shape.FILL and not skin.cliff_nw.is_empty():
			floor_layer.set_cell(cell, skin.source_id, skin.chasm)
			singleton_layer.set_cell(cell, skin.source_id, skin.cliff_piece(q, chasm))


func render_water(pos: Vector2i) -> void:
	var base := pos * RENDER_SCALE
	for oy in RENDER_SCALE:
		for ox in RENDER_SCALE:
			floor_layer.set_cell(base + Vector2i(ox, oy), skin.water_source, skin.water, skin.water_alternative)
	# the floor to the north is raised, so its side shows over the top of the water
	if is_floor(pos + NORTH) and not skin.shore_nw.is_empty():
		for ox in RENDER_SCALE:
			singleton_layer.set_cell(base + Vector2i(ox, 0), skin.water_source, skin.water_ledge)
	# the bottom row is never under a ledge, so ripples go there
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(pos)
	if rng.randf() < skin.ripple_chance:
		for i in skin.ripple.size():
			singleton_layer.set_cell(base + Vector2i(i, 1), skin.ripple_source, skin.ripple[i])


func pick_floor(plain: Vector2i, details: Array[Vector2i], cell: Vector2i) -> Vector2i:
	# seeded by the cell so the floor looks the same every time the map is drawn
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(cell)
	if details.is_empty() or rng.randf() > skin.detail_chance:
		return plain
	return details[rng.randi() % details.size()]


func render_prop(pos: Vector2i, scene: PackedScene) -> void:
	var prop: Node2D = scene.instantiate()
	props_layer.add_child(prop)
	prop.global_position = logical_to_global(pos)


func render_wall(pos: Vector2i) -> void:
	var base := pos * RENDER_SCALE
	var south_open := is_open(pos + SOUTH)
	var layer := far_wall_layer if is_floor(pos + SOUTH) else close_wall_layer
	# nothing south of the bottom row can see a face, so it's drawn low and doesn't cover the floor above
	var low := pos.y == map_height - 1

	# Cap: all four quadrants, raised above the footprint.
	for q in 4:
		var def: Dictionary = QUADRANTS[q]
		var shape := get_shape(is_open(pos + def.v), is_open(pos + def.h), is_open(pos + def.c))
		var offset := Vector2i.ZERO if low else skin.cap_offset
		layer.set_cell(base + def.offset + offset, skin.source_id, skin.wall_piece(q, shape))

	if low:
		return
	# the wall below is drawn low, so fill the footprint its cap used to cover
	if pos.y == map_height - 2 and not south_open:
		for q in 4:
			var def: Dictionary = QUADRANTS[q]
			var shape := Shape.EDGE_H if is_open(pos + def.h) else Shape.FILL
			layer.set_cell(base + def.offset, skin.source_id, skin.wall_piece(q, shape))
	# Face: fills the footprint, only where the south side is exposed.
	elif south_open:
		for ox in RENDER_SCALE:
			layer.set_cell(base + Vector2i(ox, 0), skin.source_id, skin.wall_face)
			layer.set_cell(base + Vector2i(ox, 1), skin.source_id, skin.wall_face_base)


func render_singleton(pos: Vector2i, tile: MapTile) -> void:
	var base := pos * RENDER_SCALE
	match tile.type.singleton:
		MapTile.Singleton.WATER:
			render_water(pos)
		MapTile.Singleton.CHASM:
			render_chasm(pos)
		MapTile.Singleton.BARS:
			#bars have transparent gaps, so put floor underneath
			render_floor(pos, tile)
			for q in 4:
				var def: Dictionary = QUADRANTS[q]
				singleton_layer.set_cell(base + def.offset, skin.bars_source, skin.iron_bars[q], skin.bars_alternative)


func render_chasm(pos: Vector2i) -> void:
	var base := pos * RENDER_SCALE
	for oy in RENDER_SCALE:
		for ox in RENDER_SCALE:
			floor_layer.set_cell(base + Vector2i(ox, oy), skin.source_id, skin.chasm)
	# the floor to the north is raised, so its side shows at the top of the chasm
	if is_floor(pos + NORTH) and not skin.cliff_nw.is_empty():
		for ox in RENDER_SCALE:
			singleton_layer.set_cell(base + Vector2i(ox, 0), skin.source_id, skin.cliff_face)


func logical_to_global(cell: Vector2i) -> Vector2:
	var tile_size := Vector2(floor_layer.tile_set.tile_size)
	var local := floor_layer.map_to_local(cell * RENDER_SCALE) \
			+ tile_size * (RENDER_SCALE - 1) * 0.5
	return floor_layer.to_global(local)


func global_to_logical(global_pos: Vector2) -> Vector2i:
	var c := floor_layer.local_to_map(floor_layer.to_local(global_pos))
	# floori, not integer division, so negative cells don't round toward zero
	return Vector2i(floori(c.x / float(RENDER_SCALE)), floori(c.y / float(RENDER_SCALE)))


func tile_pixel_size() -> Vector2:
	return Vector2(floor_layer.tile_set.tile_size) * RENDER_SCALE


func get_tile(pos: Vector2i) -> MapTile:
	if not in_bounds(pos):
		return null
	return map_tiles[pos.y * map_width + pos.x]


func in_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < map_width and pos.y >= 0 and pos.y < map_height


func is_floor(pos: Vector2i) -> bool:
	var t := get_tile(pos)
	return t != null and t.type != null and t.type.render_type == t.RenderType.FLOOR


func is_water(pos: Vector2i) -> bool:
	var t := get_tile(pos)
	return t != null and t.type != null and t.type.terrain == MapTile.Terrain.WATER


func is_chasm(pos: Vector2i) -> bool:
	var t := get_tile(pos)
	return t != null and t.type != null and t.type.singleton == MapTile.Singleton.CHASM


func is_open(pos: Vector2i) -> bool:
	if pos.y >= map_height:
		return true
	var t := get_tile(pos)
	return t != null and t.type != null and t.type.render_type != MapTile.RenderType.WALL


func get_shape(v_open: bool, h_open: bool, c_open: bool) -> int:
	if v_open and h_open:
		return Shape.OUTER # exposed on both sides: convex corner
	if v_open:
		return Shape.EDGE_V # exposed to the north/south only
	if h_open:
		return Shape.EDGE_H # exposed to the east/west only
	if c_open:
		return Shape.INNER # only the diagonal is open: concave notch
	return Shape.FILL


func map_global_rect() -> Rect2:
	var tile := tile_pixel_size()
	var top_left := logical_to_global(Vector2i.ZERO) - tile * 0.5
	return Rect2(top_left, Vector2(map_width, map_height) * tile)
