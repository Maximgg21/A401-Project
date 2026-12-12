class_name CardEffect
extends Resource

const MORE_COLOR := Color("#8cf08c") # Number raised by powers
const LESS_COLOR := Color("#ff6a5a")


func apply(_context: EffectContext) -> void:
	## Get context to know who targets who
	push_error("apply in card_effect.gd wasn't overriden")


func get_description(_source: Combatant = null) -> String:
	## Description of the card effect, with the source's bonuses
	push_error("No description provided")
	return ""


func needs_target() -> bool:
	## Card effect that needs a target for the card to be played
	return false


# Colors a number changed by powers
func _number(base: int, value: int) -> String:
	if value == base:
		return str(value)
	var color := MORE_COLOR if value > base else LESS_COLOR
	return "[color=#%s]%d[/color]" % [color.to_html(false), value]
