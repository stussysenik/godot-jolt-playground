class_name Fighter
extends CharacterBody3D

## A Tekken-style fighter driven by a frame-counted state machine.
## Uses CharacterBody3D for frame-perfect control while the rest of the
## scene stays on Jolt physics.

signal health_changed(new_health: int, max_health: int)
signal ko

enum State { IDLE, WALK, STARTUP, ACTIVE, RECOVERY, HITSTUN, AIRBORNE, KNOCKDOWN }

const MAX_HEALTH := 100
const MOVE_SPEED := 4.5
const JUMP_VELOCITY := 8.0
const GRAVITY := 25.0
const HITSTUN_FRAMES := 14
const AI_TICK := 1.0 / 60.0

## Move catalog — Tekken-style frame data.
## startup: frames before the hitbox goes live
## active: frames the hitbox is live
## recovery: frames of recovery before returning to idle
## damage: HP removed on connect
## knockback: horizontal impulse applied to the victim
## hitbox_offset/size: AABB relative to the attacker's origin (scaled by facing.x)
const MOVES := {
	"slap_jab": {
		"startup": 3, "active": 3, "recovery": 8,
		"damage": 4, "knockback": 1.5,
		"hitbox_offset": Vector3(0.9, 1.2, 0.0),
		"hitbox_size": Vector3(0.7, 0.4, 0.4),
	},
	"slap_hook": {
		"startup": 8, "active": 4, "recovery": 14,
		"damage": 8, "knockback": 2.5,
		"hitbox_offset": Vector3(1.0, 1.3, 0.0),
		"hitbox_size": Vector3(0.9, 0.4, 0.4),
	},
	"kick_low": {
		"startup": 6, "active": 4, "recovery": 12,
		"damage": 6, "knockback": 1.2,
		"hitbox_offset": Vector3(0.9, 0.4, 0.0),
		"hitbox_size": Vector3(0.9, 0.4, 0.4),
	},
	"kick_spin": {
		"startup": 12, "active": 6, "recovery": 22,
		"damage": 14, "knockback": 4.0,
		"hitbox_offset": Vector3(1.1, 0.6, 0.0),
		"hitbox_size": Vector3(1.2, 0.6, 0.4),
	},
}

@export var player_index: int = 0  # 0 = P1, 1 = P2
@export var ai_controlled: bool = false
@export var mesh_color: Color = Color(0.9, 0.25, 0.35)

var opponent: Fighter
var health: int = MAX_HEALTH
var state: int = State.IDLE
var state_frame: int = 0
var facing: int = 1  # +1 right, -1 left
var current_move: Dictionary = {}
var can_act: bool = true  # match controller gates this during intros / post-KO

var _ai_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("fighter")
	var mesh_node := $MeshInstance3D as MeshInstance3D
	if mesh_node:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = mesh_color
		mat.roughness = 0.55
		mesh_node.set_surface_override_material(0, mat)

func _physics_process(delta: float) -> void:
	# Face the opponent when neutral.
	if opponent and state in [State.IDLE, State.WALK]:
		facing = 1 if opponent.global_position.x >= global_position.x else -1

	if not can_act and state not in [State.HITSTUN, State.AIRBORNE, State.KNOCKDOWN]:
		_apply_gravity(delta)
		move_and_slide()
		return

	var input := _read_input()

	match state:
		State.IDLE, State.WALK:
			_handle_grounded(input)
		State.STARTUP:
			state_frame -= 1
			if state_frame <= 0:
				state = State.ACTIVE
				state_frame = int(current_move.active)
		State.ACTIVE:
			_check_hit()
			state_frame -= 1
			if state_frame <= 0:
				state = State.RECOVERY
				state_frame = int(current_move.recovery)
		State.RECOVERY:
			state_frame -= 1
			if state_frame <= 0:
				_return_to_idle()
		State.HITSTUN:
			state_frame -= 1
			if state_frame <= 0:
				_return_to_idle()
		State.AIRBORNE:
			if is_on_floor() and velocity.y <= 0.0:
				_return_to_idle()
		State.KNOCKDOWN:
			pass  # Frozen until reset_for_round().

	_apply_gravity(delta)
	move_and_slide()

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
		if state in [State.IDLE, State.WALK]:
			state = State.AIRBORNE
	if state != State.WALK:
		velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * 8.0 * delta)

