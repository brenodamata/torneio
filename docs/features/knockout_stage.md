# Knockout & Repechage Stage

## Bracket Entry & Team Selection
- Advancing teams (and path) are determined by category configuration (group winners, repechage winners, or via special logic for "Misto")
- Bracket is generated automatically at end of group phase
- Seeding can be randomized or based on group phase results/ranking

## Bracket & Flow Logic
- Supports single elimination (standard), double elimination ("Pro"), or custom bracket/repescagem flows
- Quarter-finals, semi-finals, finals are auto-populated based on advancing teams
- Repechage: for categories with repescagem, 2nd/3rd ranked teams from group phase play crossing matches; winners progress into normal bracket
- Bracket generator considers special cases (ex: "Misto" A/B split; "Pro" loser's bracket tree)
- Subsequent matches autogenerate after results are entered for each round

## Data Model & Persistence
- `Bracket`: id, category_id, structure (JSON), round/state info
- `BracketMatch`: id, bracket_id, round, team_1, team_2, score_1, score_2, status, winner/loser links

## Admin UI/UX
- Visual bracket editor: drag/drop teams, manual result input, automatic advance/reset
- Manual override for any result, all changes logged
- Admin tool to "advance round" once all results in
- Warnings when incomplete scores or late result edits
- Ability to export bracket (PDF/image/CSV) (optional - nice to have)

## Business Rules & Edge Cases
- Teams cannot play themselves, repeat pairing in same round
- If a team scratches/drops late, bracket must be recalculated with admin confirmation
- Progression follows configured logic exactly; warnings if capacity/slots don’t match
- Bracket can be locked/frozen at admin command

## Open Questions
- Can admins swap team seeds/matchups after bracket is built? Yes
- Is double elimination or third-place match needed for any other category? Third-place is needed for every category
- Public bracket export/share needs or just internal? We need a public-facing view for people to see the groups and brackets
- Should finals/bronze match scheduling be automatic or admin-scheduled? automatic
