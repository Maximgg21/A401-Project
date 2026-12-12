#this will handle things like the map, turn order, movement, attacks, and status effects
class_name CombatManager
extends Node2D

enum State {
	SETUP,
	PLAYER_TURN,
	ENEMY_TURN,
	WIN,
	LOSE, #these last two can perhaps be replaces with a more general 'cleaup' state
}

signal state_changed(new_state: State)
signal entity_placed(entity: MapEntity, cell: Vector2i)
signal entity_moved(entity: MapEntity, from: Vector2i, to: Vector2i)
signal entity_removed(entity: MapEntity, cell: Vector2i)
signal combat_ended(victory: bool)
signal reachable_changed(costs: Dictionary)
signal range_changed(cells: Array[Vector2i])
signal attacked(attacker: MapEntity, target: MapEntity)
signal hero_selection_changed(seleted: bool)
signal damage_dealt_changed(total: int)

var state: State = State.SETUP
var map: CombatMap
var entities: Array[MapEntity]
var hero: Hero
var deck: CombatDeck
var is_moving := false
var hero_selected
var damage_this_turn := 0

# lookup tables
var _cell_of: Dictionary[MapEntity, Vector2i] = { }
var _entity_at: Dictionary[Vector2i, MapEntity] = { }

var _pathfinder := CombatPathfinder.new()
var _costs: Dictionary[Vector2i, int] = { }
var _came_from: Dictionary[Vector2i, Vector2i] = { }


func _ready() -> void:
	deck = CombatDeck.new()
	hero = RunState.hero
	print("CombatManager._init, RunState.hero = ", RunState.hero, " | hero = ", hero)


func setup(new_map: CombatMap) -> void:
	map = new_map


func spawn_enemy(data: EnemyData, cell: Vector2i) -> Enemy:
	var enemy := Enemy.new(data)
	if not place_entity(enemy, cell):
		return null
	entities.append(enemy)
	return enemy


func end_turn() -> void:
	if state != State.PLAYER_TURN:
		return
	if state != State.PLAYER_TURN or is_moving:
		return
	_trigger_powers(PowerEffect.Trigger.TURN_END)
	if state != State.PLAYER_TURN:
		return # Won at end of turn
	deck.discard_all()
	_set_state(State.ENEMY_TURN)
	await _run_enemy_turn()
	# If combat ended during the enemy phase, state is VICTORY/DEFEAT.
	if state == State.ENEMY_TURN:
		start_turn()


func _run_enemy_turn() -> void:
	for e in get_enemies():
		if state != State.ENEMY_TURN:
			return
		e.start_turn()
		if e.will_summon():
			await _summon(e)
		else:
			await _move_and_attack(e)
		e.end_turn()


func _move_and_attack(e: Enemy) -> void:
	var path := _plan_move(e, hero, e.movement, e.enemy_data.attack_range)
	for cell in path:
		move_entity(e, cell)
	await get_tree().create_timer(0.3 + path.size() * MapEntities.MOVE_TIME).timeout
	if _distance(get_cell_of(e), get_cell_of(hero)) <= e.enemy_data.attack_range:
		attacked.emit(e, hero)
		# hit lands mid-swing
		await get_tree().create_timer(0.3).timeout
		hero.take_damage(e.get_damage())
		if state == State.ENEMY_TURN:
			_trigger_powers(PowerEffect.Trigger.WHEN_HIT, e)
		await get_tree().create_timer(0.35).timeout


func _summon(e: Enemy) -> void:
	## Raise minions on the closest free tiles
	var result := _pathfinder.find_reachable_tiles(map, get_cell_of(e), 3, e, _blocked_cells(e))
	var costs: Dictionary[Vector2i, int] = result.costs
	costs.erase(get_cell_of(e))
	var cells := costs.keys()
	cells.sort_custom(func(a, b): return costs[a] < costs[b])
	for i in mini(e.enemy_data.summon_count, cells.size()):
		spawn_enemy(e.enemy_data.summon, cells[i])
	await get_tree().create_timer(0.8).timeout


func start_turn() -> void:
	damage_this_turn = 0
	damage_dealt_changed.emit(damage_this_turn)
	hero.start_turn()
	_set_state(State.PLAYER_TURN)
	update_intents()
	deck.draw(5) # TODO: change default to a constant, probably in hero.gd
	_trigger_powers(PowerEffect.Trigger.TURN_START)

func start_combat() -> void:
	start_turn()


