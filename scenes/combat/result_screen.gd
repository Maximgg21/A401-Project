class_name ResultScreen
extends Control

const CARD := preload("res://scenes/cards/card_view.tscn")
const CARDS_DIR := "res://data/cards/"
const ROOM_SELECT_PATH := "res://scenes/ui/room_select.tscn"
const MAIN_MENU_PATH := "res://scenes/ui/main_menu.tscn"
const CHOICES := 3

@onready var title_label: Label = %TitleLabel
@onready var subtitle_label: Label = %SubtitleLabel
@onready var rewards: Control = %Rewards
@onready var card_row: HBoxContainer = %CardRow
@onready var skip_button: Button = %SkipButton
@onready var retry_button: Button = %RetryButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	skip_button.pressed.connect(_change_scene.bind(ROOM_SELECT_PATH))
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
		for data in _pick_rewards():
			_add_choice(data)
	show()


func _pick_rewards() -> Array[CardData]:
	var pool: Array[CardData] = []
	for file in ResourceLoader.list_directory(CARDS_DIR):
		if file.ends_with(".tres"):
			pool.append(load(CARDS_DIR + file))
	var picks: Array[CardData] = []
	while picks.size() < CHOICES and not pool.is_empty():
		picks.append(pool.pop_at(RunState.rng.randi_range(0, pool.size() - 1)))
	return picks


func _add_choice(data: CardData) -> void:
	var view: CardView = CARD.instantiate()
	view.data = data
	view.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	view.mouse_entered.connect(view.set_hovered.bind(true))
	view.mouse_exited.connect(view.set_hovered.bind(false))
	view.gui_input.connect(_on_choice_input.bind(data))
	card_row.add_child(view)


func _on_choice_input(event: InputEvent, data: CardData) -> void:
	var mouse := event as InputEventMouseButton
	if mouse and mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
		RunState.deck.append(Card.new(data))
		_change_scene(ROOM_SELECT_PATH)


func _on_retry_pressed() -> void:
	RunState.reset_hero()
	get_tree().reload_current_scene()


func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
