class_name PowerRow
extends HBoxContainer

const STRENGTH_ICON := preload("res://assets/art/ui/sword.png")
const SPEED_ICON := preload("res://assets/art/cards/fleet_foot.png")
const FONT := preload("res://assets/fonts/Cinzel/Cinzel-Bold.ttf")

@export var icon_size := Vector2(36, 36)
@export var fill_color := Color("#0c1a3d")
@export var border_color := Color("#2d4f9e")

var _hero: Hero
var _tags := RegEx.create_from_string("\\[.+?\\]") # Colors in descriptions


func bind(hero: Hero) -> void:
	_hero = hero
	_hero.powers_changed.connect(_on_powers_changed)
	_on_powers_changed()


func _on_powers_changed() -> void:
	for child in get_children():
		child.queue_free()
	if _hero.strength > 0:
		var tooltip := "Strength\nAttacks deal +%d damage" % _hero.strength
		_add_icon(STRENGTH_ICON, tooltip, _hero.strength, true)
	var speed := _hero.speed - _hero.data.base_speed
	if speed > 0:
		_add_icon(SPEED_ICON, "Speed\nMove %d more tiles each turn" % speed, speed, true)
	var counts := { }
	for power in _hero.powers:
		counts[power] = counts.get(power, 0) + 1
	for power in counts:
		var text := _tags.sub(power.get_description(_hero), "", true)
		_add_icon(power.icon, "%s\n%s" % [power.name, text], counts[power])


func _add_icon(texture: Texture2D, tooltip: String, count: int, show_one := false) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_content_margin_all(2)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style)
	panel.tooltip_text = tooltip
	add_child(panel)

	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = icon_size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(icon)

	if count > 1 or show_one:
		var label := Label.new()
		label.text = str(count)
		label.set_anchors_preset(Control.PRESET_FULL_RECT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		label.add_theme_font_override("font", FONT)
		label.add_theme_font_size_override("font_size", 18)
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 6)
		icon.add_child(label)
