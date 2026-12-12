class_name RoomSelect
extends Control

const ROOMS_DIR := "res://data/rooms/"
const COMBAT_PATH := "res://scenes/combat/combat.tscn"
const MAIN_MENU_PATH := "res://scenes/ui/main_menu.tscn"

@onready var room_list: VBoxContainer = %RoomList
@onready var back_button: Button = %BackButton


func _ready() -> void:
	for folder in ResourceLoader.list_directory(ROOMS_DIR):
		for file in ResourceLoader.list_directory(ROOMS_DIR + folder):
			if file.ends_with(".tres"):
				_add_room(ROOMS_DIR + folder + file)
	back_button.pressed.connect(_on_back_pressed)
	if room_list.get_child_count() > 0:
		(room_list.get_child(0) as Button).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()


func _add_room(path: String) -> void:
	var button := Button.new()
	button.text = path.get_file().get_basename().capitalize()
	button.custom_minimum_size.y = 44
	button.pressed.connect(_on_room_pressed.bind(path))
	room_list.add_child(button)


func _on_room_pressed(path: String) -> void:
	RunState.reset_hero()
	RunState.room = load(path)
	get_tree().change_scene_to_file(COMBAT_PATH)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_PATH)
