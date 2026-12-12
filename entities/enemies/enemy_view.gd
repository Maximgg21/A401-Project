class_name EnemyView
extends CombatantView

const FRAME_HEIGHT := 64.0

@export var attack_color := Color(1, 0.3, 0.3)
@export var move_color := Color(0.75, 0.75, 0.75)
@export var summon_color := Color(0.8, 0.45, 1)

var enemy: Enemy

@onready var intent_label: Label = %IntentLabel


func setup(new_combatant: Combatant) -> void:
	super(new_combatant)
	enemy = new_combatant as Enemy
	enemy.intent_changed.connect(_on_intent_changed)
	_on_intent_changed()
	sprite.play("idle")
	var size := enemy.enemy_data.size
	if size != 1.0:
		sprite.scale = Vector2(size, size)
		intent_label.position.y -= FRAME_HEIGHT * (size - 1) # Above the head


func _on_intent_changed() -> void:
	if enemy.intent == Enemy.Intent.ATTACK:
		intent_label.text = "ATK %d" % enemy.get_damage()
		intent_label.modulate = attack_color
	elif enemy.intent == Enemy.Intent.SUMMON:
		intent_label.text = "SUMMON"
		intent_label.modulate = summon_color
	else:
		intent_label.text = "MOVE %d" % enemy.intent_moves
		intent_label.modulate = move_color


func _on_died() -> void:
	super()
	intent_label.hide()
