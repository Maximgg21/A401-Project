class_name CombatantView
extends CharacterBody2D

signal hovered(combatant: Combatant)
signal unhovered(combatant: Combatant)
signal clicked(combatant: Combatant)

var combatant: Combatant
var _health: int # for hit flash

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: HealthBar = %HealthBar


func setup(new_combatant: Combatant) -> void:
	input_pickable = true
	combatant = new_combatant
	combatant.health_changed.connect(_on_health_changed)
	combatant.died.connect(_on_died)
	_health = combatant.current_health
	_on_health_changed()
	sprite.sprite_frames = combatant.data.sprite


func _on_health_changed() -> void:
	if combatant.current_health < _health:
		_flash()
	_health = combatant.current_health
	health_bar.set_health(combatant.current_health, combatant.max_health)


func _flash() -> void:
	# hover uses modulate
	sprite.self_modulate = Color(1, 0.35, 0.35)
	create_tween().tween_property(sprite, "self_modulate", Color.WHITE, 0.3)


func _on_died() -> void:
	input_pickable = false
	sprite.modulate = Color.WHITE
	health_bar.hide()
	unhovered.emit(combatant)


func play_death() -> void:
	if sprite.sprite_frames.has_animation("death"):
		sprite.play("death")
		await sprite.animation_finished


func play_attack(target: Vector2) -> void:
	if not sprite.sprite_frames.has_animation("attack"):
		return
	face(target)
	sprite.play("attack")
	await sprite.animation_finished
	if combatant.current_health > 0:
		sprite.play("idle")


func face(target: Vector2) -> void:
	if target.x != global_position.x:
		sprite.flip_h = target.x < global_position.x


func play_walk(dir: Vector2) -> void:
	if combatant.current_health == 0:
		return
	sprite.play("idle" if dir == Vector2.ZERO else "run")
	if dir.x != 0:
		sprite.flip_h = dir.x < 0


func _mouse_enter() -> void:
	sprite.modulate = Color(1.4, 1.4, 1.4)
	hovered.emit(combatant)


func _mouse_exit() -> void:
	sprite.modulate = Color.WHITE
	unhovered.emit(combatant)


func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		# Combat._unhandled_input wpuld be able to see this otherwise
		clicked.emit(combatant)
