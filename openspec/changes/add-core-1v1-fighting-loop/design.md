# Design Notes

## Why AABB hit detection instead of Area3D hitbox/hurtbox nodes
Traditional fighting games use *designed* hit volumes, not physics-accurate ones. For v0 each move defines an AABB offset + size relative to the attacker's origin; during ACTIVE frames we run a single axis-aligned overlap test against the opponent's center. This gives us:
- Deterministic single-frame hits — no multi-hit bleed from overlapping `Area3D.area_entered` signals firing across physics sub-steps.
- Zero collision-layer bookkeeping for the scaffold.
- Trivial migration to `Area3D` later when we have skinned models and real hurtboxes — the move data already carries offset/size, so swapping the detection strategy is a one-function change.

## Why CharacterBody3D instead of RigidBody3D
The founding scaffold used `RigidBody3D` because we wanted to touch Jolt immediately, but fighting games need *frame-perfect* controllers, not physics-sim characters. `CharacterBody3D` + `move_and_slide()` gives us integer-frame state transitions while still benefiting from Jolt for broadphase collisions and any future ragdoll/launched-hit effects. Jolt remains the 3D physics engine — we just aren't using rigid-body dynamics for the player characters.

## Frame data vs delta-based timing
Move durations are expressed in **physics frames**, not seconds. `physics_ticks_per_second=60` in `project.godot` fixes the tick rate, so `startup=6, active=3, recovery=12` means exactly 21 physics frames regardless of render FPS. This is how real fighting games encode moves and keeps combo/cancel windows precise. The match **round timer** uses wall-clock `_process` delta because it's a UI readout, not combat-critical.

## AI opponent as an inline input source
P2 is AI-controlled in v0 so the solo player has something to hit. `Fighter._ai_input()` returns the same `{ axis, slap, kick, jump }` dictionary shape as `_player_input()`, which means the state machine never branches on "is this a human?" When we add a second local player or a gamepad, we replace the dispatch function — the combat code is untouched.

## Scene graph and signal flow
```
Arena (Node3D, arena.gd)
├── WorldEnvironment / DirectionalLight3D / Camera3D / Ground
├── Fighter1 (fighter.tscn instance, human)  ──emits──> health_changed, ko
├── Fighter2 (fighter.tscn instance, AI)     ──emits──> health_changed, ko
├── MatchController (Node, match_controller.gd)  ──emits──> round_started, round_ended, match_ended
├── HUD (CanvasLayer instance)
├── PauseMenu (Control instance)
└── RoundDialog (Control instance)
```
Signals flow **up** from Fighter / MatchController into `arena.gd`, which forwards them to HUD and RoundDialog. Fighters and HUD never know about each other directly — arena.gd is the glue. This keeps the Fighter reusable (it can live in a training mode or replay viewer with no changes) and makes it trivial to swap UI later.

## Hit volume / hurt volume approximation
The opponent is treated as a capsule with radius ~0.4 and height ~1.8 centered at `global_position + (0, 0.9, 0)`. The hit test is `abs(hitbox_center - target_center) < (half_hitbox_size + opponent_half_extents)` component-wise. This over-approximates the capsule as an AABB, which is fine for the scaffold — all moves are horizontal at torso or leg level so the Y bias is deliberate.

## Why a `can_act` gate on Fighter
Both the FIGHT! intro and the post-KO freeze need to lock out input without changing the state machine's transition rules. `can_act` is a boolean the MatchController sets; when false, `_physics_process` still runs gravity and slide but skips input read and transitions. This keeps round resets simple and avoids special "countdown state" complexity.

## Non-goals for this change
- Skinned characters, animations, particle FX, sound
- Block/parry, throws, counter-hits
- Combos, juggles, frame cancels, input buffering
- Local or online multiplayer (P2 is AI)
- Replay, training mode, frame-data viewer
- Save data, progression, settings persistence
- Move authoring via `Resource` files (moves live in a dictionary in `fighter.gd` for v0)
