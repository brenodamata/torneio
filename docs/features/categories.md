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

## Data Model Fields (with Flexibility)
Each category should have at least:
- `name`
- `day_number`
- `num_teams`
- `format_type` (e.g., `groups_knockout`, `mixed_split_AB`, `double_elim`)
- `num_groups`
- `group_size`
- `teams_advancing_from_group`: Serialized/JSON list if needed
- `repechage_enabled` (boolean)
- `knockout_type` (e.g. `single_elim`, `double_elim`)
- `tiebreak_rules`: String or JSON reference for custom ranking logic
- `special_logic`: JSON/text for arbitrary rules or admin overrides
- `schedule_notes` or `custom_rounds` for handling exceptions
- `display_order`, `ui_hint` (optional)

### Example (JSON-like for a "Misto" Category)
```json
{
  "name": "Misto",
  "day_number": 2,
  "num_teams": 12,
  "format_type": "mixed_split_AB",
  "num_groups": 4,
  "group_size": 3,
  "teams_advancing_from_group": ["top_1_to_A", "best_2_seconds_to_A", "rest_to_B"],
  "repechage_enabled": true,
  "knockout_type": "single_elim",
  "tiebreak_rules": "head_to_head_then_points_diff",
  "special_logic": "split_A_B_after_groups",
  "schedule_notes": "A/B bracket division after groups",
  "display_order": 6,
  "ui_hint": "Show split \"A\" and \"B\" after groups"
}
```

## Business Rules
- Team/category allocation predetermined by tournament director before play
- Category format logic must be reflected in automated bracket/scheduler
- Tie-break criteria for group and split phases strictly enforced

## Open Questions
- Further special cases for any category?
- Can brackets/format be reconfigured by admin mid-tournament?
  - A: Yes
