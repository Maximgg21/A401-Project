class_name MapScreen
extends Control

const COMBAT_PATH := "res://scenes/combat/combat.tscn"
const MAIN_MENU_PATH := "res://scenes/ui/main_menu.tscn"

@onready var map_view: MapView = %MapView
@onready var title_label: Label = %TitleLabel
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	map_view.room_chosen.connect(_on_room_chosen)
	menu_button.pressed.connect(_on_menu_pressed)
	map_view.show_map(RunState.map)
	if RunState.map.is_cleared():
		title_label.text = "Dungeon Cleared"


func _on_room_chosen(room: MapRoom) -> void:
	RunState.enter_room(room)
	get_tree().change_scene_to_file(COMBAT_PATH)


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
