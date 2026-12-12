extends Node

const STARTER_HERO: HeroData = preload("res://data/heroes/starter_hero.tres")
const ROOMS_DIR := "res://data/rooms/"

var rng := RandomNumberGenerator.new()
var deck: Array[Card]
var hero: Hero
var health: int # Carried from room to room
var room: RoomTemplate # Picked on the map
var map: RunMap
var map_room: MapRoom # Being fought


func _ready() -> void:
	if hero == null:
		start_run()


func start_run(custom_seed: int = -1) -> void:
	if custom_seed != -1:
		rng.seed = custom_seed
	else:
		rng.seed = randi()

	hero = Hero.new(STARTER_HERO)
	health = hero.max_health

	deck.clear()
	for card_data in hero.data.starting_deck.cards:
		deck.append(Card.new(card_data))

	map = RunMap.new(_load_rooms())
	map_room = null
	room = null
	print("RunState.start_run done, hero = ", hero)


# Fresh for a fight, keeps the run's health
func reset_hero() -> void:
	hero = Hero.new(hero.hero_data)
	hero.current_health = health


func enter_room(target: MapRoom) -> void:
	map_room = target
	room = target.template
	reset_hero()


func clear_room() -> void:
	if map_room and map_room not in map.path:
		map.path.append(map_room)
	health = hero.current_health


# One folder per tier
func _load_rooms() -> Dictionary[String, Array]:
	var rooms: Dictionary[String, Array] = { }
	for tier in RunMap.TIERS:
		if tier == RunMap.REST:
			continue
		var folder: String = ROOMS_DIR + tier + "/"
		rooms[tier] = []
		for file in ResourceLoader.list_directory(folder):
			if file.ends_with(".tres"):
				rooms[tier].append(load(folder + file))
	return rooms
