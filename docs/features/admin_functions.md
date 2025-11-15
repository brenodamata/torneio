# Admin Functions

## Roles & Permissions
- Admin users can: edit all data, override rules, access audit logs, export/import
- (Optional) Scorekeeper user: restricted to results/scheduling only
- Read-only observer role (optional, for audit or press)

## Main Admin Flows/Actions
- Add/edit/delete teams and players
- Assign teams to categories, adjust or remove as needed
- Manual placement within group or bracket (pre-draw)
- Enter/Edit match results: all phases (group, knockout, etc.)
- Advance bracket round, trigger next phase
- Reschedule matches (with all constraints checked)
- Resolve anti-conflict warnings (double-booked, tight turnaround)
- Manual override: force-edit team, match, bracket, or schedule
- Print/export data: standings, matches, brackets, schedule (CSV/PDF/image)

## Scheduling & Court Tools
- Drag/drop timetable by court or team
- Detects, highlights, and must resolve any conflicts before schedule can be locked
- Mass shift (e.g., "rain delay" moves all matches down/time forward)
- Partial re-draw or reschedule for a category/round only

## Results & Bracket Management
- Visual bracket and group tables for each category
- Allows re-running group/seeding/bracket draw before start
- Bracket lock: prevent changes after confirmation
- Results can be corrected post-hoc, triggers audit log & notifications

## Notification & Error Handling
- Admin dashboard: all actions, upcoming issues, pending results/approvals
- Immediate error or warning if action would break constraints
- Notification for any manual override or post-lock change
- Logging of all admin activity

## Open Questions
- Is there a granular permission system needed (per category, per action)?
- Will admins need API/bulk upload capability for results/teams?
- Is an "undo" or rollback mechanism required for mistakes?
- Should we log every action with user ID and timestamp?
- Are mass action (multi-match or multi-team) edits a priority?
