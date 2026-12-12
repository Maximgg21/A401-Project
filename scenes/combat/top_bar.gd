class_name TopBar
extends PanelContainer

const HEART_ICON := preload("res://assets/art/ui/heart.png")
const SWORD_ICON := preload("res://assets/art/ui/sword.png")
const DECK_ICON := preload("res://assets/art/ui/deck.png")
const DECK_VIEWER := preload("res://scenes/ui/deck_viewer.tscn")
const PIXEL_FONT_PATH := "res://assets/fonts/PressStart2P/PressStart2P-Regular.woff"
const FALLBACK_FONT := preload("res://assets/fonts/Cinzel/Cinzel-Bold.ttf")

const BAR_COLOR := Color("#0c1a3d")
const TRIM_COLOR := Color("#2d4f9e")
const HEALTH_COLOR := Color("#ff5a5a")
const DAMAGE_COLOR := Color("#ffd24a")
const DECK_COLOR := Color("#f1e2be")

const BAR_HEIGHT := 48
const FONT_SIZE := 16
const ICON_SCALE := 4

var _hero: Hero
var _health_label: Label
var _damage_label: Label
var _deck_button: Button
var _deck_viewer: DeckViewer


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	custom_minimum_size.y = BAR_HEIGHT
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)

	var style := StyleBoxFlat.new()
	style.bg_color = BAR_COLOR
	style.border_color = TRIM_COLOR
	style.border_width_bottom = 4
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	add_theme_stylebox_override("panel", style)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 56)
	add_child(row)

	_health_label = _add_stat(row, HEART_ICON, HEALTH_COLOR)
	_damage_label = _add_stat(row, SWORD_ICON, DAMAGE_COLOR)

	var spacer := Control.new() # Pushes the deck right
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	_deck_button = _add_deck_button(row)
	_deck_viewer = DECK_VIEWER.instantiate()
	add_child(_deck_viewer)


func bind(manager: CombatManager) -> void:
	_hero = manager.hero
	_hero.health_changed.connect(_on_health_changed)
	manager.damage_dealt_changed.connect(_on_damage_changed)
	_health_label.text = _health_text()
	_damage_label.text = str(manager.damage_this_turn)


func _add_stat(parent: Control, icon: Texture2D, color: Color) -> Label:
	var box := HBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	parent.add_child(box)

	var icon_rect := TextureRect.new()
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_rect.texture = icon
	icon_rect.custom_minimum_size = icon.get_size() * ICON_SCALE
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(icon_rect)

	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", _load_font())
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	box.add_child(label)
	return label


func _add_deck_button(parent: Control) -> Button:
	var button := Button.new()
	var empty := StyleBoxEmpty.new() # No padding, fits the bar
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, empty)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = "View your deck"
	button.text = str(RunState.deck.size())
	button.icon = _scaled(DECK_ICON)
	button.add_theme_constant_override("h_separation", 12)
	button.add_theme_color_override("icon_hover_color", Color(1.3, 1.3, 1.3))
	button.add_theme_font_override("font", _load_font())
	button.add_theme_font_size_override("font_size", FONT_SIZE)
	button.add_theme_color_override("font_color", DECK_COLOR)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_outline_color", Color.BLACK)
	button.add_theme_constant_override("outline_size", 6)
	button.pressed.connect(_on_deck_pressed)
	parent.add_child(button)
	return button


# Big pixel copy, buttons do not count stretched icons
func _scaled(texture: Texture2D) -> Texture2D:
	var image := texture.get_image()
	var size := image.get_size() * ICON_SCALE
	image.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(image)


func _load_font() -> Font:
	if ResourceLoader.exists(PIXEL_FONT_PATH):
		return load(PIXEL_FONT_PATH) as Font
	return FALLBACK_FONT


func _health_text() -> String:
	return "%d/%d" % [_hero.current_health, _hero.max_health]


func _on_health_changed() -> void:
	_health_label.text = _health_text()
	_pop(_health_label)


func _on_deck_pressed() -> void:
	_deck_button.text = str(RunState.deck.size())
	_deck_viewer.open(RunState.deck)


func _on_damage_changed(total: int) -> void:
	_damage_label.text = str(total)
	if total > 0:
		_pop(_damage_label)


func _pop(label: Label) -> void:
	label.pivot_offset = label.size / 2.0
	var tween := create_tween()
	tween.tween_property(label, "scale", Vector2(1.3, 1.3), 0.06)
	tween.tween_property(label, "scale", Vector2.ONE, 0.1)
