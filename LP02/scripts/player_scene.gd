extends Node3D

var players: Array = []
var index: int = 0
var selected_players: Array = []
var is_selecting_player: bool = false
var input_cooldown: float = 0.2
var input_timer: float = 0.0
var battle_ended = false
const MAX_ATTACKERS: int = 3

func _ready():
	players = get_children()
	for i in players.size():
		players[i].position = Vector3(i*32, 0, 0)
	get_node("../EnemyGroup").next_player.connect(_on_enemy_group_next_player)
	get_node("../CanvasLayer").setup_party(players)
	for player in players:
		player.health_changed.connect(func(): get_node("../CanvasLayer").update_health(player))
		player.died.connect(func(): _on_player_died(player))

func _process(delta):
	if input_timer > 0:
		input_timer -= delta

	if get_node("..").state != get_node("..").State.SELECTING_PLAYER:
		return

	if Input.is_action_just_pressed("ui_down"):
		if index > 0 and input_timer <= 0:
			input_timer = input_cooldown
			index -= 1
			_move_cursor(index, index+1)
	if Input.is_action_just_pressed("ui_up"):
		if index < players.size() - 1 and input_timer <= 0:
			input_timer = input_cooldown
			index += 1
			_move_cursor(index, index-1)
	if Input.is_action_just_pressed("ui_accept"):
		if not index in selected_players and selected_players.size() < MAX_ATTACKERS and input_timer <= 0:
			input_timer = input_cooldown
			selected_players.append(index)
			players[index].focus()
			is_selecting_player = false
			get_node("..").state = get_node("..").State.SELECTING_ACTION
			get_node("../CanvasLayer").show_menu(players[index])

func _move_cursor(x, y):
	players[x].focus()
	if not y in selected_players:
		players[y].unfocus()

func start_selecting():
	is_selecting_player = true
	index = 0
	for i in players.size():
		if not i in selected_players:
			index = i
			break
	players[index].focus()
	get_node("..").state = get_node("..").State.SELECTING_PLAYER

func _on_enemy_group_next_player():
	if battle_ended:
		return
	if is_inside_tree():
		get_viewport().gui_release_focus()
		input_timer = input_cooldown
		if selected_players.size() < MAX_ATTACKERS:
			is_selecting_player = true
			get_node("..").state = get_node("..").State.SELECTING_PLAYER
			for i in players.size():
				if not i in selected_players:
					index = i
					players[index].focus()
					break

func _on_player_died(player):
	player.modulate = Color(0.5, 0.5, 0.5, 0.5)  # grey out dead players
	var all_dead = true
	for p in players:
		if p.health > 0:
			all_dead = false
			break
	if all_dead:
		battle_ended = true
		get_tree().change_scene_to_file("res://scenes/game_over.tscn")

func reset_selections():
	selected_players.clear()
	is_selecting_player = false
	for player in players:
		player.unfocus()
	if is_inside_tree():
		get_viewport().gui_release_focus()
		start_selecting()

func switch_focus(x, y):
	if not y in selected_players:
		players[y].unfocus()
	players[x].focus()
