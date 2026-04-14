# ui-shell Specification Delta

## ADDED Requirements

### Requirement: Main Menu As Entry Scene
The application SHALL boot into a main menu scene with Start and Quit actions. Start SHALL load `res://scenes/arena.tscn`; Quit SHALL exit the application.

#### Scenario: Fresh launch shows the main menu
- **WHEN** the project starts
- **THEN** the active scene is `res://scenes/main_menu.tscn`
- **AND** the title "SLAP / KICK / BREAK" is visible
- **AND** Start and Quit buttons are focusable

#### Scenario: Player starts a match from the menu
- **WHEN** the player clicks Start on the main menu
- **THEN** the scene changes to `res://scenes/arena.tscn`
- **AND** a new match begins with `p1_wins = 0` and `p2_wins = 0`

### Requirement: In-Game HUD
The arena SHALL overlay a HUD that displays P1 and P2 health bars, the current round timer, per-player round-win pips, and a center banner for round announcements.

#### Scenario: Taking damage updates the health bar
- **WHEN** a fighter emits `health_changed(hp, max_hp)`
- **THEN** the corresponding `ProgressBar.value` updates to `hp / max_hp * 100` on the next frame

#### Scenario: Round-start banner sequence
- **WHEN** `round_started(n)` fires
- **THEN** the HUD center banner displays "ROUND n" for ~1.0 seconds
- **AND** immediately after, it displays "FIGHT!" for ~0.8 seconds
- **AND** then the banner hides

#### Scenario: Round-win pips
- **WHEN** Fighter1 wins a round
- **THEN** the P1 win-pip row gains a filled pip character
- **AND** the row width matches `p1_wins` from the match controller

### Requirement: Pause Menu
Pressing the `pause` input action during an active round SHALL open a modal pause menu with Resume, Main Menu, and Quit buttons, and SHALL pause the scene tree while the menu is open.

#### Scenario: Player pauses mid-round
- **WHEN** the player presses Escape during gameplay
- **THEN** `get_tree().paused` becomes true
- **AND** the pause menu is visible and its buttons are interactive even while the tree is paused

#### Scenario: Player resumes from pause
- **WHEN** the player clicks Resume on the pause menu
- **THEN** `get_tree().paused` becomes false
- **AND** the pause menu hides
- **AND** the round resumes from where it was

#### Scenario: Player returns to main menu from pause
- **WHEN** the player clicks Main Menu on the pause menu
- **THEN** `get_tree().paused` becomes false
- **AND** the active scene changes to `res://scenes/main_menu.tscn`

### Requirement: Match Result Dialog
When `match_ended` fires, a modal result dialog SHALL display the winner and SHALL offer Rematch and Main Menu buttons.

#### Scenario: Match ends and dialog shows
- **WHEN** `match_ended(0)` fires
- **THEN** the round dialog becomes visible with the text "P1 WINS THE MATCH!"
- **AND** Rematch and Main Menu buttons are focusable

#### Scenario: Player clicks Rematch
- **WHEN** the player clicks Rematch on the result dialog
- **THEN** `get_tree().reload_current_scene()` runs
- **AND** a fresh match begins with reset round-win counters

#### Scenario: Player clicks Main Menu from result dialog
- **WHEN** the player clicks Main Menu on the result dialog
- **THEN** the active scene changes to `res://scenes/main_menu.tscn`

### Requirement: Pause Input Action
The `pause` input action SHALL be bound to the Escape key in `project.godot` so the pause menu can be triggered consistently across scenes.

#### Scenario: Escape triggers pause
- **WHEN** Escape is pressed during the arena scene
- **THEN** `Input.is_action_just_pressed("pause")` returns true for one frame
- **AND** the arena script opens the pause menu
