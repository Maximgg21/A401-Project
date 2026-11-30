class_name TileSkin
extends Resource

# atlas tiles for MapRenderer

@export var tile_set: TileSet
@export var source_id: int = 0 # walls, stone floor and chasm

@export_group("Floors")
@export var stone_floor: Vector2i
@export var stone_details: Array[Vector2i] = []
@export var wood_floor: Vector2i
@export var wood_details: Array[Vector2i] = []
@export var wood_source: int = 0
@export_range(0.0, 1.0) var detail_chance := 0.15 # chance of a detail tile
@export var water: Vector2i
@export var water_source: int = 0
@export var water_alternative: int = 0

@export_group("Singletons")
@export var chasm: Vector2i
@export var iron_bars: Array[Vector2i] = [] # NW, NE, SW, SE; (-1, -1) = empty
@export var bars_source: int = 0
@export var bars_alternative: int = 0

@export_group("Walls")
@export var wall_face: Vector2i
@export var wall_face_base: Vector2i
@export var cap_offset := Vector2i(0, -2)
# indexed by MapRenderer.Shape
@export var wall_nw: Array[Vector2i] = []
@export var wall_ne: Array[Vector2i] = []
@export var wall_sw: Array[Vector2i] = []
@export var wall_se: Array[Vector2i] = []


@export_group("Shore")
# floor by water, indexed by Shape
@export var shore_nw: Array[Vector2i] = []
@export var shore_ne: Array[Vector2i] = []
@export var shore_sw: Array[Vector2i] = []
@export var shore_se: Array[Vector2i] = []
@export var water_ledge: Vector2i # floor's side above water
@export var ripple: Array[Vector2i] = [] # one ripple, left to right
@export var ripple_source: int = 0
@export_range(0.0, 1.0) var ripple_chance := 0.5

@export_group("Cliffs")
# floor by chasm, indexed by Shape
@export var cliff_nw: Array[Vector2i] = []
@export var cliff_ne: Array[Vector2i] = []
@export var cliff_sw: Array[Vector2i] = []
@export var cliff_se: Array[Vector2i] = []
@export var cliff_face: Vector2i # floor's side above chasm


func wall_piece(quadrant: int, shape: int) -> Vector2i:
	var pieces: Array[Vector2i] = [wall_nw, wall_ne, wall_sw, wall_se][quadrant]
	return pieces[shape]


func shore_piece(quadrant: int, shape: int) -> Vector2i:
	var pieces: Array[Vector2i] = [shore_nw, shore_ne, shore_sw, shore_se][quadrant]
	return pieces[shape]


func cliff_piece(quadrant: int, shape: int) -> Vector2i:
	var pieces: Array[Vector2i] = [cliff_nw, cliff_ne, cliff_sw, cliff_se][quadrant]
	return pieces[shape]
