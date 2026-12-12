class_name MapRoom
extends RefCounted

enum Kind {
	FIGHT,
	REST,
}

var kind := Kind.FIGHT
var depth: int # Floor, 0 at the bottom
var column: int
var x: float # 0 to 1 across the floor
var template: RoomTemplate
var next: Array[MapRoom] = []


func get_title() -> String:
	if kind == Kind.REST:
		return "Rest Site"
	return template.resource_path.get_file().get_basename().capitalize()
