# Add Core 1v1 Fighting Loop

## Why
Godot Jolt Playground is a greenfield repo for a Tekken-inspired slap/kick breakdance fighter. Today it only has a scaffold scene with two static capsules. To become the foundation we iterate on from here, we need a playable loop — two fighters who can move, hit, take damage, lose rounds, and restart — plus the framing UI (main menu, HUD, pause, round result) so the rest of development happens inside a real game, not a demo scene.

## What Changes
- Add a **Fighter system**: `CharacterBody3D` with a state machine (idle, walk, startup, active, recovery, hitstun, airborne, knockdown), a four-move catalog (jab slap, hook slap, low kick, sweep kick) with Tekken-style frame data, and deterministic per-frame AABB hit detection against the opponent.
- Add a **Match lifecycle**: best-of-3 rounds, 60-second timer, K.O. detection, between-round reset, and match-winner detection. P2 is AI-controlled in v0 so the solo player has something to hit.
- Add a **UI shell**: main menu (Start / Quit), in-game HUD (health bars, timer, round-win pips, center banner), pause menu (Resume / Main Menu / Quit), and a match-result dialog (Rematch / Main Menu).
- Promote `scenes/main_menu.tscn` to the run entry scene, add a `pause` input action bound to Escape, and remove the throwaway `main.gd`/`main.tscn` scaffold.

## Impact
- **Affected specs**: NEW `fighter-combat`, NEW `match-lifecycle`, NEW `ui-shell`
- **Affected code**: `project.godot` (entry scene + input action), 7 new `scripts/*.gd` files, 6 new `scenes/*.tscn` files, deletion of scaffold `scripts/main.gd` and `scenes/main.tscn`
- **Runtime requirements**: Godot 4.4+ with Jolt Physics enabled (`physics/3d/physics_engine="Jolt Physics"`); no external addons
- **Non-goals** (explicitly deferred): skinned characters/animations, block/parry, combo system, local/online multiplayer, replay/training mode, settings persistence
