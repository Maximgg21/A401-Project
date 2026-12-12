class_name RestSite
extends Control

const MAP_PATH := "res://scenes/ui/map_screen.tscn"
const CARD := preload("res://scenes/cards/card_view.tscn")
const HEAL_SHARE := 0.3 # Of max health
const CARD_SCALE := 0.6

@onready var health_label: Label = %HealthLabel
@onready var choices: Control = %Choices
@onready var rest_button: Button = %RestButton
@onready var upgrade_button: Button = %UpgradeButton
@onready var upgrade_panel: Control = %UpgradePanel
@onready var card_grid: GridContainer = %CardGrid
@onready var back_button: Button = %BackButton


func _ready() -> void:
	rest_button.pressed.connect(_on_rest_pressed)
	upgrade_button.pressed.connect(_on_upgrade_pressed)
	back_button.pressed.connect(_on_back_pressed)
	var hero := RunState.hero
	health_label.text = "%d/%d" % [hero.current_health, hero.max_health]
	rest_button.text = "Rest\nHeal %d HP" % _heal_amount()
	upgrade_button.disabled = _upgradable().is_empty()
	upgrade_panel.hide()


func _heal_amount() -> int:
	return roundi(RunState.hero.max_health * HEAL_SHARE)


# Cards that have a + copy
func _upgradable() -> Array[Card]:
	var cards: Array[Card] = []
	for card in RunState.deck:
		if card.data.upgrade:
			cards.append(card)
	return cards


func _on_rest_pressed() -> void:
	RunState.hero.heal(_heal_amount())
	_leave()


func _on_upgrade_pressed() -> void:
	choices.hide()
	upgrade_panel.show()
	for child in card_grid.get_children():
		child.queue_free()
	for card in _upgradable():
		_add_card(card)


func _on_back_pressed() -> void:
	upgrade_panel.hide()
	choices.show()


func _add_card(card: Card) -> void:
	var holder := Control.new() # Takes the small size in the grid
	holder.custom_minimum_size = CardView.SIZE * CARD_SCALE
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view: CardView = CARD.instantiate()
	view.data = card.data
	view.scale = Vector2(CARD_SCALE, CARD_SCALE)
	view.pivot_offset = CardView.SIZE / 2
	view.position = (holder.custom_minimum_size - CardView.SIZE) / 2
	view.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	view.mouse_entered.connect(_on_card_entered.bind(view, card))
	view.mouse_exited.connect(_on_card_exited.bind(view, card))
	view.gui_input.connect(_on_card_input.bind(card))
	holder.add_child(view)
	card_grid.add_child(holder)


# Preview the + copy
func _on_card_entered(view: CardView, card: Card) -> void:
	view.data = card.data.upgrade
	view.set_hovered(true)


func _on_card_exited(view: CardView, card: Card) -> void:
	view.data = card.data
	view.set_hovered(false)


func _on_card_input(event: InputEvent, card: Card) -> void:
	var mouse := event as InputEventMouseButton
	if mouse and mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
		RunState.deck[RunState.deck.find(card)] = Card.new(card.data.upgrade)
		_leave()


func _leave() -> void:
	RunState.clear_room()
	get_tree().change_scene_to_file(MAP_PATH)
