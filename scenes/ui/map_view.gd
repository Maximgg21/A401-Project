class_name MapView
extends Control

signal room_chosen(room: MapRoom)

const FONT := preload("res://assets/fonts/Cinzel/Cinzel-Bold.ttf")
const RADIUS := 14.0
const LAST_RADIUS := 24.0
const PADDING := 40.0
const HOVER_GROW := 1.3
const PULSE := 0.12
const LINE_WIDTH := 3.0
const DASH := 8.0

@export var fill_color := Color("#0c1a3d")
@export var locked_color := Color(1, 1, 1, 0.3)
@export var open_color := Color("#ffd24a")
@export var cleared_color := Color("#d31d1d")
@export var boss_color := Color("#ff6a5a")
@export var font_size := 20
@export var rest_icon: Texture2D

var map: RunMap
var _choices: Array[MapRoom] = []
var _hovered: MapRoom
var _time := 0.0


func _ready() -> void:
	mouse_exited.connect(_on_mouse_exited)


func _process(delta: float) -> void:
	_time += delta
	if not _choices.is_empty():
		queue_redraw()


func show_map(run_map: RunMap) -> void:
	map = run_map
	_choices = map.choices()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_set_hovered(_room_at(event.position))
	var mouse := event as InputEventMouseButton
	if mouse and mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed and _hovered:
		room_chosen.emit(_hovered)


func _on_mouse_exited() -> void:
	_set_hovered(null)


func _draw() -> void:
	if map == null:
		return
	for rooms in map.floors:
		for room in rooms:
			for next in room.next:
				_draw_path(room, next)
	for rooms in map.floors:
		for room in rooms:
			_draw_room(room)
	_draw_boss_title(map.floors.back()[0])
	if _hovered and not _hovered.next.is_empty():
		_draw_title(_hovered)


func _draw_path(from: MapRoom, to: MapRoom) -> void:
	var a := _room_position(from)
	var b := _room_position(to)
	if map.walked(from, to):
		draw_line(a, b, cleared_color, LINE_WIDTH, true)
	elif to in _choices and from in map.path:
		draw_dashed_line(a, b, open_color, LINE_WIDTH, DASH)
	else:
		draw_dashed_line(a, b, locked_color, LINE_WIDTH, DASH)


func _draw_room(room: MapRoom) -> void:
	var center := _room_position(room)
	var radius := _radius(room)
	var inside := fill_color
	var outline := locked_color
	if room in map.path:
		inside = cleared_color
		outline = open_color
	elif room in _choices:
		outline = open_color
		radius *= 1.0 + PULSE * sin(_time * 4.0)
		if room == _hovered:
			radius *= HOVER_GROW
	draw_circle(center, radius, inside, true, -1, true)
	draw_circle(center, radius, outline, false, 3.0, true)
	if room.kind == MapRoom.Kind.REST and rest_icon:
		var corner := Vector2(radius, radius) * 1.3
		draw_texture_rect(rest_icon, Rect2(center - corner, corner * 2), false)
	if not map.path.is_empty() and room == map.path.back():
		draw_circle(center, radius + 6, open_color, false, 2.0, true) # You are here


func _draw_title(room: MapRoom) -> void:
	var title := room.get_title()
	var width := FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var at := _room_position(room) - Vector2(width / 2, _radius(room) * HOVER_GROW + 10)
	draw_string_outline(FONT, at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, Color.BLACK)
	draw_string(FONT, at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)


# Always shown, beside the circle
func _draw_boss_title(room: MapRoom) -> void:
	var title := room.get_title()
	var at := _room_position(room) + Vector2(_radius(room) * HOVER_GROW + 12, font_size / 3.0)
	draw_string_outline(FONT, at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, Color.BLACK)
	draw_string(FONT, at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, boss_color)


func _room_position(room: MapRoom) -> Vector2:
	var height := float(map.floors.size() - 1)
	var y := lerpf(size.y - PADDING, PADDING, room.depth / height)
	return Vector2(lerpf(PADDING, size.x - PADDING, room.x), y)


func _radius(room: MapRoom) -> float:
	return LAST_RADIUS if room.next.is_empty() else RADIUS


func _room_at(point: Vector2) -> MapRoom:
	for room in _choices:
		if point.distance_to(_room_position(room)) <= _radius(room) * HOVER_GROW:
			return room
	return null


func _set_hovered(room: MapRoom) -> void:
	if room == _hovered:
		return
	_hovered = room
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if room else CURSOR_ARROW
	queue_redraw()