func play_card(card: Card, target: MapEntity = null) -> void:
	if state != State.PLAYER_TURN:
		return
	if card.data.needs_target():
		if (
			target == null or target.current_health == 0
			or target.team not in [MapEntity.Team.ENEMY, MapEntity.Team.NEUTRAL]
			or _distance(get_cell_of(hero), get_cell_of(target)) > card.data.target_range
		):
			ScreenShake.shake()
			return

	if hero.spend_energy(card.data.cost):
		# before a kill removes it
		if card.data.type == CardData.CardType.ATTACK and target:
			attacked.emit(hero, target)
		var context := EffectContext.new(hero, target, deck, self)
		var health_before := _hostile_health(target)
		for effect in card.data.effects:
			effect.apply(context)
		_record_damage(health_before - _hostile_health(target))
		if card.data.type == CardData.CardType.POWER:
			deck.exhaust(card)
		else:
			deck.discard_one(card)


func _trigger_powers(trigger: PowerEffect.Trigger, target: MapEntity = null) -> void:
	var health_before := _hostile_health()
	var context := EffectContext.new(hero, target, deck, self)
	for power in hero.powers:
		if power.trigger == trigger:
			power.activate(context)
	_record_damage(health_before - _hostile_health())


func _hostile_health(extra: MapEntity = null) -> int:
	var total := 0
	for e in entities:
		total += e.current_health
	if extra and extra != hero and extra not in entities:
		total += extra.current_health
	return total


func _record_damage(amount: int) -> void:
	if amount <= 0:
		return
	damage_this_turn += amount
	damage_dealt_changed.emit(damage_this_turn)


func _set_state(new_state: State) -> void:
	state = new_state
	if new_state != State.PLAYER_TURN:
		hero_selected = false
		hero_selection_changed.emit(false)
	state_changed.emit(new_state)
	refresh_reachable()


func get_enemies() -> Array[Enemy]:
	var result: Array[Enemy] = []
	for e in entities:
		if e is Enemy and not (e.current_health == 0):
			result.append(e)
	return result


# movement stuff
func get_cell_of(entity: MapEntity) -> Vector2i:
	return _cell_of.get(entity, Vector2i(-1, -1))


func get_entity_at(cell: Vector2i) -> MapEntity:
	return _entity_at.get(cell)


func can_enter(entity: MapEntity, cell: Vector2i) -> bool:
	if _entity_at.has(cell) or map.props.has(cell):
		return false
	# TODO: also reject chasm/bars (allow flying over chasms) using entity.movement_type
	return _is_floor(cell)


func _is_floor(cell: Vector2i) -> bool:
	if not map.in_bounds(cell):
		return false
	var tile := map.get_tile(cell)
	if tile == null or tile.type == null:
		return false
	return tile.type.render_type != MapTile.RenderType.WALL


func place_entity(entity: MapEntity, cell: Vector2i) -> bool:
	if not can_enter(entity, cell):
		push_error("Can't place %s at %s" % [entity, cell])
		return false
	_cell_of[entity] = cell
	_entity_at[cell] = entity
	entity.died.connect(_on_entity_died.bind(entity))
	entity_placed.emit(entity, cell)
	return true


func move_entity(entity: MapEntity, to: Vector2i) -> bool:
	if not _cell_of.has(entity) or not can_enter(entity, to):
		return false
	var from := _cell_of[entity]
	_entity_at.erase(from)
	_cell_of[entity] = to
	_entity_at[to] = entity
	entity_moved.emit(entity, from, to)
	return true


func remove_entity(entity: MapEntity) -> void:
	if not _cell_of.has(entity):
		return
	var cell := _cell_of[entity]
	_cell_of.erase(entity)
	_entity_at.erase(cell)
	entity_removed.emit(entity, cell)


func click_cell(cell: Vector2i) -> void:
	if state != State.PLAYER_TURN or is_moving:
		return
	if cell == get_cell_of(hero):
		set_hero_selected(not hero_selected) # click the hero again to deselect
	elif hero_selected and _costs.has(cell):
		move_hero(cell)
	else:
		set_hero_selected(false)


func set_hero_selected(value: bool) -> void:
	if hero_selected == value:
		return
	hero_selected = value
	hero_selection_changed.emit(value)
	refresh_reachable()


func _on_entity_died(entity: MapEntity) -> void:
	## Remove the dead entity from the map and check if the fight is over
	remove_entity(entity)
	if entity is Enemy and entity.enemy_data.summon:
		_kill_raised(entity.enemy_data.summon)
	if entity == hero:
		_end_combat(false)
	elif get_enemies().is_empty():
		_end_combat(true)
	else:
		update_intents()


