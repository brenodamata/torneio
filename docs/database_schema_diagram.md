# Database Schema Visual Diagram

This document provides a visual representation of the Torneio tournament management system database schema.

## Overall Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              TOURNAMENT                                      │
│  • name, description, dates, location, num_courts, status                   │
└────────┬────────────────┬─────────────┬──────────────┬─────────────┬────────┘
         │                │             │              │             │
    ┌────▼─────┐    ┌────▼────┐   ┌───▼────┐    ┌────▼────┐   ┌────▼─────┐
    │ CATEGORY │    │  TEAM   │   │ PLAYER │    │  COURT  │   │ AUDITLOG │
    │  (7 max) │    │ (dupla) │   │(jogador)│    │ (venue) │   │  (logs)  │
    └────┬─────┘    └────┬────┘   └───┬────┘    └────┬────┘   └──────────┘
         │               │            │              │
         │          ┌────┴────┐       │              │
         │          │ TEAM    │◄──────┘              │
         │          │ PLAYER  │                      │
         │          │(join 2) │                      │
         │          └─────────┘                      │
         │               │                           │
         │          ┌────┴──────────┐                │
         │          │ TEAM CATEGORY │                │
         │◄─────────┤ REGISTRATION  │                │
         │          │(registration) │                │
         │          └───────────────┘                │
         │                                           │
    ┌────┴─────────────────────────┐                │
    │                              │                │
┌───▼────┐                    ┌───▼────────┐       │
│ GROUP  │                    │  BRACKET   │       │
│ STAGE  │                    │   STAGE    │       │
└───┬────┘                    └───┬────────┘       │
    │                             │                │
    ├──► GROUP (A,B,C,D)          ├──► BRACKET     │
    │    └─► GROUP_TEAM           │    └─► BRACKET_MATCH
    │    └─► GROUP_MATCH ─────────┼────────┐       │
    │    └─► GROUP_STANDING       │        │       │
    │                             │        │       │
    └──► REPECHAGE_MATCH ─────────┘        │       │
         (playoffs)                        │       │
                                           │       │
                      ┌────────────────────┴───────▼───────┐
                      │         MATCH_SCHEDULE             │
                      │  (polymorphic: links any match     │
                      │   type to court + time)            │
                      └────────────────────────────────────┘
```

---

## Detailed Entity Breakdown

### Group Stage Flow

```
┌──────────┐      ┌───────────┐      ┌──────────────┐      ┌────────────────┐
│ CATEGORY │─────►│   GROUP   │─────►│  GROUP_TEAM  │      │  GROUP_MATCH   │
│          │      │  (A,B,C)  │      │ (assignment) │◄─────┤  (round robin) │
└──────────┘      └─────┬─────┘      └──────────────┘      └────────┬───────┘
                        │                                           │
                        │            ┌──────────────────┐           │
                        └───────────►│ GROUP_STANDING   │◄──────────┘
                                     │ (calculated rank)│
                                     └──────────────────┘
```

**Flow Description:**
1. Category defines the tournament division
2. Groups (A, B, C, D) are created within category
3. Teams are assigned to groups via GROUP_TEAM
4. GROUP_MATCH generates round-robin matches
5. GROUP_STANDING calculates and tracks rankings

---

### Knockout Stage Flow

```
┌──────────┐      ┌────────────────┐      ┌─────────────────┐
│ CATEGORY │─────►│ REPECHAGE      │─────►│ BRACKET_MATCH   │
│          │      │ (2nd/3rd place)│      │ (elimination)   │
└──────────┘      └────────────────┘      └────────┬────────┘
     │                                              │
     │            ┌────────────────┐                │
     └───────────►│    BRACKET     │◄───────────────┘
                  │ (single/double)│
                  └────────────────┘
                  • Winners Bracket ──┐
                  • Losers Bracket    ├─► BRACKET_MATCH (linked)
                  • Grand Final ──────┘
