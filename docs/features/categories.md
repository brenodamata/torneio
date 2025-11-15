# Categories and Formats

## List of Categories
- Master
- Iniciantes
- A
- B
- C
- Misto
- Pro

## Category Details

### Master, Iniciantes, A, B, C
- **Day:**
  - Master, Iniciantes: Day 1
  - A, B, C: Day 2
- **Teams:** 12 per category
- **Format:**
  - Group phase (4 groups of 3)
  - Group winners advance directly to quarter-finals
  - 2nd and 3rd place in each group go to repechage (cross matchup)
  - Repechage winners advance to quarter-finals to face group winners
  - Single elimination knockout: Quarters → Semis → Final

### Misto (Mixed)
- **Day:** 2
- **Teams:** 12
- **Format:**
  - Group phase: 4 groups of 3
  - After group:
    - All 1st place & 2 best 2nd place teams → Category A
    - 2 lowest 2nd place & 4 third place teams → Category B
  - Category A:
    - 2 best 1st place direct to semi-final
    - 2 other 1st place teams + 2 best 2nd place teams in a repechage (winners to semi)
    - Single elimination to final
  - Category B:
    - 2 lowest 2nd place direct to semi-final
    - 4 third place teams, repechage for 2 semi-final spots
    - Single elimination to final
- **Tie-breaker:**
  - Head-to-head result
  - Point differential

### Pro
- **Day:** 2
- **Teams:** 8
- **Format:**
  - Double elimination bracket (winners and losers bracket)
  - 14 matches total

## Data Model Fields
- Each category should have:
  - `name`
  - `day_number`
  - `num_teams`
  - `format_type` (e.g., `groups_knockout`, `mixed_split_AB`, `double_elim`)
  - Specific rules as attributes

## Business Rules
- Team/category allocation predetermined by tournament director before play
- Category format logic must be reflected in automated bracket/scheduler
- Tie-break criteria for group and split phases strictly enforced

## Open Questions
- Further special cases for any category?
- Can brackets/format be reconfigured by admin mid-tournament?
    - A: Yes
