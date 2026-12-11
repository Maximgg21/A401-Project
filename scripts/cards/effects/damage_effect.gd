class_name DamageEffect
extends CardEffect

@export var amount: int
@export var upgraded: int
@export var hits: int = 1


func apply(context: EffectContext) -> void:
	for i in hits:
		context.target.take_damage(amount + context.source.strength)


func get_description() -> String:
	if hits > 1:
		return "Deal %d damage %d times" % [amount, hits]
	return "Deal %d damage" % amount


func needs_target() -> bool:
	return true
