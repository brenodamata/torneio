# Group Stage

## Purpose & Flow
- Automatically assign teams to groups based on the category's config (number of teams, groups, group size)
- Groups must be balanced, using random draw or seeding if defined for the tournament
- Each group: round-robin (every team plays every other in the group)
- Results update standings live, using category-specific points/tiebreak logic

## Configuration & Model
- Driven by category fields: `num_groups`, `group_size`, `format_type`, `tiebreak_rules`, `special_logic`
- Group entity relates to category, teams, and group matches
- All group logic is dynamic based on the category’s setup (not hardcoded per category)

## Tiebreak & Advancement Logic
- Applies tiebreaker rules in order (e.g., head-to-head, points differential, others if configured)
- Classification determines which teams advance directly, go to repechage, or are split (for "Misto")
- Advancement rules are stored with each category, parsed by bracket generator

## UI/Admin Features
- Admin can view/edit group assignments and results
- Live-updating group standings table shows rank, points, tiebreak paths, and lines of advancement
- For special categories (like "Misto"), UI dynamically splits/divides after group phase
- Warnings if an admin tries to enter duplicate or invalid matches

## Data Model & Persistence
- `Group`: id, category_id, name (A/B/C/D), team_ids, standings, results
- `GroupMatch`: id, group_id, team_1, team_2, score_1, score_2, status
- Standings auto-updated as results come in

## Business Rules
- No team can be in two groups in the same category
- All group matches must be played before proceeding to next phase
- Admin override allowed but triggers an audit log entry

## Edge Cases
- Multi-team ties where head-to-head forms a cycle resolved by next-level tiebreaker
- Late team addition/removal triggers group regeneration (admin approval required)

## Open Questions
- How to visualize cutoff or advancement lines for public users?
- Should admins be able to re-draw groups after results start coming in? No
- Is there a need for fair drawing/seeding algorithms, or always random? Admins will choose groups manually
- API for group results required by external reporting? No
