# Implementation Tasks

## 1. Fighter system
- [ ] 1.1 Create `scripts/fighter.gd` with `Fighter` class: `State` enum, `MOVES` dictionary (jab slap, hook slap, low kick, sweep kick), physics loop, input read dispatch
- [ ] 1.2 Add state transitions IDLE/WALK → STARTUP → ACTIVE → RECOVERY → IDLE with per-state `state_frame` countdown
- [ ] 1.3 Implement per-frame axis-aligned hit detection against `opponent` during ACTIVE, with `already_hit` guard to prevent multi-hit per move
- [ ] 1.4 Implement `take_hit(damage, knockback, hitstun_frames)` emitting `health_changed` and `ko` signals; enter KNOCKDOWN when health hits zero
- [ ] 1.5 Add `reset_for_round(position)` that restores health, velocity, and state
- [ ] 1.6 Inline AI input (`_ai_input()`) that approaches when far and randomly slaps/kicks when in range, matching the same return shape as `_player_input()`
- [ ] 1.7 Create `scenes/fighter.tscn` — `CharacterBody3D` with capsule mesh + collision, `mesh_color` applied in `_ready`

## 2. Match lifecycle
- [ ] 2.1 Create `scripts/match_controller.gd` with `round_num`, `p1_wins`, `p2_wins`, `round_time_remaining`, `round_active`
- [ ] 2.2 `start_round()` resets fighters, gates `can_act`, emits `round_started(n)`, releases control after 1.5s
- [ ] 2.3 Subscribe to both fighters' `ko` signals; on KO emit `round_ended(winner, n)` and wait 2.5s
- [ ] 2.4 Countdown `round_time_remaining` each frame; on timeout award the healthier fighter
- [ ] 2.5 When a fighter reaches `ROUNDS_TO_WIN` (2), emit `match_ended(winner)`; otherwise `start_round()` again

## 3. Arena scene (glue)
- [ ] 3.1 Create `scripts/arena.gd`: subscribe fighter `health_changed` → HUD, tick timer and wins into HUD each frame, handle `pause` input, wire match signals to HUD banner and result dialog
- [ ] 3.2 Create `scenes/arena.tscn` with ground `StaticBody3D`, side-view `Camera3D`, `DirectionalLight3D`, `WorldEnvironment` with procedural sky, two `fighter.tscn` instances (P1 red / P2 blue AI), `MatchController`, `HUD`, `PauseMenu`, `RoundDialog`
- [ ] 3.3 Delete scaffold `scripts/main.gd` and `scenes/main.tscn`

## 4. UI shell
- [ ] 4.1 Create `scripts/hud.gd` + `scenes/hud.tscn` — `CanvasLayer` with top row of P1 health bar + timer + P2 health bar, row of win pips, center banner label with auto-fade
- [ ] 4.2 Create `scripts/main_menu.gd` + `scenes/main_menu.tscn` — dark background, title "SLAP / KICK / BREAK", Start and Quit buttons
- [ ] 4.3 Create `scripts/pause_menu.gd` + `scenes/pause_menu.tscn` — full-screen dim, Resume / Main Menu / Quit buttons, `process_mode = ALWAYS`, toggles `get_tree().paused`
- [ ] 4.4 Create `scripts/round_dialog.gd` + `scenes/round_dialog.tscn` — result label, Rematch and Main Menu buttons, appears on `match_ended`

## 5. Project wiring
- [ ] 5.1 Update `project.godot`: set `run/main_scene="res://scenes/main_menu.tscn"`, add `pause` input action (Escape), keep `physics/3d/physics_engine="Jolt Physics"`
- [ ] 5.2 Commit in atomic chunks: (a) fighter system, (b) match controller + arena + HUD, (c) menus + wiring
- [ ] 5.3 Verify the project imports cleanly via headless Godot and confirm `physics_engine=Jolt Physics` is printed at boot
