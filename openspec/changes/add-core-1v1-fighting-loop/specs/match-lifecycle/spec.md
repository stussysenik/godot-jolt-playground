# match-lifecycle Specification Delta

## ADDED Requirements

### Requirement: Best-of-Three Match Structure
The match controller SHALL run a best-of-three match between Fighter1 and Fighter2, ending the match when either fighter's round-win counter reaches `ROUNDS_TO_WIN = 2`.

#### Scenario: First fighter to two rounds wins the match
- **WHEN** a fighter wins their second round
- **THEN** the match controller emits `match_ended(winner_index)`
- **AND** no further rounds are started until the scene is reloaded or a new match begins

#### Scenario: Match continues after a 1-0 lead
- **WHEN** Fighter1 has won 1 round and Fighter2 has won 0 rounds
- **THEN** the match controller starts the next round via `start_round()` after the round-end pause

### Requirement: 60-Second Round Timer
Each round SHALL have a 60-second timer that counts down using wall-clock delta in `_process`. When the timer reaches zero, the round ends and the fighter with more health wins; equal health results in no round-win increment for either fighter.

#### Scenario: Round ends by timeout with a clear winner
- **WHEN** the round timer reaches zero with `fighter1.health > fighter2.health`
- **THEN** Fighter1's round-win counter increments by 1
- **AND** the HUD banner displays a timeout result
- **AND** `round_ended(0, round_num)` fires

#### Scenario: Round ends by timeout with equal health
- **WHEN** the round timer reaches zero with `fighter1.health == fighter2.health`
- **THEN** neither round-win counter changes
- **AND** `round_ended(-1, round_num)` fires to indicate a draw

### Requirement: KO Ends The Round Immediately
When either fighter's `ko` signal fires during an active round, the match controller SHALL immediately end the round, crediting the opposing fighter with the round win.

#### Scenario: Fighter2 is knocked out
- **WHEN** Fighter2's `ko` signal fires while `round_active` is true
- **THEN** `round_active` becomes false
- **AND** Fighter1's round-win counter increments
- **AND** `round_ended(0, round_num)` fires

#### Scenario: KO signal after round already ended
- **WHEN** a stray `ko` signal arrives after `round_active` is already false
- **THEN** the match controller ignores it and does not double-count the round

### Requirement: Round Reset And Control Gate
Before each round the match controller SHALL reset both fighters to their starting positions and full health, SHALL set `can_act = false` on both fighters, SHALL wait ~1.5 seconds for the intro banner, then SHALL set `can_act = true`.

#### Scenario: Round 2 begins
- **WHEN** round 1 ends via KO and the match is still ongoing
- **THEN** Fighter1 is reset to `(-3, 1.5, 0)` and Fighter2 to `(3, 1.5, 0)` with `MAX_HEALTH` HP each
- **AND** both fighters have `can_act = false` while the "ROUND 2" banner shows
- **AND** `can_act` becomes true when the "FIGHT!" banner fires

#### Scenario: Post-round freeze
- **WHEN** a round ends (by KO or timeout)
- **THEN** both fighters' `can_act` is set to false for 2.5 seconds
- **AND** neither fighter can initiate new moves during the freeze

### Requirement: Signals For UI Coordination
The match controller SHALL expose `round_started(round_num)`, `round_ended(winner_index, round_num)`, and `match_ended(winner_index)` signals so the arena scene and HUD can react without directly inspecting internal state.

#### Scenario: HUD updates on match end
- **WHEN** `match_ended(0)` fires
- **THEN** the arena scene shows the round dialog with text "P1 WINS THE MATCH!"
- **AND** the HUD stops updating the round timer