func _handle_grounded(input: Dictionary) -> void:
	if input.slap:
		_start_move("slap_hook" if absf(input.axis) > 0.5 else "slap_jab")
		return
	if input.kick:
		_start_move("kick_spin" if absf(input.axis) > 0.5 else "kick_low")
		return
	if input.jump and is_on_floor():
		velocity.y = JUMP_VELOCITY
		state = State.AIRBORNE
		return
	if absf(input.axis) > 0.1:
		velocity.x = input.axis * MOVE_SPEED
		state = State.WALK
	else:
		velocity.x = 0.0
		state = State.IDLE

func _start_move(move_key: String) -> void:
	current_move = MOVES[move_key].duplicate(true)
	current_move["already_hit"] = false
	current_move["key"] = move_key
	state = State.STARTUP
	state_frame = int(current_move.startup)
	velocity.x = 0.0

func _check_hit() -> void:
	if current_move.is_empty() or current_move.get("already_hit", false):
		return
	if opponent == null or opponent.state == State.KNOCKDOWN:
		return
	var offset: Vector3 = current_move.hitbox_offset
	var size: Vector3 = current_move.hitbox_size
	var hitbox_center := global_position + Vector3(offset.x * facing, offset.y, offset.z)
	var target_center := opponent.global_position + Vector3(0.0, 0.9, 0.0)
	var d := target_center - hitbox_center
	var opp_half := Vector3(0.4, 0.9, 0.4)
	if absf(d.x) <= size.x * 0.5 + opp_half.x \
	and absf(d.y) <= size.y * 0.5 + opp_half.y \
	and absf(d.z) <= size.z * 0.5 + opp_half.z:
		var kb := Vector3(float(current_move.knockback) * facing, 2.0, 0.0)
		opponent.take_hit(int(current_move.damage), kb, HITSTUN_FRAMES)
		current_move["already_hit"] = true

func take_hit(damage: int, knockback: Vector3, hitstun_frames: int) -> void:
	if state == State.KNOCKDOWN:
		return
	health = maxi(0, health - damage)
	health_changed.emit(health, MAX_HEALTH)
	velocity.x = knockback.x
	velocity.y = maxf(velocity.y, knockback.y)
	current_move = {}
	if health <= 0:
		state = State.KNOCKDOWN
		state_frame = 99999
		ko.emit()
	else:
		state = State.HITSTUN
		state_frame = hitstun_frames

func _return_to_idle() -> void:
	state = State.IDLE
	state_frame = 0
	current_move = {}

func reset_for_round(pos: Vector3) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	health = MAX_HEALTH
	state = State.IDLE
	state_frame = 0
	current_move = {}
	_ai_cooldown = 0.0
	health_changed.emit(health, MAX_HEALTH)

func _read_input() -> Dictionary:
	return _ai_input() if ai_controlled else _player_input()

func _player_input() -> Dictionary:
	return {
		"axis": Input.get_axis("move_left", "move_right"),
		"slap": Input.is_action_just_pressed("slap"),
		"kick": Input.is_action_just_pressed("kick"),
		"jump": Input.is_action_just_pressed("jump"),
	}

func _ai_input() -> Dictionary:
	var out := {"axis": 0.0, "slap": false, "kick": false, "jump": false}
	if opponent == null:
		return out
	_ai_cooldown -= AI_TICK
	var dx: float = opponent.global_position.x - global_position.x
	var dist := absf(dx)
	if dist > 1.5:
		out.axis = signf(dx)
	elif _ai_cooldown <= 0.0 and state in [State.IDLE, State.WALK]:
		_ai_cooldown = randf_range(0.4, 1.0)
		var choice := randi() % 4
		match choice:
			0: out.slap = true
			1: out.kick = true
			2:
				out.slap = true
				out.axis = signf(dx) * 0.6  # hook slap
			_: out.axis = -signf(dx) * 0.7  # brief retreat
	return out
