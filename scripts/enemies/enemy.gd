class_name Enemy
extends Combatant

signal intent_changed

enum Intent {
	MOVE,
	ATTACK,
	SUMMON,
}

var intent: Intent = Intent.MOVE
var intent_moves: int # tiles to walk next turn
var turns_taken: int
var enemy_data: EnemyData:
	# Convert parent's data: CombatantData into EnemyData
	get:
		return data as EnemyData


func _init(new_data: EnemyData) -> void:
	super(new_data)
	team = Team.ENEMY
	block = new_data.armor # Starts armored


func set_intent(new_intent: Intent, moves: int = 0) -> void:
	intent = new_intent
	intent_moves = moves
	intent_changed.emit()


func get_damage() -> int:
	return enemy_data.damage + strength


func will_summon() -> bool:
	var every := enemy_data.summon_every
	return enemy_data.summon != null and every > 0 and (turns_taken + 1) % every == 0


func end_turn() -> void:
	turns_taken += 1
	gain_block(enemy_data.armor)
	gain_strength(enemy_data.rage)
