class_name PowerEffect
extends CardEffect

enum Trigger {
	TURN_START,
	TURN_END,
	WHEN_HIT,
}

const TRIGGER_TEXT := {
	Trigger.TURN_START: "Each turn",
	Trigger.TURN_END: "End of turn",
	Trigger.WHEN_HIT: "When an enemy hits you",
}

@export var name: String
@export var icon: Texture2D
@export var trigger: Trigger
@export var effects: Array[CardEffect] = []


func apply(context: EffectContext) -> void:
	context.source.add_power(self)


func activate(context: EffectContext) -> void:
	for effect in effects:
		effect.apply(context)


func get_description(source: Combatant = null) -> String:
	var lines: PackedStringArray = [TRIGGER_TEXT[trigger] + ":"]
	for effect in effects:
		lines.append(effect.get_description(source))
	return "\n".join(lines)
