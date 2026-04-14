# fighter-combat Specification Delta

## ADDED Requirements

### Requirement: Fighter State Machine
The fighter SHALL maintain an exclusive state from the set `{ IDLE, WALK, STARTUP, ACTIVE, RECOVERY, HITSTUN, AIRBORNE, KNOCKDOWN }` and SHALL transition between states only according to the rules defined in this specification.

#### Scenario: Idle fighter begins a move
- **WHEN** a grounded fighter in IDLE or WALK state receives a slap or kick input
- **THEN** the fighter transitions to STARTUP with a duplicated copy of the selected move from the move catalog
- **AND** horizontal velocity is zeroed for the duration of the move

#### Scenario: Move progresses through frame data
- **WHEN** a fighter is in STARTUP and the startup frame counter reaches zero
- **THEN** the fighter transitions to ACTIVE for `active_frames` physics frames
- **AND** then transitions to RECOVERY for `recovery_frames` physics frames
- **AND** then transitions back to IDLE

#### Scenario: Fighter loses control on non-lethal hit
- **WHEN** a fighter takes a hit while health remains above zero
- **THEN** the fighter enters HITSTUN for a fixed number of frames
- **AND** cannot accept input until hitstun ends

#### Scenario: Fighter is knocked out
- **WHEN** a fighter's health reaches zero from a hit
- **THEN** the fighter enters KNOCKDOWN and emits the `ko` signal
- **AND** the fighter cannot leave KNOCKDOWN until `reset_for_round()` is called

### Requirement: Move Catalog With Frame Data
The fighter system SHALL provide at least four moves — jab slap, hook slap, low kick, sweep kick — each described by `startup`, `active`, `recovery`, `damage`, `knockback`, `hitbox_offset`, and `hitbox_size` fields.

#### Scenario: Authoring a move
- **WHEN** a new move is added to the move catalog dictionary
- **THEN** it declares `startup`, `active`, `recovery`, `damage`, `knockback`, `hitbox_offset`, and `hitbox_size`
- **AND** the fighter can select it by string key without any other code changes

#### Scenario: Move is faster but weaker than another
- **WHEN** the jab slap has `startup=3` and `damage=4` and the hook slap has `startup=8` and `damage=8`
- **THEN** the jab slap strikes sooner but deals less damage per hit

### Requirement: Axis-Aligned Hit Detection
During ACTIVE frames the fighter SHALL test whether the opponent's body center lies inside an axis-aligned box derived from `global_position + hitbox_offset * facing` with half-extents `hitbox_size / 2`, and SHALL apply damage at most once per move activation.

#### Scenario: Hit lands on opponent
- **WHEN** an ACTIVE frame hitbox overlaps the opponent's body center
- **THEN** the opponent's `take_hit()` is invoked with the move's damage, knockback vector scaled by attacker facing, and hitstun frames
- **AND** the current move is marked `already_hit` so subsequent active frames do not re-apply damage

#### Scenario: Hit misses
- **WHEN** an ACTIVE frame hitbox does not overlap the opponent
- **THEN** no damage is applied
- **AND** the move continues normally into RECOVERY

### Requirement: Facing Auto-Correction
A grounded fighter in IDLE or WALK state SHALL face the opponent, with facing expressed as `+1` (right) or `-1` (left), and this facing SHALL multiply the `hitbox_offset.x` and knockback direction.

#### Scenario: Opponent crosses over
- **WHEN** the opponent's X position moves to the opposite side of the fighter
- **THEN** on the next physics frame the fighter's facing flips
- **AND** subsequent moves project their hitboxes toward the opponent's new side

### Requirement: Reset Between Rounds
The fighter SHALL expose a `reset_for_round(position)` method that restores full health, zero velocity, IDLE state, and the given world position, and SHALL emit `health_changed` so the HUD refreshes.

#### Scenario: New round begins
- **WHEN** `reset_for_round(Vector3(-3, 1.5, 0))` is called on Fighter1
- **THEN** Fighter1's health equals `MAX_HEALTH`
- **AND** Fighter1's state is IDLE and velocity is zero
- **AND** the `health_changed` signal fires with `(MAX_HEALTH, MAX_HEALTH)`

### Requirement: AI-Controlled Opponent Input
When `ai_controlled` is true, the fighter SHALL produce inputs via an internal policy that approaches the opponent when out of range and selects between slap, kick, and brief retreat when in range, without changing the combat state machine.

#### Scenario: AI approaches a distant opponent
- **WHEN** `ai_controlled` is true and the opponent is more than 1.4 units away on the X axis
- **THEN** `_ai_input()` returns `axis = sign(dx)` with no attack
- **AND** the fighter walks toward the opponent

#### Scenario: AI attacks in range
- **WHEN** `ai_controlled` is true and the opponent is within 1.4 units on the X axis and the AI decision cooldown has elapsed
- **THEN** `_ai_input()` returns either `slap = true`, `kick = true`, or a brief backward step
- **AND** the cooldown is reset to a randomized 0.4–1.0 second window
