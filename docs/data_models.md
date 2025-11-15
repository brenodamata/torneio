# Data Models

This document defines all domain entities, data schemas, and relationships in the Torneio system.

## Core Entities Overview

### 1. Tournament Management
- `Tournament` - Top-level tournament container
- `User` - Admin, scorekeeper, and observer users
- `AuditLog` - Track all administrative actions

### 2. Registration & Teams
- `Player` - Individual player (jogador)
- `Team` - Player pair (dupla)
- `TeamCategoryRegistration` - Links teams to categories

### 3. Categories & Formats
- `Category` - Tournament category configuration
- `CategoryFormat` - Format rules and advancement logic

### 4. Group Stage
- `Group` - Group container within category
- `GroupTeam` - Team assignment to group
- `GroupMatch` - Round-robin matches
- `GroupStanding` - Calculated standings

### 5. Knockout Stage
- `Bracket` - Knockout/elimination bracket
- `BracketMatch` - Knockout matches
- `RepechageMatch` - Repechage/playoff matches

### 6. Scheduling
- `Court` - Physical court/venue
- `Timeslot` - Available time blocks
- `MatchSchedule` - Assignment of matches to courts/times

---

## Detailed Entity Definitions

### Tournament
Top-level container for a tournament event.

```ruby
# Schema
create_table :tournaments do |t|
  t.string :name, null: false
  t.text :description
  t.date :start_date, null: false
  t.date :end_date, null: false
  t.integer :num_courts, default: 1
  t.string :location
  t.string :status, default: 'draft' # draft, active, completed, cancelled
  t.jsonb :settings, default: {} # Additional tournament-wide settings

  t.timestamps
end

add_index :tournaments, :status
add_index :tournaments, :start_date
```

**Relationships:**
- `has_many :categories`
- `has_many :courts`
- `has_many :teams`
- `has_many :players`
- `has_many :audit_logs`

**Business Rules:**
- `end_date` must be >= `start_date`
- Cannot delete if status is 'active'

---

### User
Admins, scorekeepers, and observers.

```ruby
# Schema
create_table :users do |t|
  t.string :email, null: false
  t.string :password_digest, null: false
  t.string :name, null: false
  t.string :role, null: false # admin, scorekeeper, observer
  t.boolean :active, default: true

  t.timestamps
end

add_index :users, :email, unique: true
add_index :users, :role
```

**Relationships:**
- `has_many :audit_logs`

**Roles:**
- `admin` - Full access to all functions
- `scorekeeper` - Results and scheduling only
- `observer` - Read-only access

---

### Player
Individual player (jogador).

```ruby
# Schema
create_table :players do |t|
  t.references :tournament, null: false, foreign_key: true
  t.string :name, null: false
  t.string :email
  t.string :phone
  t.text :notes

  t.timestamps
end

add_index :players, [:tournament_id, :name]
```

**Relationships:**
- `belongs_to :tournament`
- `has_many :team_players`
- `has_many :teams, through: :team_players`

**Business Rules:**
- Name must be unique within tournament
- Cannot delete if assigned to any team

---

### Team
Player pair (dupla).

```ruby
# Schema
create_table :teams do |t|
  t.references :tournament, null: false, foreign_key: true
  t.string :name # Optional team name
  t.string :status, default: 'active' # active, withdrawn, disqualified

  t.timestamps
end

add_index :teams, :tournament_id
```

**Relationships:**
- `belongs_to :tournament`
- `has_many :team_players`
- `has_many :players, through: :team_players`
- `has_many :team_category_registrations`
- `has_many :categories, through: :team_category_registrations`
- `has_many :group_teams`
- `has_many :groups, through: :group_teams`

**Business Rules:**
- Must have exactly 2 players
- Cannot be in same category multiple times

---

### TeamPlayer
Join table for Team-Player relationship (to track positions: left/right).

```ruby
# Schema
create_table :team_players do |t|
  t.references :team, null: false, foreign_key: true
  t.references :player, null: false, foreign_key: true
  t.string :position # 'left' or 'right'

  t.timestamps
end

add_index :team_players, [:team_id, :player_id], unique: true
add_index :team_players, [:team_id, :position], unique: true
```

