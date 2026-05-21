extends CharacterBody3D

signal health_changed
signal died

@onready var _focus: Sprite3D = $Focus
@export var MAX_HEALTH: float = 100
@export var moves: Array = ["attack1", "attack2", "item"]  # each character has their own moves

var health: float = 0.0:
	set(value):
		health = value
		health_changed.emit()

func _ready():
	health = MAX_HEALTH

var status_effect: String = "none"
var status_turns: int = 0
var status_damage: float = 0.0

func focus():
	_focus.show()
	
func unfocus():
	_focus.hide()
	
func take_damage(value):
	health -= value
	if health <= 0:
		health = 0
		died.emit()

func apply_status(effect: String, damage: float, turns: int):
	status_effect = effect
	status_damage = damage
	status_turns = turns

func process_status():
	if status_turns > 0:
		take_damage(status_damage)
		status_turns -= 1
		if status_turns == 0:
			status_effect = "none"
