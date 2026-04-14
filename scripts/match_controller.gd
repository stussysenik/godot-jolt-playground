class_name MatchController
extends Node

## Runs the best-of-3 round loop for an arena scene.
## Owns timer, round wins, and control gating. Fires signals the
## arena script wires into the HUD and result dialog.

signal round_started(round_num: int)
signal round_ended(winner_index: int, round_num: int)  # winner_index = -1 on draw
signal match_ended(winner_index: int)

const ROUNDS_TO_WIN := 2
const ROUND_TIME := 60.0
const INTRO_DURATION := 1.5
const POST_ROUND_DURATION := 2.5
const P1_SPAWN := Vector3(-3.0, 1.5, 0.0)
const P2_SPAWN := Vector3(3.0, 1.5, 0.0)

@export var fighter1_path: NodePath
@export var fighter2_path: NodePath

var round_num: int = 0
var p1_wins: int = 0
var p2_wins: int = 0
var round_time_remaining: float = ROUND_TIME
var round_active: bool = false
var match_over: bool = false

var _fighter1: Fighter
var _fighter2: Fighter

func _ready() -> void:
	_fighter1 = get_node(fighter1_path) as Fighter
	_fighter2 = get_node(fighter2_path) as Fighter
	if _fighter1 == null or _fighter2 == null:
		push_error("MatchController: fighter paths unresolved")
		return
	_fighter1.opponent = _fighter2
	_fighter2.opponent = _fighter1
	_fighter1.ko.connect(_on_fighter_ko.bind(0))
	_fighter2.ko.connect(_on_fighter_ko.bind(1))
	# Give the scene a beat to settle before starting.
	await get_tree().create_timer(0.4).timeout
	start_round()

func _process(delta: float) -> void:
	if not round_active or match_over:
		return
	round_time_remaining -= delta
	if round_time_remaining <= 0.0:
		round_time_remaining = 0.0
		_end_round_by_time()

func start_round() -> void:
	if match_over:
		return
	round_num += 1
	round_time_remaining = ROUND_TIME
	_fighter1.reset_for_round(P1_SPAWN)
	_fighter2.reset_for_round(P2_SPAWN)
	_fighter1.can_act = false
	_fighter2.can_act = false
	round_started.emit(round_num)
	await get_tree().create_timer(INTRO_DURATION).timeout
	if match_over:
		return
	_fighter1.can_act = true
	_fighter2.can_act = true
	round_active = true

func _end_round_by_time() -> void:
	round_active = false
	var winner := -1
	if _fighter1.health > _fighter2.health:
		winner = 0
	elif _fighter2.health > _fighter1.health:
		winner = 1
	_finish_round(winner)

func _on_fighter_ko(loser_index: int) -> void:
	if not round_active:
		return
	round_active = false
	_finish_round(1 - loser_index)

func _finish_round(winner_index: int) -> void:
	if winner_index == 0:
		p1_wins += 1
	elif winner_index == 1:
		p2_wins += 1
	_fighter1.can_act = false
	_fighter2.can_act = false
	round_ended.emit(winner_index, round_num)
	await get_tree().create_timer(POST_ROUND_DURATION).timeout
	if p1_wins >= ROUNDS_TO_WIN or p2_wins >= ROUNDS_TO_WIN:
		match_over = true
		var match_winner := 0 if p1_wins >= ROUNDS_TO_WIN else 1
		match_ended.emit(match_winner)
	else:
		start_round()