**Business Rules:**
- Each team must have exactly 2 team_players
- Position must be 'left' or 'right'
- One player cannot be in same team twice

---

### Category
Tournament category configuration (Master, Iniciantes, A, B, C, Misto, Pro).

```ruby
# Schema
create_table :categories do |t|
  t.references :tournament, null: false, foreign_key: true
  t.string :name, null: false # Master, Iniciantes, A, B, C, Misto, Pro
  t.integer :day_number, null: false # 1 or 2
  t.integer :num_teams, null: false # e.g., 12 or 8
  t.string :format_type, null: false # groups_knockout, mixed_split_AB, double_elim
  t.integer :display_order
  t.string :status, default: 'draft' # draft, groups_in_progress, knockout_in_progress, completed

  # Group stage config
  t.integer :num_groups # e.g., 4
  t.integer :group_size # e.g., 3
  t.boolean :repechage_enabled, default: false

  # Knockout config
  t.string :knockout_type # single_elim, double_elim
  t.boolean :third_place_match, default: true

  # Advanced rules
  t.jsonb :advancement_rules, default: {} # JSON rules for who advances from groups
  t.jsonb :tiebreak_rules, default: {} # head_to_head, points_diff, etc.
  t.jsonb :special_logic, default: {} # For Misto split, etc.
  t.text :schedule_notes

  t.timestamps
end

add_index :categories, [:tournament_id, :name], unique: true
add_index :categories, :day_number
add_index :categories, :display_order
```

**Relationships:**
- `belongs_to :tournament`
- `has_many :team_category_registrations`
- `has_many :teams, through: :team_category_registrations`
- `has_many :groups`
- `has_many :brackets`

**Format Types:**
- `groups_knockout` - Standard: groups → repechage → knockout
- `mixed_split_AB` - Misto: groups → A/B split → separate knockouts
- `double_elim` - Pro: double elimination bracket

**Example advancement_rules for standard categories:**
```json
{
  "group_winners": "direct_to_quarters",
  "second_place": "repechage",
  "third_place": "repechage"
}
```

**Example advancement_rules for Misto:**
```json
{
  "category_a": {
    "all_first_place": true,
    "best_second_place_count": 2,
    "criteria": ["points", "head_to_head", "points_diff"]
  },
  "category_b": {
    "worst_second_place_count": 2,
    "all_third_place": true
  }
}
```

---

### TeamCategoryRegistration
Links teams to categories they're registered for.

```ruby
# Schema
create_table :team_category_registrations do |t|
  t.references :team, null: false, foreign_key: true
  t.references :category, null: false, foreign_key: true
  t.datetime :registered_at
  t.string :status, default: 'registered' # registered, confirmed, withdrawn

  t.timestamps
end

add_index :team_category_registrations, [:team_id, :category_id], unique: true, name: 'index_team_category_unique'
```

---

### Group
Group container within a category for round-robin play.

```ruby
# Schema
create_table :groups do |t|
  t.references :category, null: false, foreign_key: true
  t.string :name, null: false # A, B, C, D
  t.integer :position # Order for display
  t.string :status, default: 'pending' # pending, in_progress, completed

  t.timestamps
end

add_index :groups, [:category_id, :name], unique: true
```

**Relationships:**
- `belongs_to :category`
- `has_many :group_teams`
- `has_many :teams, through: :group_teams`
- `has_many :group_matches`
- `has_many :group_standings`

---

### GroupTeam
Team assignment to a specific group.

```ruby
# Schema
create_table :group_teams do |t|
  t.references :group, null: false, foreign_key: true
  t.references :team, null: false, foreign_key: true
  t.integer :seed # Optional seeding within group

  t.timestamps
end

add_index :group_teams, [:group_id, :team_id], unique: true
```

**Business Rules:**
- Team can only be in one group per category
- Number of teams in group should match category.group_size

---

### GroupMatch
Round-robin match within a group.

