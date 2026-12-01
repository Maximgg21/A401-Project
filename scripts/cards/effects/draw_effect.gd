class_name DrawEffect
extends CardEffect

@export var amount: int = 2


func apply(context: EffectContext) -> void:
	context.deck.draw(amount)


func get_description() -> String:
	return "Draw %d cards" % amount
