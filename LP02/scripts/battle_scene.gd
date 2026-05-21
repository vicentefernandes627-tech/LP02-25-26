extends Node3D

enum State {SELECTING_PLAYER, SELECTING_ACTION, SELECTING_TARGET, BATTLING}
var state: State = State.SELECTING_PLAYER

func _ready():
	$CanvasLayer/Panel.hide()