```

**Flow Description:**
1. Category determines advancement rules
2. REPECHAGE matches determine additional advancing teams (2nd/3rd place)
3. BRACKET defines the knockout structure
4. BRACKET_MATCH represents individual elimination matches
5. Matches link to next rounds via winner/loser progression

---

## Special Category Formats

### Misto (Mixed A/B Split)

```
                     GROUP STAGE COMPLETION
                              │
                    ┌─────────▼─────────┐
                    │ Rank 2nd Place    │
                    │ Teams Across All  │
                    │ Groups            │
                    └─────────┬─────────┘
                              │
              ┌───────────────┴───────────────┐
              │                               │
    ┌─────────▼─────────┐         ┌─────────▼─────────┐
    │   CATEGORY A      │         │   CATEGORY B      │
    │                   │         │                   │
    │ • All 1st (4)     │         │ • Worst 2nd (2)   │
    │ • Best 2nd (2)    │         │ • All 3rd (4)     │
    └─────────┬─────────┘         └─────────┬─────────┘
              │                             │
    ┌─────────▼─────────┐         ┌─────────▼─────────┐
    │  Bracket A        │         │  Bracket B        │
    │  (6 teams)        │         │  (6 teams)        │
    └─────────┬─────────┘         └─────────┬─────────┘
              │                             │
         ┌────▼────┐                   ┌────▼────┐
         │ Final A │                   │ Final B │
         └─────────┘                   └─────────┘
```

**Implementation Details:**
- Uses `Bracket.sub_category` field ('A' or 'B')
- Advancement logic stored in `Category.advancement_rules` JSON
- Two separate knockout tournaments run in parallel

---

### Pro (Double Elimination)

```
                         PRO CATEGORY
                              │
              ┌───────────────┴───────────────┐
              │                               │
    ┌─────────▼─────────┐         ┌─────────▼─────────┐
    │ WINNERS BRACKET   │         │  LOSERS BRACKET   │
    │                   │         │                   │
    │ Team A ────┐      │         │                   │
    │            │      │         │                   │
    │ Team B ────┤ W───┼─────────┼───► Next Round    │
    │            │      │         │                   │
    │ Team C ────┘ L────┼─────────┼───► Losers R1     │
    └───────────────────┘         └─────────┬─────────┘
                                            │
                  ┌─────────────────────────┘
                  │
         ┌────────▼─────────┐
         │  GRAND FINAL     │
         │                  │
         │ Winners Champ vs │
         │ Losers Champ     │
         └──────────────────┘
```

**Implementation Details:**
- Uses `BracketMatch.bracket_side` field ('winners', 'losers', 'grand_final')
- Teams get eliminated after 2 losses
- Complex linking via `winner_next_match_id` and `loser_next_match_id`

---

## Key Relationships

### Team Structure

```
┌──────────────────────────────────────┐
│              TEAM                    │
│         (dupla/pair)                 │
└──────┬───────────────────┬───────────┘
       │                   │
┌──────▼────────┐   ┌──────▼────────┐
│  TEAM_PLAYER  │   │  TEAM_PLAYER  │
│  position:    │   │  position:    │
│  "left"       │   │  "right"      │
└──────┬────────┘   └──────┬────────┘
       │                   │
┌──────▼────────┐   ┌──────▼────────┐
│   PLAYER 1    │   │   PLAYER 2    │
│   (jogador)   │   │   (jogador)   │
└───────────────┘   └───────────────┘
```

**Business Rule:** Each team must have exactly 2 players with positions 'left' and 'right'.

---

### Match Types (Polymorphic Scheduling)

```
┌───────────────────┐
│  GROUP_MATCH      │─────┐
└───────────────────┘     │
                          │
┌───────────────────┐     │     ┌──────────────────┐     ┌────────────┐
│  BRACKET_MATCH    │─────┼────►│ MATCH_SCHEDULE   │────►│   COURT    │
└───────────────────┘     │     │  (polymorphic)   │     │  + TIME    │
                          │     └──────────────────┘     └────────────┘
