class_name Combatant
extends MapEntity

signal movement_changed
signal block_changed
signal powers_changed

#this represents enemies and allies
enum Movement {
	NONE,
	GROUND,
	WATER,
	FLYING,
}

var speed: int # How many movement do I gain every turn
var movement: int # How many tiles can I move
var block: int:
	set(value):
		block = value
		block_changed.emit()
var movement_type: Movement
var data: CombatantData
var strength: int # Bonus damage on attacks
var powers: Array[PowerEffect] = []


func _init(combatant_data: CombatantData = null) -> void:
	if !combatant_data:
		return
	data = combatant_data

	max_health = data.base_health
	current_health = max_health
	speed = data.base_speed
	movement = speed
	#if you want the hero to be able to fly/be a fish, set this using data instead
	movement_type = Movement.GROUND


func start_turn() -> void:
	movement = speed
	movement_changed.emit()
	block = 0


func take_damage(amount: int) -> void:
	if amount < block:
		block -= amount
	else:
		super(amount - block)
		block = 0


func gain_block(amount: int) -> void:
	block += amount


func spend_movement(amount: int) -> bool:
	if amount > movement:
		return false
	movement -= amount
	movement_changed.emit()
	return true


func gain_movement(amount: int) -> void:
	movement += amount
	movement_changed.emit()


func gain_speed(amount: int) -> void:
	speed += amount
	gain_movement(amount) # Counts this turn too
	powers_changed.emit()


func gain_strength(amount: int) -> void:
	strength += amount
	powers_changed.emit()


func add_power(power: PowerEffect) -> void:
	powers.append(power)
	powers_changed.emit()
