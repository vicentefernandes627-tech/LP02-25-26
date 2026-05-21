extends Resource
class_name Move

@export var move_name: String = ""
@export var damage: float = 0.0
@export var healing: float = 0.0
@export var effect: String = ""  # "poison", "burn", "none"
@export var effect_damage: float = 0.0
@export var effect_turns: int = 0
@export var target_type: String = "enemy"  # "enemy", "ally", "self", "all_enemies", "all_allies"
