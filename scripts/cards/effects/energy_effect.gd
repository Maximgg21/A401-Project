class_name EnergyEffect
extends CardEffect

@export var amount: int = 1


func apply(context: EffectContext) -> void:
	var hero := context.source as Hero
	if hero:
		hero.gain_energy(amount)


func get_description(_source: Combatant = null) -> String:
	return "Gain %d energy" % amount
