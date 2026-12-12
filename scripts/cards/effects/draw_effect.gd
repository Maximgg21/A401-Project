class_name DrawEffect
extends CardEffect

@export var amount: int = 2


func apply(context: EffectContext) -> void:
	context.deck.draw(amount)


func get_description(_source: Combatant = null) -> String:
	if amount == 1:
		return "Draw 1 card"
	return "Draw %d cards" % amount
