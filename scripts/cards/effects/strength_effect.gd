class_name StrengthEffect
extends CardEffect

@export var amount: int = 1


func apply(context: EffectContext) -> void:
	context.source.gain_strength(amount)


func get_description(_source: Combatant = null) -> String:
	return "Attacks deal +%d damage" % amount
