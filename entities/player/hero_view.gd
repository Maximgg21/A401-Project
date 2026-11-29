class_name HeroView
extends CombatantView

var hero: Hero


func setup(new_combatant: Combatant) -> void:
	super(new_combatant)
	hero = new_combatant as Hero
	sprite.play("idle_down")


func play_walk(dir: Vector2) -> void:
	if hero.current_health == 0:
		return
	_animate(dir)


func play_attack(target: Vector2) -> void:
	var facing := _facing(target - global_position)
	sprite.play("attack_" + facing)
	await sprite.animation_finished
	if hero.current_health > 0:
		sprite.play("idle_" + facing)


func _animate(dir: Vector2) -> void:
	var state := "idle" if dir == Vector2.ZERO else "walk"
	var facing := sprite.animation.trim_prefix("idle_").trim_prefix("walk_").trim_prefix("attack_")

	if dir != Vector2.ZERO:
		facing = _facing(dir)

	sprite.play("%s_%s" % [state, facing])


func _facing(dir: Vector2) -> String:
	if absf(dir.x) > absf(dir.y):
		sprite.flip_h = dir.x < 0
		return "side"
	return "down" if dir.y > 0 else "up"


func _refresh() -> void:
	pass
