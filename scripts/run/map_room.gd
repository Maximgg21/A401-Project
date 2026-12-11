class_name MapRoom
extends RefCounted

var depth: int # Floor, 0 at the bottom
var column: int
var x: float # 0 to 1 across the floor
var template: RoomTemplate
var next: Array[MapRoom] = []


func get_title() -> String:
	return template.resource_path.get_file().get_basename().capitalize()
