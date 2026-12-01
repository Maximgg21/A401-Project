class_name HealEffect
extends CardEffect

@export var amount: int = 6


func apply(context: EffectContext) -> void:
	context.source.heal(amount)


func get_description() -> String:
	return "Heal %d HP" % amount
