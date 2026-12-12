class_name ResultScreen
extends Control

const CARD := preload("res://scenes/cards/card_view.tscn")
const CARDS_DIR := "res://data/cards/"
const MAP_PATH := "res://scenes/ui/map_screen.tscn"
const MAIN_MENU_PATH := "res://scenes/ui/main_menu.tscn"
const CHOICES := 3
const CARD_SCALE := 0.75
const UPGRADE_CHANCE := 0.1 # Per floor climbed

@onready var title_label: Label = %TitleLabel
@onready var subtitle_label: Label = %SubtitleLabel
@onready var rewards: Control = %Rewards
@onready var card_row: HBoxContainer = %CardRow
@onready var skip_button: Button = %SkipButton
@onready var retry_button: Button = %RetryButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	skip_button.pressed.connect(_change_scene.bind(MAP_PATH))
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_change_scene.bind(MAIN_MENU_PATH))


func open(victory: bool) -> void:
	title_label.text = "Victory" if victory else "Defeat"
	subtitle_label.text = "Choose a card for your deck" if victory else "Your hero has fallen"
	rewards.visible = victory
	skip_button.visible = victory
	retry_button.visible = not victory
	menu_button.visible = not victory
	if victory:
		RunState.clear_room()
	if victory and RunState.map.is_cleared():
		_show_cleared()
	elif victory:
		for data in _pick_rewards():
			_add_choice(data)
	show()


# Boss beaten, run over
func _show_cleared() -> void:
	title_label.text = "Dungeon Cleared"
	subtitle_label.text = "The master of the dungeon has fallen"
	rewards.hide()
	skip_button.hide()
	menu_button.show()


func _pick_rewards() -> Array[CardData]:
	var pool: Array[CardData] = []
	for file in ResourceLoader.list_directory(CARDS_DIR):
		if file.ends_with(".tres"):
			pool.append(load(CARDS_DIR + file))
	var chance := 0.0
	if RunState.map_room:
		chance = RunState.map_room.depth * UPGRADE_CHANCE
	var picks: Array[CardData] = []
	while picks.size() < CHOICES and not pool.is_empty():
		var data: CardData = pool.pop_at(RunState.rng.randi_range(0, pool.size() - 1))
		if data.upgrade and RunState.rng.randf() < chance:
			data = data.upgrade
		picks.append(data)
	return picks


func _add_choice(data: CardData) -> void:
	var holder := Control.new() # Takes the small size in the row
	holder.custom_minimum_size = CardView.SIZE * CARD_SCALE
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view: CardView = CARD.instantiate()
	view.data = data
	view.scale = Vector2(CARD_SCALE, CARD_SCALE)
	view.pivot_offset = CardView.SIZE / 2 # Hover grows from the middle
	view.position = (holder.custom_minimum_size - CardView.SIZE) / 2
	view.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	view.mouse_entered.connect(view.set_hovered.bind(true))
	view.mouse_exited.connect(view.set_hovered.bind(false))
	view.gui_input.connect(_on_choice_input.bind(data))
	holder.add_child(view)
	card_row.add_child(holder)


func _on_choice_input(event: InputEvent, data: CardData) -> void:
	var mouse := event as InputEventMouseButton
	if mouse and mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
		RunState.deck.append(Card.new(data))
		_change_scene(MAP_PATH)


func _on_retry_pressed() -> void:
	RunState.reset_hero()
	get_tree().reload_current_scene()


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
