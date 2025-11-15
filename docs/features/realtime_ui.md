# Real-Time Dashboard & UI

## Live Update Features
- Group standings, knockout brackets, and match results update live as results are entered
- Schedule view auto-updates with changes or delays
- Dashboard tiles for each major tournament metric (e.g., "games remaining today", "matches in progress")

## User Views
- **Public**: read-only access to standings, schedule, brackets, by category/court/team
- **Admin/Scorekeeper**: full details; inline result editing, real-time conflict alerts, notifications

## Main Dashboards
- Tournament overview (progress bar, remaining matches, live incident count)
- Category-specific: standings table and bracket (expand/collapse as needed)
- Court timeline: matches, current & next up, color-coded status
- Team-focused view: show all a team’s matches, results, current position

## Push & Update Mechanism
- Use ActionCable/Hotwire to push updates instantly to all connected clients
- Fallback: periodic polling/refresh if websocket unavailable

## UI/UX Design
- Responsive/mobile-first for use in gym/poolside/tablet/kiosk
- Interactive show/hide/filter for categories, rounds, courts
- Color coding and symbols for win/loss/advancement, court status, overdue, in-progress
- Keyboard and screenreader accessibility

## Notifications
- Admin/Scorekeeper: real-time alerts for new results, conflicts, or required approval
- "Toast" notifications for quick action confirmation/errors

## Reliability & Fallback
- Display persistent message if disconnected
- Automatic refresh/re-sync after loss of connection

## Accessibility
- High-contrast modes, clear labeling, multilingual if required

## Open Questions
- What data/views should be public vs admin-only?
- Share/export: screenshot, PDF, public kiosk display?
- Custom branding or client embedding needed?
- Should real-time features be opt-in (bandwidth/device issues)?
