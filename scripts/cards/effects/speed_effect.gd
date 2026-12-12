class_name SpeedEffect
extends CardEffect

@export var amount: int = 2


func apply(context: EffectContext) -> void:
	context.source.gain_speed(amount)


func get_description(_source: Combatant = null) -> String:
	return "Gain %d speed" % amount
