class_name AreaDamageEffect
extends CardEffect

@export var amount: int = 5
@export var radius: int = 1


func apply(context: EffectContext) -> void:
	var center := context.manager.get_cell_of(context.source)
	for enemy in context.manager.get_enemies():
		var offset := context.manager.get_cell_of(enemy) - center
		if absi(offset.x) + absi(offset.y) <= radius:
			enemy.take_damage(amount + context.source.strength)


func get_description(source: Combatant = null) -> String:
	var damage := _number(amount, amount + (source.strength if source else 0))
	if radius == 1:
		return "Deal %s damage to every enemy next to you" % damage
	return "Deal %s damage to every enemy within %d tiles" % [damage, radius]