# Minions fall with their master
func _kill_raised(minion: EnemyData) -> void:
	for e in get_enemies():
		if e.enemy_data == minion:
			e.take_damage(e.current_health + e.block)


func _end_combat(victory: bool) -> void:
	if state == State.WIN or state == State.LOSE:
		return
	_set_state(State.WIN if victory else State.LOSE)
	combat_ended.emit(victory)


func refresh_reachable() -> void:
	_costs = { }
	_came_from = { }
	if state == State.PLAYER_TURN and hero_selected and not is_moving:
		var start := get_cell_of(hero)
		var result := _pathfinder.find_reachable_tiles(
			map,
			start,
			hero.movement,
			hero,
			_blocked_cells(hero),
		)
		_costs = result.costs
		_came_from = result.came_from
		_costs.erase(start) # don't highlight the tile you're standing on
	reachable_changed.emit(_costs)


func _blocked_cells(except: MapEntity, planned: Dictionary = { }) -> Dictionary:
	var blocked := { }
	for entity in _cell_of:
		if entity != except:
			blocked[planned.get(entity, _cell_of[entity])] = true
	for cell in map.props:
		blocked[cell] = true
	return blocked


func move_hero(target: Vector2i) -> void:
	if state != State.PLAYER_TURN or is_moving or not _costs.has(target):
		return
	var path := _pathfinder.reconstruct_path(_came_from, get_cell_of(hero), target)
	var total := _costs[target]
	if path.is_empty() or not hero.spend_movement(total):
		return

	is_moving = true
	refresh_reachable() # hides the overlay while walking
	for cell in path:
		if not move_entity(hero, cell):
			break
	is_moving = false
	refresh_reachable()
	update_intents()


func update_intents() -> void:
	var planned := { } # where earlier enemies end up
	for e in get_enemies():
		if e.will_summon():
			planned[e] = get_cell_of(e)
			e.set_intent(Enemy.Intent.SUMMON)
			continue
		var path := _plan_move(e, hero, e.speed, e.enemy_data.attack_range, planned)
		var end_cell: Vector2i = get_cell_of(e) if path.is_empty() else path.back()
		planned[e] = end_cell
		if _distance(end_cell, get_cell_of(hero)) <= e.enemy_data.attack_range:
			e.set_intent(Enemy.Intent.ATTACK, path.size())
		else:
			e.set_intent(Enemy.Intent.MOVE, path.size())


func _plan_move(
	mover: Combatant,
	target: MapEntity,
	budget: int,
	reach: int,
	planned: Dictionary = { },
) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var start := get_cell_of(mover)
	# already in range
	if _distance(start, get_cell_of(target)) <= reach:
		return path
	# Search with no movement limit so walls don't trap it, then cut the path at the budget
	var blocked := _blocked_cells(mover, planned)
	var result := _pathfinder.find_reachable_tiles(map, start, 999, mover, blocked)
	var costs: Dictionary[Vector2i, int] = result.costs
	var goal := start
	var best := -1
	for cell in costs:
		if _distance(cell, get_cell_of(target)) <= reach and (best == -1 or costs[cell] < best):
			goal = cell
			best = costs[cell]
	if best == -1:
		goal = _closest_cell(costs, get_cell_of(target)) # no free tile in range

	for cell in _pathfinder.reconstruct_path(result.came_from, start, goal):
		if costs[cell] > budget:
			break
		path.append(cell)
	return path


func _closest_cell(costs: Dictionary[Vector2i, int], to: Vector2i) -> Vector2i:
	var result: Vector2i = costs.keys()[0]
	for cell in costs:
		var closer := _distance(cell, to) < _distance(result, to)
		var as_close := _distance(cell, to) == _distance(result, to)
		if closer or (as_close and costs[cell] < costs[result]):
			result = cell
	return result


func show_range(card: Card) -> void:
	var cells: Array[Vector2i] = []
	var start := get_cell_of(hero)
	var card_range := card.data.target_range
	for x in range(-card_range, card_range + 1):
		for y in range(-card_range, card_range + 1):
			var cell := start + Vector2i(x, y)
			if cell != start and _distance(start, cell) <= card_range and _is_floor(cell):
				cells.append(cell)
	reachable_changed.emit({ }) # hide the movement tiles while aiming
	range_changed.emit(cells)


func hide_range() -> void:
	var cells: Array[Vector2i] = []
	range_changed.emit(cells)
	refresh_reachable()


func _distance(a: Vector2i, b: Vector2i) -> int:
	var offset := a - b
	return absi(offset.x) + absi(offset.y)
