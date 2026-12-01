class_name Combat
extends Node2D

const PAUSE_MENU := preload("res://scenes/ui/pause_menu.tscn")

@export var test_room: RoomTemplate
@export var manager: CombatManager
@export var renderer: CombatMapNode
@export var enemy_view: EnemyView
@export var hero_view: HeroView
@export var overlay: MovementOverlay
@export var hud: CombatHud
@export var camera: CombatCamera

var _hovered: Combatant
var _right_press_at: Vector2


func _ready() -> void:
	add_child(PAUSE_MENU.instantiate())
	if RunState.room:
		test_room = RunState.room
	# TODO: have this choose a spawn point in the template with rng
	var hero_start = test_room.player_spawns[0]
	var enemy_start = test_room.enemy_spawns[0]

	var map := CombatMap.from_template(test_room)
	manager.setup(map)
	renderer.load_map(map)

	manager.place_entity(manager.hero, hero_start)
	manager.place_entity(manager.enemy, enemy_start)

	var entities := renderer.map_entities
	entities.setup(manager, renderer.map_renderer)
	entities.bind_view(manager.hero, hero_view)
	entities.bind_view(manager.enemy, enemy_view)
	enemy_view.face(hero_view.global_position)
	overlay.setup(manager, renderer.map_renderer)

	enemy_view.hovered.connect(hud._on_target_hovered)
	enemy_view.unhovered.connect(hud._on_target_unhovered)
	hero_view.hovered.connect(hud._on_target_hovered)
	hero_view.unhovered.connect(hud._on_target_unhovered)
	for view in [hero_view, enemy_view]:
		view.hovered.connect(_on_hovered)
		view.unhovered.connect(_on_unhovered)

	camera.setup(renderer.map_renderer)

	manager.start_combat()


func _unhandled_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	if not mouse:
		return
	if mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
		# sprites reach into the tile above, so use hover, not the cell
		if _hovered == manager.hero:
			manager.click_cell(manager.get_cell_of(manager.hero))
		elif _hovered == null:
			var cell := renderer.map_renderer.global_to_logical(get_global_mouse_position())
			manager.click_cell(cell)
	elif mouse.button_index == MOUSE_BUTTON_RIGHT:
		# right drag pans the camera
		if mouse.pressed:
			_right_press_at = mouse.position
		elif mouse.position.distance_to(_right_press_at) < 4:
			manager.set_hero_selected(false)


func _on_hovered(combatant: Combatant) -> void:
	_hovered = combatant


func _on_unhovered(combatant: Combatant) -> void:
	if _hovered == combatant:
		_hovered = null
