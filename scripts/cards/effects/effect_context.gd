class_name EffectContext
extends RefCounted

var source: Combatant
var target: MapEntity
var deck: CombatDeck


func _init(source: Combatant, target: MapEntity = null, deck: CombatDeck = null) -> void:
	self.source = source
	self.target = target
	self.deck = deck
