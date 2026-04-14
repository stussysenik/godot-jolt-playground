extends Node3D

## Glue for the arena scene — forwards fighter/match signals into the HUD
## and pause/result UI. Holds zero gameplay logic of its own.

@onready var match_ctrl: MatchController = $MatchController
@onready var hud: HUD = $HUD
@onready var fighter1: Fighter = $Fighter1
@onready var fighter2: Fighter = $Fighter2
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var round_dialog: RoundDialog = $RoundDialog

func _ready() -> void:
	print("[Arena] Booting. physics_engine=%s" % ProjectSettings.get_setting("physics/3d/physics_engine"))
	fighter1.health_changed.connect(func(hp, mhp): hud.set_p1_health(hp, mhp))
	fighter2.health_changed.connect(func(hp, mhp): hud.set_p2_health(hp, mhp))
	match_ctrl.round_started.connect(_on_round_started)
	match_ctrl.round_ended.connect(_on_round_ended)
	match_ctrl.match_ended.connect(_on_match_ended)
	hud.set_p1_health(Fighter.MAX_HEALTH, Fighter.MAX_HEALTH)
	hud.set_p2_health(Fighter.MAX_HEALTH, Fighter.MAX_HEALTH)
	hud.set_wins(0, 0)
	hud.set_time(MatchController.ROUND_TIME)

func _process(_delta: float) -> void:
	if match_ctrl:
		hud.set_time(match_ctrl.round_time_remaining)
		hud.set_wins(match_ctrl.p1_wins, match_ctrl.p2_wins)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not round_dialog.visible:
		if pause_menu.visible:
			pause_menu.close()
		else:
			pause_menu.open()

func _on_round_started(rn: int) -> void:
	hud.show_banner("ROUND %d" % rn, 0.9)
	await get_tree().create_timer(0.95).timeout
	hud.show_banner("FIGHT!", 0.7)

func _on_round_ended(winner_index: int, _rn: int) -> void:
	var msg: String
	if winner_index == -1:
		msg = "TIME UP"
	else:
		msg = "K.O.\nP%d WINS ROUND" % (winner_index + 1)
	hud.show_banner(msg, 2.0)

func _on_match_ended(winner_index: int) -> void:
	round_dialog.show_result("P%d WINS THE MATCH!" % (winner_index + 1))
