# Misto (Mixed) Category – Special Split Handling

## Group Phase (Recap)
- 12 teams, 4 groups of 3 (as in main categories)
- Each team plays all others in its group (standard round robin)

## A/B Split After Groups
- **Category A:**
  - All 1st place teams from each group (4 total)
  - 2 best 2nd place teams (total A = 6 teams)
- **Category B:**
  - 2 worst 2nd place teams (2 total)
  - All 3rd place teams from each group (4 total)
  - (total B = 6 teams)
- **Tiebreak Rules:**
  - Best/worst 2nd places decided by (in order):
    1. Most points
    2. Head-to-head if tied (for teams from same group)
    3. Points differential
    4. Additional rule or admin override if still tied
- Teams are sorted and assigned dynamically after last group result

## Bracket/Progression Logic
- **Category A Progression:**
  - 2 best 1st place teams (by group results) advance directly to semi-final
  - Remaining 2 1st place + 2 best 2nds play “repechage” for semi-final spots
  - Semi-final winners → Final
- **Category B Progression:**
  - 2 worst 2nd place teams go straight to semi-final
  - 4 3rd place teams pair in repechage; winners to semi-finals
  - Semi-final winners → Final
- All matches single elimination after split (no further groups)

## Data Model
- Teams retain reference to original group, new category assignment (A/B)
- Bracket structures for A and B stored independently, linked by original Misto category
- Calculation and assignment logic must be procedural and automatic (not manual)

## UI/Admin
- Group standings screen auto-splits and displays A/B brackets after last group result
- Visual “line” or divider for split; teams clearly labeled A/B
- Admin override possible for A/B assignment, with override logged
- Ability to export/print both brackets

## Business Rules & Edge Cases
- Ties affecting best/worst 2nd place handled by defined tiebreak sequence
- If a team is removed late, bracket recalculates, admin approval required
- All assignment logic must be reproducible/auditable from results
- If a group has a forfeit/invalid match, admin prompted to confirm A/B assignment

## Open Questions
- Can admin manually re-assign after split or is it locked? Admin can re-assing
- Is public-facing A/B split UI needed, or just admin/scorekeeper? Public-facing is needed
- Are extra medals/prizes given to both A and B champions? Yes, there will be two podium for Misto, one for A and another for Misto B