```ruby
# Schema
create_table :group_matches do |t|
  t.references :group, null: false, foreign_key: true
  t.references :team_1, null: false, foreign_key: { to_table: :teams }
  t.references :team_2, null: false, foreign_key: { to_table: :teams }

  t.integer :team_1_score
  t.integer :team_2_score
  t.references :winner, foreign_key: { to_table: :teams }

  t.string :status, default: 'scheduled' # scheduled, in_progress, completed, cancelled
  t.datetime :scheduled_at
  t.datetime :started_at
  t.datetime :completed_at

  t.text :notes

  t.timestamps
end

add_index :group_matches, :group_id
add_index :group_matches, :status
add_index :group_matches, [:team_1_id, :team_2_id]
```

**Relationships:**
- `belongs_to :group`
- `belongs_to :team_1, class_name: 'Team'`
- `belongs_to :team_2, class_name: 'Team'`
- `belongs_to :winner, class_name: 'Team', optional: true`
- `has_one :match_schedule`

**Business Rules:**
- `team_1_id` != `team_2_id`
- Winner must be either team_1 or team_2 (or nil if incomplete)
- Scores required if status is 'completed'

---

### GroupStanding
Calculated standings for teams in a group (can be computed or cached).

```ruby
# Schema
create_table :group_standings do |t|
  t.references :group, null: false, foreign_key: true
  t.references :team, null: false, foreign_key: true

  t.integer :position # Rank within group
  t.integer :matches_played, default: 0
  t.integer :wins, default: 0
  t.integer :losses, default: 0
  t.integer :points, default: 0 # Based on win/loss rules
  t.integer :points_for, default: 0
  t.integer :points_against, default: 0
  t.integer :points_differential, default: 0

  t.jsonb :tiebreak_data, default: {} # Store head-to-head, etc.

  t.timestamps
end

add_index :group_standings, [:group_id, :position]
add_index :group_standings, [:group_id, :team_id], unique: true
```

**Relationships:**
- `belongs_to :group`
- `belongs_to :team`

**Calculation Logic:**
- Automatically updated when GroupMatch results are entered
- Position calculated based on tiebreak_rules from category

---

### Bracket
Knockout/elimination bracket (single or double elimination).

```ruby
# Schema
create_table :brackets do |t|
  t.references :category, null: false, foreign_key: true
  t.string :bracket_type, null: false # single_elim, double_elim, repechage
  t.string :sub_category # For Misto: 'A' or 'B'
  t.jsonb :structure, default: {} # JSON representation of bracket tree
  t.string :status, default: 'pending' # pending, in_progress, completed

  t.timestamps
end

add_index :brackets, [:category_id, :bracket_type]
add_index :brackets, [:category_id, :sub_category]
```

**Relationships:**
- `belongs_to :category`
- `has_many :bracket_matches`

**Structure JSON Example (single elimination):**
```json
{
  "rounds": [
    {
      "name": "Quarter-finals",
      "round_number": 1,
      "matches": 4
    },
    {
      "name": "Semi-finals",
      "round_number": 2,
      "matches": 2
    },
    {
      "name": "Final",
      "round_number": 3,
      "matches": 1
    },
    {
      "name": "Third Place",
      "round_number": 3,
      "matches": 1
    }
  ]
}
```

---

### BracketMatch
Individual match in knockout bracket.

```ruby
# Schema
create_table :bracket_matches do |t|
  t.references :bracket, null: false, foreign_key: true

  t.string :round_name # Quarter-finals, Semi-finals, Final, Third Place
  t.integer :round_number # 1, 2, 3, etc.
  t.integer :match_number # Position in round

  t.references :team_1, foreign_key: { to_table: :teams }
  t.references :team_2, foreign_key: { to_table: :teams }

  t.integer :team_1_score
  t.integer :team_2_score
  t.references :winner, foreign_key: { to_table: :teams }
  t.references :loser, foreign_key: { to_table: :teams }

  # For double elimination
  t.string :bracket_side # 'winners', 'losers', 'grand_final'

  # Links to next matches
  t.references :winner_next_match, foreign_key: { to_table: :bracket_matches }
  t.references :loser_next_match, foreign_key: { to_table: :bracket_matches }

  t.string :status, default: 'pending' # pending, ready, in_progress, completed
  t.datetime :scheduled_at
  t.datetime :started_at
  t.datetime :completed_at

  t.text :notes

  t.timestamps
end

add_index :bracket_matches, :bracket_id
add_index :bracket_matches, [:round_number, :match_number]
add_index :bracket_matches, :status
```