┌───────────────────┐     │
│ REPECHAGE_MATCH   │─────┘
└───────────────────┘
```

**Polymorphic Association:**
- `MatchSchedule.match_type` indicates which match type
- `MatchSchedule.match_id` references the specific match
- Prevents court and team double-booking

---

### Progression Links

```
┌──────────────────┐
│ BRACKET_MATCH 1  │
│ (Quarter-final)  │
└────┬────────┬────┘
     │        │
     │ Winner │ Loser (double elim only)
     │        │
┌────▼────┐   └────────────┐
│ BRACKET │                │
│ MATCH 5 │           ┌────▼────┐
│ (Semi)  │           │ BRACKET │
└─────────┘           │ MATCH 9 │
                      │ (Losers)│
                      └─────────┘

┌──────────────────┐
│ REPECHAGE_MATCH  │
│ (2nd place play) │
└────────┬─────────┘
         │
         │ Winner advances to
         │
    ┌────▼────────┐
    │ BRACKET     │
    │ MATCH       │
    │ (Quarters)  │
    └─────────────┘
```

**Link Fields:**
- `BracketMatch.winner_next_match_id` → Next match for winner
- `BracketMatch.loser_next_match_id` → Next match for loser (double elim)
- `RepechageMatch.advances_to_match` → Target bracket match

---

## Data Flow Summary

### 1. Setup Phase

```
Create Tournament
    ↓
Add Categories (Master, A, B, C, Iniciantes, Misto, Pro)
    ↓
Register Players
    ↓
Form Teams (2 players each)
    ↓
Register Teams for Categories
```

### 2. Group Stage

```
Create Groups within Categories
    ↓
Assign Teams to Groups
    ↓
Generate Round-Robin Matches
    ↓
Schedule Matches (assign courts & times)
    ↓
Play Matches & Enter Results
    ↓
Calculate Group Standings
```

### 3. Advancement Phase

```
Standard Categories:
  1st place → Direct to Quarters
  2nd/3rd place → Repechage
  Repechage Winners → Quarters

Misto Category:
  Rank all 2nd place teams
  Split into Category A (top 2) and Category B (bottom 2)
  1st place + best 2nd → Category A
  worst 2nd + 3rd place → Category B

Pro Category:
  All teams → Double elimination bracket
  (No group stage)
```

### 4. Knockout Stage

```
Generate Bracket Structure
    ↓
Seed Teams based on group results
    ↓
Create Bracket Matches
    ↓
Schedule Matches
    ↓
Play Matches
    ↓
Winners advance to next round
    ↓
Continue until Final
```

### 5. Scheduling System

```
Any Match Type (Group/Bracket/Repechage)
    ↓
Create MatchSchedule record
    ↓
Assign Court + Time
    ↓
Validate:
  • No court conflicts
  • No team double-booking
  • Minimum rest time between matches
    ↓
Confirm Schedule
```

### 6. Audit Tracking

```
Any Administrative Action
    ↓
Record in AuditLog:
  • User who made change
  • What changed (before/after)
  • When it changed
  • IP address
    ↓
Maintain complete audit trail
```

---

## Entity Count Summary

For a typical tournament with 12 teams per category:

| Entity | Approximate Count |
|--------|------------------|
| Tournament | 1 |
| Categories | 7 (Master, A, B, C, Iniciantes, Misto, Pro) |
| Teams | 84 (12 per category) |
| Players | ~168 (2 per team) |
| Groups | 28 (4 per category for 6 categories) |
| Group Matches | ~84 (3 matches per group of 3 teams) |
| Repechage Matches | ~24 (varies by category) |
| Bracket Matches | ~56 (varies by knockout format) |
| Courts | 4-8 |
| Match Schedules | ~164 (all matches scheduled) |

---

## Notes

- **Polymorphic Relationships:** MatchSchedule can reference any match type
- **Soft Deletes:** Teams and matches use status fields instead of hard deletes
- **Calculated Fields:** GroupStanding values are computed from match results
- **JSONB Fields:** Used for flexible rules (advancement_rules, tiebreak_rules, special_logic)
- **Audit Trail:** All changes tracked in AuditLog for transparency
- **Concurrent Access:** Optimistic locking and transactions ensure data integrity
