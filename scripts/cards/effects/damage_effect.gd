class_name DamageEffect
extends CardEffect

@export var amount: int
@export var hits: int = 1


func apply(context: EffectContext) -> void:
	for i in hits:
		context.target.take_damage(amount + context.source.strength)


func get_description(source: Combatant = null) -> String:
	var damage := _number(amount, amount + (source.strength if source else 0))
	if hits > 1:
		return "Deal %s damage %d times" % [damage, hits]
	return "Deal %s damage" % damage


func needs_target() -> bool:
	return true
