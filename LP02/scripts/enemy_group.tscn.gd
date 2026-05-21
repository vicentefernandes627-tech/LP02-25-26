extends Node3D

var enemies: Array = []
var is_battling: bool = false
var index: int = 0
var is_selecting_target: bool = false
var input_cooldown: float = 0.2
var input_timer: float = 0.0
var current_move: String = ""
var players_acted: int = 0
var battle_ended = false

signal next_player

@onready var choice = $"../CanvasLayer/Panel"
@onready var action_timer = $ActionTimer

func _ready():
	for child in get_children():
		if child is CharacterBody3D:
			enemies.append(child)
	for i in enemies.size():
		enemies[i].position = Vector3(i*16, 0, 0)
	get_node("../CanvasLayer").action_selected.connect(func(action_name): start_target_selection(action_name))
	get_node("../PlayerScene").call_deferred("start_selecting")
	get_node("../CanvasLayer").setup_enemies(enemies)
	for enemy in enemies:
		enemy.health_changed.connect(func(): get_node("../CanvasLayer").update_enemy_health(enemy))
		enemy.died.connect(func(): _on_enemy_died(enemy))

func _process(delta):
	if input_timer > 0:
		input_timer -= delta

	if not is_selecting_target:
		return

	if input_timer > 0:
		return

	if Input.is_action_just_pressed("ui_down"):
		if index > 0:
			input_timer = input_cooldown
			index -= 1
			switch_focus(index, index+1)
	if Input.is_action_just_pressed("ui_up"):
		if index < enemies.size() - 1:
			input_timer = input_cooldown
			index += 1
			switch_focus(index, index-1)
	if Input.is_action_just_pressed("ui_accept"):
		if input_timer <= 0:
			input_timer = input_cooldown
			var selected_target = enemies[index]
			is_selecting_target = false
			_reset_focus()
			await _execute_move(current_move, selected_target)
			players_acted += 1
			if players_acted >= 3:
				# all players have acted, enemy turn
				players_acted = 0
				await _enemy_turn()
				get_node("../PlayerScene").reset_selections()
			else:
				get_node("..").state = get_node("..").State.SELECTING_PLAYER
				emit_signal("next_player")

func _execute_move(move_key: String, target):
	if battle_ended:
		return
	var move_data = MoveDatabase.moves[move_key]
	var acting_players = get_node("../PlayerScene").players
	var selected = get_node("../PlayerScene").selected_players
	var player = acting_players[selected[players_acted]]
	
	if move_data["damage"] > 0 and target != null:
		target.take_damage(move_data["damage"])
	if move_data["healing"] > 0:
		player.health += move_data["healing"]
	if move_data["effect"] != "none" and target != null:
		target.apply_status(move_data["effect"], move_data["effect_damage"], move_data["effect_turns"])
	if battle_ended or not is_inside_tree():
		return
	action_timer.start(1)
	await action_timer.timeout

func _enemy_turn():
	get_node("..").state = get_node("..").State.BATTLING
	# process status effects
	for enemy in enemies:
		enemy.process_status()
	# enemies attack random players
	var players = get_node("../PlayerScene").players
	for enemy in enemies:
		if players.size() > 0:
			var target = players[randi() % players.size()]
			target.take_damage(20)  # placeholder damage
			if battle_ended or not is_inside_tree():
				return
			action_timer.start(1)
			await action_timer.timeout

func _on_enemy_died(enemy):
	enemy.hide()
	enemies.erase(enemy)
	if enemies.is_empty():
		battle_ended = true
		get_tree().change_scene_to_file("res://scenes/victory_scene.tscn")

func switch_focus(x, y):
	enemies[x].focus()
	enemies[y].unfocus()

func start_target_selection(action_name):
	if enemies.is_empty():
		return
	current_move = action_name
	is_selecting_target = true
	index = 0
	enemies[0].focus()
	get_node("..").state = get_node("..").State.SELECTING_TARGET

func _reset_focus():
	index = 0
	for enemy in enemies:
		enemy.unfocus()
