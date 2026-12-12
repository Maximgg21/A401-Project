class_name DeckViewer
extends CanvasLayer

const CARD := preload("res://scenes/cards/card_view.tscn")
const CARD_SCALE := 0.6

@onready var title_label: Label = %TitleLabel
@onready var card_grid: GridContainer = %CardGrid
@onready var close_button: Button = %CloseButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # Works while paused
	layer = GameSettings.OVERLAY_LAYER
	close_button.pressed.connect(close)
	hide()


# Before the pause menu sees it
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func open(cards: Array[Card]) -> void:
	for child in card_grid.get_children():
		child.queue_free()
	for card in cards:
		_add_card(card)
	title_label.text = "Deck (%d cards)" % cards.size()
	get_tree().paused = true
	show()


func close() -> void:
	get_tree().paused = false
	hide()


func _add_card(card: Card) -> void:
	var holder := Control.new() # Takes the small size in the grid
	holder.custom_minimum_size = CardView.SIZE * CARD_SCALE
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view: CardView = CARD.instantiate()
	view.data = card.data
	view.scale = Vector2(CARD_SCALE, CARD_SCALE)
	view.pivot_offset = CardView.SIZE / 2
	view.position = (holder.custom_minimum_size - CardView.SIZE) / 2
	view.mouse_entered.connect(_on_card_entered.bind(view))
	view.mouse_exited.connect(_on_card_exited.bind(view))
	holder.add_child(view)
	card_grid.add_child(holder)


func _on_card_entered(view: CardView) -> void:
	view.set_hovered(true)


func _on_card_exited(view: CardView) -> void:
	view.set_hovered(false)
