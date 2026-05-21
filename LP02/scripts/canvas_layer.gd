extends CanvasLayer

signal action_selected(action_name)

var moves = ["attack1", "attack2", "item"]
var health_bars: Array = []
var enemy_health_bars: Array = []

func _ready():
	$Panel.hide()

func _on_action_pressed(action_name):
	action_selected.emit(action_name)
	$Panel.hide()

func show_menu(player):
	$Panel.show()
	var buttons = $Panel/Choice.get_children()
	for i in buttons.size():
		var move_key = player.moves[i]
		buttons[i].text = MoveDatabase.moves[move_key]["move_name"]
		# disconnect old signal and reconnect with correct move key
		if buttons[i].pressed.is_connected(_on_action_pressed):
			buttons[i].pressed.disconnect(_on_action_pressed)
		buttons[i].pressed.connect(func(): _on_action_pressed(move_key))
	$Panel/Choice.get_child(0).grab_focus()

func setup_party(players: Array):
	var container = $PartyPanel
	for child in container.get_children():
		child.queue_free()
	health_bars.clear()
	
	for player in players:
		var hbox = HBoxContainer.new()
		
		var name_label = Label.new()
		name_label.text = player.name
		name_label.custom_minimum_size = Vector2(80, 0)
		hbox.add_child(name_label)
		
		var bar = ProgressBar.new()
		bar.max_value = player.MAX_HEALTH
		bar.value = player.health
		bar.custom_minimum_size = Vector2(100, 20)
		hbox.add_child(bar)
		
		var hp_label = Label.new()
		hp_label.text = str(int(player.health)) + "/" + str(int(player.MAX_HEALTH))
		hbox.add_child(hp_label)
		
		container.add_child(hbox)
		health_bars.append({"bar": bar, "label": hp_label, "player": player})

func update_health(player):
	for entry in health_bars:
		if entry.player == player:
			entry.bar.value = player.health
			entry.label.text = str(int(player.health)) + "/" + str(int(player.MAX_HEALTH))

func setup_enemies(enemies: Array):
	var container = $EnemyPanel
	for child in container.get_children():
		child.queue_free()
	enemy_health_bars.clear()
	
	for enemy in enemies:
		var hbox = HBoxContainer.new()
		
		var name_label = Label.new()
		name_label.text = enemy.name
		name_label.custom_minimum_size = Vector2(80, 0)
		hbox.add_child(name_label)
		
		var bar = ProgressBar.new()
		bar.max_value = enemy.MAX_HEALTH
		bar.value = enemy.health
		bar.custom_minimum_size = Vector2(100, 20)
		hbox.add_child(bar)
		
		var hp_label = Label.new()
		hp_label.text = str(int(enemy.health)) + "/" + str(int(enemy.MAX_HEALTH))
		hbox.add_child(hp_label)
		
		container.add_child(hbox)
		enemy_health_bars.append({"bar": bar, "label": hp_label, "enemy": enemy})

func update_enemy_health(enemy):
	for entry in enemy_health_bars:
		if entry.enemy == enemy:
			entry.bar.value = enemy.health
			entry.label.text = str(int(enemy.health)) + "/" + str(int(enemy.MAX_HEALTH))
