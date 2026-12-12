class_name RunMap
extends RefCounted

const FLOORS := 8
const REST := "rest"
# Room folder for each floor, a rest floor has no fights
const TIERS: Array[String] = ["easy", "easy", "normal", "normal", "hard", "hard", REST, "boss"]
const REST_FLOORS: Array[int] = [2, 3, 4] # Some rooms here are rest sites
const REST_CHANCE := 0.2
const COLUMNS := 5
const PATHS := 5 # Walks from bottom to top
const MAX_PARENTS := 2 # No big merges
const JITTER := 0.15 # Of a column

var floors: Array[Array] = [] # Of MapRoom, left to right
var path: Array[MapRoom] = [] # Cleared rooms, in order
var rng := RunState.rng

var _rooms: Dictionary[String, Array] # Tier to templates
var _grid: Array[Dictionary] = [] # Column to room, per floor


func _init(templates: Dictionary[String, Array]) -> void:
	_rooms = templates
	for depth in FLOORS - 1:
		_grid.append({ })
	var top := _new_room(FLOORS - 1, floori(COLUMNS / 2.0))
	top.x = 0.5

	var starts: Array[int] = []
	for i in PATHS:
		var column := _start_column(starts)
		starts.append(column)
		var room := _room_in(0, column)
		for depth in range(1, FLOORS - 1):
			column = _step(depth, column)
			room = _link(room, _room_in(depth, column))
		_link(room, top)

	for rooms in _grid:
		floors.append(_sorted(rooms))
	var last: Array[MapRoom] = [top]
	floors.append(last)
	_space_rests()


func choices() -> Array[MapRoom]:
	if path.is_empty():
		return floors[0]
	return path.back().next


func is_cleared() -> bool:
	return not path.is_empty() and path.back().next.is_empty()


func walked(from: MapRoom, to: MapRoom) -> bool:
	var i := path.find(from)
	return i != -1 and i + 1 < path.size() and path[i + 1] == to


# First two paths start apart
func _start_column(starts: Array[int]) -> int:
	var options: Array[int] = []
	for column in COLUMNS:
		var apart := starts.size() != 1 or column != starts[0]
		if apart and (_grid[0].has(column) or _has_way_up(0, column)):
			options.append(column)
	return options[rng.randi_range(0, options.size() - 1)]


func _step(depth: int, column: int) -> int:
	## Up, up-left or up-right
	var options: Array[int] = []
	var fallback: Array[int] = []
	for to in range(maxi(column - 1, 0), mini(column + 2, COLUMNS)):
		if _crosses(depth - 1, column, to):
			continue
		if _blocked(depth, column, to):
			fallback.append(to)
		else:
			options.append(to)
	if options.is_empty():
		options = fallback
	return options[rng.randi_range(0, options.size() - 1)]


# Joins a full room or walks into a trap
func _blocked(depth: int, from: int, to: int) -> bool:
	if _grid[depth].has(to):
		return _grid[depth][to] not in _grid[depth - 1][from].next and _is_full(depth, to)
	return not _has_way_up(depth, to)


# A new room here could still reach the top
func _has_way_up(depth: int, column: int) -> bool:
	if depth + 1 == _grid.size():
		return true
	for to in range(maxi(column - 1, 0), mini(column + 2, COLUMNS)):
		if _crosses(depth, column, to):
			continue
		if _grid[depth + 1].has(to):
			if not _is_full(depth + 1, to):
				return true
		elif _has_way_up(depth + 1, to):
			return true
	return false


# Would make an X with a neighbour's path
func _crosses(depth: int, from: int, to: int) -> bool:
	if from == to or not _grid[depth].has(to):
		return false
	for room in _grid[depth][to].next:
		if room.column == from:
			return true
	return false


func _is_full(depth: int, column: int) -> bool:
	var parents := 0
	for room in _grid[depth - 1].values():
		if _grid[depth][column] in room.next:
			parents += 1
	return parents >= MAX_PARENTS


func _room_in(depth: int, column: int) -> MapRoom:
	if not _grid[depth].has(column):
		_grid[depth][column] = _new_room(depth, column)
	return _grid[depth][column]


func _new_room(depth: int, column: int) -> MapRoom:
	var room := MapRoom.new()
	room.depth = depth
	room.column = column
	room.x = (column + 0.5 + rng.randf_range(-JITTER, JITTER)) / COLUMNS
	if _is_rest(depth):
		room.kind = MapRoom.Kind.REST
	else:
		room.template = _pick_template(depth)
	return room


func _is_rest(depth: int) -> bool:
	return TIERS[depth] == REST or (depth in REST_FLOORS and rng.randf() < REST_CHANCE)


# No rest site right after another
func _space_rests() -> void:
	for depth in REST_FLOORS:
		for room in floors[depth - 1]:
			if room.kind != MapRoom.Kind.REST:
				continue
			for child in room.next:
				if child.kind == MapRoom.Kind.REST and child.depth in REST_FLOORS:
					child.kind = MapRoom.Kind.FIGHT
					child.template = _pick_template(child.depth)


# Not one already on this floor
func _pick_template(depth: int) -> RoomTemplate:
	var pool: Array = _rooms[TIERS[depth]]
	var options: Array[RoomTemplate] = []
	for template in pool:
		if not _on_floor(depth, template):
			options.append(template)
	if options.is_empty():
		options.assign(pool)
	return options[rng.randi_range(0, options.size() - 1)]


func _on_floor(depth: int, template: RoomTemplate) -> bool:
	if depth >= _grid.size():
		return false
	for room in _grid[depth].values():
		if room.template == template:
			return true
	return false


func _link(from: MapRoom, to: MapRoom) -> MapRoom:
	if to not in from.next:
		from.next.append(to)
	return to


func _sorted(rooms: Dictionary) -> Array[MapRoom]:
	var columns := rooms.keys()
	columns.sort()
	var sorted: Array[MapRoom] = []
	for column in columns:
		sorted.append(rooms[column])
	return sorted
