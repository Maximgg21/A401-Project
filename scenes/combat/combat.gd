class_name Combat
extends Node2D

const PAUSE_MENU := preload("res://scenes/ui/pause_menu.tscn")
const ENEMY_VIEW := preload("res://entities/enemies/enemy_view.tscn")
const DEFAULT_ENEMY := preload("res://data/enemies/orc.tres")

var rng := RunState.rng

@export var test_room: RoomTemplate
@export var manager: CombatManager
@export var renderer: CombatMapNode
@export var units: Node2D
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
	var hero_start = test_room.player_spawns[rng.randi_range(0, test_room.player_spawns.size() - 1)]

	var map := CombatMap.from_template(test_room)
	manager.setup(map)
	renderer.load_map(map)

	manager.place_entity(manager.hero, hero_start)

	var entities := renderer.map_entities
	entities.setup(manager, renderer.map_renderer)
	entities.bind_view(manager.hero, hero_view)
	overlay.setup(manager, renderer.map_renderer)
	_connect_view(hero_view)

	var enemies: Array[EnemyData] = test_room.enemies
	if enemies.is_empty():
		enemies = [DEFAULT_ENEMY] # room without a list

	var spawn_pool: Array[Vector2i] = test_room.enemy_spawns.duplicate()
	# duplication makes sure data is never shuffled
	_shuffle(spawn_pool)
	for data in enemies:
		if spawn_pool.is_empty():
			break
		var enemy: Enemy = null
		for i in spawn_pool.size():
			enemy = manager.spawn_enemy(data, spawn_pool[i])
			if enemy != null:
				spawn_pool.remove_at(i) # only delete a spawn that works
				break

		if enemy == null:
			continue
		var view: EnemyView = ENEMY_VIEW.instantiate()
		units.add_child(view)
		entities.bind_view(enemy, view)
		view.face(hero_view.global_position)
		_connect_view(view)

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


func _connect_view(view: CombatantView) -> void:
	view.hovered.connect(hud._on_target_hovered)
	view.unhovered.connect(hud._on_target_unhovered)
	view.hovered.connect(_on_hovered)
	view.unhovered.connect(_on_unhovered)


func _shuffle(arr: Array) -> void: # this is also used in combat_deck
	for i in range(arr.size() - 1, 0, -1): # Fisher–Yates shuffle
		var j: int = rng.randi_range(0, i)
		var temp = arr[j]
		arr[j] = arr[i]
		arr[i] = temp
