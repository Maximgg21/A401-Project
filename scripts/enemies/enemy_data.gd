class_name EnemyData
extends CombatantData

@export var damage: int = 5
@export var attack_range: int = 1 # 1 = melee
@export var armor: int = 0 # Block at the end of each turn
@export var rage: int = 0 # Damage gained each turn
@export var summon: EnemyData # Raised instead of attacking
@export var summon_count: int = 2
@export var summon_every: int = 0 # Turns, 0 = never
@export var size: float = 1.0 # Sprite scale
