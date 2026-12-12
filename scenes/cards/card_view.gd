class_name CardView
extends Control

const SIZE := Vector2(220.0, 300.0)
const RARITY_COLORS := {
	# TODO: color the card by rarity
	CardData.CardRarity.COMMON: Color("6f776fff"),
	CardData.CardRarity.UNCOMMON: Color("5967a2ff"),
	CardData.CardRarity.RARE: Color("407f40ff"),
	CardData.CardRarity.LEGENDARY: Color("b66f12ff"),
	CardData.CardRarity.MYTHIC: Color("6e0f7aff"),
}

@export var upgraded_color := Color("#8cf08c") # Name of + cards
@export var data: CardData:
	set(value):
		data = value
		if is_node_ready():
			_refresh()

var card: Card:
	set(value):
		card = value
		if card:
			data = card.data
var source: Combatant: # Whose bonuses the numbers show
	set(value):
		source = value
		source.powers_changed.connect(_on_powers_changed)
		if is_node_ready():
			_refresh()

var _tween: Tween
var _base_z_index: int
var _base_angle: float
var _base_scale: Vector2
var _name_color: Color

@onready var _body: PanelContainer = %Body
@onready var _name_label: Label = %NameLabel
@onready var _description_label: RichTextLabel = %DescriptionLabel
@onready var _cost_label: Label = %CostLabel
@onready var _type_label: Label = %TypeLabel
@onready var _art: TextureRect = %Art


func _ready() -> void:
	custom_minimum_size = SIZE
	_base_z_index = z_index
	_base_angle = rotation
	_base_scale = scale
	_name_color = _name_label.get_theme_color("font_color")
	_refresh()


func _restart_tween() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()


func _refresh() -> void:
	_name_label.text = data.name
	var name_color := upgraded_color if data.upgraded else _name_color
	_name_label.add_theme_color_override("font_color", name_color)
	_description_label.text = data.get_description(source)
	_cost_label.text = str(data.cost)
	_type_label.text = CardData.CardType.find_key(data.type).capitalize()
	_art.texture = data.art


func _on_powers_changed() -> void:
	_refresh()


func set_hovered(hovered: bool):
	_restart_tween()
	if hovered:
		scale = _base_scale + Vector2(0.2, 0.2)
		z_index = 100
		rotation = 0.0
	else:
		_tween.tween_property(self, "scale", _base_scale, 0.2)
		z_index = _base_z_index
		rotation = _base_angle
