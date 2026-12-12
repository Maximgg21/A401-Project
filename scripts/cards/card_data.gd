class_name CardData
extends Resource

enum CardType {
	ATTACK,
	SKILL,
	MOVE,
	POWER,
}
enum CardRarity {
	COMMON,
	UNCOMMON,
	RARE,
	LEGENDARY,
	MYTHIC,
}

@export var id: StringName
@export var name: String
@export var cost: int
@export var type: CardType
@export var rarity: CardRarity
@export var art: Texture2D
@export var upgraded: bool = false # This is the + copy
@export var upgrade: CardData # The + copy of this card
@export var target_range: int = 1

@export_group("Effects")
@export var effects: Array[CardEffect] = []
@export_multiline var description_override: String = ""


func needs_target() -> bool:
	return effects.any(
		func(effect):
			return effect.needs_target(),
	)


# Source adds its bonuses, like strength
func get_description(source: Combatant = null) -> String:
	if description_override:
		return description_override
	var lines: PackedStringArray = []
	for effect in effects:
		lines.append(effect.get_description(source))
	if needs_target():
		lines.append("Range %d" % target_range)
	return "\n".join(lines)