**Relationships:**
- `belongs_to :bracket`
- `belongs_to :team_1, class_name: 'Team', optional: true`
- `belongs_to :team_2, class_name: 'Team', optional: true`
- `belongs_to :winner, class_name: 'Team', optional: true`
- `belongs_to :loser, class_name: 'Team', optional: true`
- `belongs_to :winner_next_match, class_name: 'BracketMatch', optional: true`
- `belongs_to :loser_next_match, class_name: 'BracketMatch', optional: true`
- `has_one :match_schedule`

**Status Logic:**
- `pending` - Teams not yet determined
- `ready` - Both teams assigned, can be played
- `in_progress` - Match started
- `completed` - Result entered

---

### RepechageMatch
Repechage/playoff matches (2nd/3rd place teams competing for knockout spots).

```ruby
# Schema
create_table :repechage_matches do |t|
  t.references :category, null: false, foreign_key: true
  t.string :sub_category # For Misto: 'A' or 'B'

  t.integer :match_number
  t.references :team_1, null: false, foreign_key: { to_table: :teams }
  t.references :team_2, null: false, foreign_key: { to_table: :teams }

  t.integer :team_1_score
  t.integer :team_2_score
  t.references :winner, foreign_key: { to_table: :teams }

  # Link to bracket match this feeds into
  t.references :advances_to_match, foreign_key: { to_table: :bracket_matches }

  t.string :status, default: 'pending'
  t.datetime :scheduled_at
  t.datetime :completed_at

  t.timestamps
end

add_index :repechage_matches, [:category_id, :match_number]
```

---

### Court
Physical court/venue.

```ruby
# Schema
create_table :courts do |t|
  t.references :tournament, null: false, foreign_key: true
  t.string :name, null: false # Court 1, Court 2, etc.
  t.string :location
  t.boolean :active, default: true
  t.integer :display_order

  t.timestamps
end

add_index :courts, [:tournament_id, :name], unique: true
```

**Relationships:**
- `belongs_to :tournament`
- `has_many :match_schedules`

---

### MatchSchedule
Assignment of any match to a court and time.

```ruby
# Schema
create_table :match_schedules do |t|
  # Polymorphic - can schedule GroupMatch, BracketMatch, or RepechageMatch
  t.references :match, polymorphic: true, null: false

  t.references :court, null: false, foreign_key: true
  t.datetime :scheduled_start, null: false
  t.datetime :scheduled_end
  t.datetime :actual_start
  t.datetime :actual_end

  t.integer :estimated_duration_minutes, default: 30
  t.string :status, default: 'scheduled' # scheduled, in_progress, completed, cancelled, delayed

  t.text :notes

  t.timestamps
end

add_index :match_schedules, [:match_type, :match_id], unique: true
add_index :match_schedules, [:court_id, :scheduled_start]
add_index :match_schedules, :status
```

**Relationships:**
- `belongs_to :match, polymorphic: true`
- `belongs_to :court`

**Business Rules:**
- No overlapping matches on same court
- Team cannot have overlapping scheduled matches
- Validate minimum rest time between team's consecutive matches

---

### AuditLog
Track all administrative actions.

```ruby
# Schema
create_table :audit_logs do |t|
  t.references :tournament, null: false, foreign_key: true
  t.references :user, foreign_key: true

  t.string :action, null: false # create, update, delete, override
  t.string :resource_type # Team, Match, Bracket, etc.
  t.bigint :resource_id

  t.jsonb :changes, default: {} # Before/after data
  t.text :notes
  t.string :ip_address

  t.timestamps
end

add_index :audit_logs, [:tournament_id, :created_at]
add_index :audit_logs, [:resource_type, :resource_id]
add_index :audit_logs, :user_id
```

**Relationships:**
- `belongs_to :tournament`
- `belongs_to :user, optional: true`

---

## Entity Relationship Summary

