# Scheduling & Court Management

## Configuration & Setup
- Number of courts, their IDs/names, and location (if multi-site)
- Tournament day start/end times; break periods and unavailable slots
- Category-specific constraints (priority, preferred time windows)
- Match duration defaults per phase (group, quarterfinal, etc)

## Scheduler Logic
- Assigns each match to a court/timeslot, prioritizing: minimal waiting for teams, minimal overlap per team
- Fills early rounds top-down, ensuring sufficient rest for teams/players with consecutive matches
- Constraints:
  - No team (nor player) can play two matches simultaneously
  - No two matches on same court, same time
  - Category order and advancement (e.g., quarters after groups) respected
- Scheduler may batch generate all matches or operate round-by-round as prior matches conclude

## Real-Time Conflict Detection
- When admin manually assigns or edits a match, checks for overlap instantly
- Warnings & block: double-booked team or unavailable court
- Metrics: visual warning on tight turnarounds (< X minutes rest)

## Data Model
- `Court`: id, name, location
- `Timeslot`: id, day, start, end
- `MatchAssignment`: match_id, court_id, timeslot_id, status

## Admin UI/UX
- Visual schedule/timetable: by court and by team
- Highlight conflicts, drag/drop for manual reordering
- Approve/reject suggested swaps to resolve tight schedules
- Export: printable and mobile-friendly schedule

## Edge Cases & Business Rules
- Rain/incident: admin can suspend/move all future matches with single action
- Overtime/late matches: auto-rescheduler can shift downstream matches
- Extra/unscheduled matches: admin manually inserts and assigns
- Partial category re-draw/rerun triggers rescheduler

## Open Questions
- Public view: only per-category schedule or full by court/team/day?
- External calendar/API export?
- Is mobile-reflow layout needed for teams/coaches/players?
