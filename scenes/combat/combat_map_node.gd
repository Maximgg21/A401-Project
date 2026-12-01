class_name CombatMapNode
extends Node2D

@onready var map_renderer: MapRenderer = $MapRenderer
@onready var map_entities: MapEntities = $MapEntities


func load_map(map: CombatMap) -> void:
	map_renderer.render_map(map)