```
Tournament
  ├── Categories (7: Master, Iniciantes, A, B, C, Misto, Pro)
  │     ├── Teams (via TeamCategoryRegistration)
  │     ├── Groups
  │     │     ├── GroupTeams
  │     │     ├── GroupMatches
  │     │     └── GroupStandings
  │     ├── Brackets
  │     │     └── BracketMatches
  │     └── RepechageMatches
  ├── Teams
  │     └── Players (via TeamPlayers)
  ├── Courts
  │     └── MatchSchedules (polymorphic to all match types)
  ├── Players
  └── AuditLogs

Users (global, can access multiple tournaments)
```

---

## Key Constraints & Validations

### Tournament Level
- At least 1 court required
- End date >= start date

### Team Level
- Exactly 2 players per team
- Players cannot be double-booked in same timeslot
- Team can register for multiple categories

### Category Level
- num_teams must match sum of group sizes (num_groups * group_size)
- Format-specific validations based on format_type

### Group Level
- Each group must have exactly category.group_size teams
- All teams in group must play each other once (round-robin)
- Number of matches per group = (group_size * (group_size - 1)) / 2

### Match Level
- Team cannot play itself
- Both teams must be from same group/bracket
- Scores required before marking completed
- Winner must be one of the two teams

### Scheduling Level
- No court double-booking
- No team double-booking
- Minimum rest time between team's matches (configurable)
- Match duration estimation for automatic scheduling

---

## Calculated/Virtual Fields

These are computed on-the-fly or cached:

### GroupStanding
- `position` - Calculated from points, tiebreakers
- `points_differential` - points_for - points_against
- All stats updated when GroupMatch results change

### Category Progress
- `completion_percentage` - Based on completed matches vs total
- `current_phase` - groups, repechage, knockout, completed

### Tournament Dashboard Metrics
- Total matches scheduled/completed
- Matches in progress
- Court utilization
- Upcoming matches by time block

---

## Special Category Handling

### Misto (Mixed) - A/B Split
After group stage completion:
1. Calculate all group standings
2. Rank 2nd place teams across all groups by tiebreak rules
3. Assign:
   - All 1st place (4 teams) → Category A
   - Best 2 second place → Category A
   - Worst 2 second place → Category B
   - All 3rd place (4 teams) → Category B
4. Create two separate brackets with sub_category 'A' and 'B'
5. Each runs independent knockout with finals

**Implementation:**
- `brackets` table with `sub_category` field
- Advancement logic in `advancement_rules` JSON
- UI shows split view after groups

### Pro - Double Elimination
- Two bracket records: winners and losers
- BracketMatch.bracket_side tracks which bracket
- Complex linking via winner_next_match and loser_next_match
- Grand final may require rematch if loser bracket winner beats undefeated

---

## Migration Sequence

Recommended order for creating migrations:

1. `tournaments`
2. `users`
3. `players`
4. `teams`
5. `team_players`
6. `categories`
7. `team_category_registrations`
8. `groups`
9. `group_teams`
10. `group_matches`
11. `group_standings`
12. `brackets`
13. `bracket_matches`
14. `repechage_matches`
15. `courts`
16. `match_schedules`
17. `audit_logs`

---

## Performance Considerations

### Indexes
All foreign keys indexed automatically.

Additional indexes needed:
- Composite indexes for unique constraints
- Status fields for filtering
- Scheduled times for calendar queries
- Tournament + date ranges for queries

### Caching
- Group standings can be cached and invalidated on match results
- Bracket structures can be cached once generated
- Tournament dashboard metrics should be cached with short TTL

### Denormalization
- GroupStanding table caches calculated values
- Consider denormalizing frequently accessed data as system grows

---

## Data Integrity Rules

### Cascading Deletes
- Tournament deletion → cascade to all related data
- Category deletion → cascade to groups, brackets, matches
- Team withdrawal → soft delete (mark status) not hard delete
- Match cancellation → soft delete (mark status)

### Audit Trail
- All updates to matches, brackets, standings logged in audit_logs
- Admin overrides specially flagged
- Include IP address and user info

### Concurrent Access
- Use optimistic locking for match results (version column)
- Advisory locks for bracket generation
- Transaction isolation for standing calculations
