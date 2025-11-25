# Torneio Implementation Roadmap

**Last Updated**: 2025-11-24 (Updated with Agent Recommendations)
**Current Completion**: 60-70%
**Status**: Active Development

---

## Overview

This roadmap outlines the implementation plan for completing the Torneio footvolley tournament management system. The project has a solid foundation with core infrastructure in place, and now needs the essential tournament gameplay features to become fully operational.

---

## Current State

### ✅ Completed Features

#### Core Infrastructure (100%)

- **Database Schema**: All 17 tables created and migrated
- **ActiveRecord Models**: All 20 models with proper associations and validations
- **Routing**: RESTful nested routes for all resources
- **Asset Pipeline**: Tailwind CSS, Hotwire/Turbo, Stimulus configured
- **Test Infrastructure**: Minitest framework with fixtures

#### CRUD Operations (90%)

- **Tournaments**: Full CRUD with beautiful UI (index, show, new, edit)
- **Categories**: Full CRUD nested under tournaments
- **Players**: Full CRUD with player management
- **Teams**: Full CRUD with team composition display
- **Groups**: Index and show views with live standings

#### Service Layer (60%)

- ✅ **GroupGeneratorService**: Generates balanced groups and round-robin matches
- ✅ **StandingsCalculatorService**: Calculates group standings with tiebreaker logic
- ✅ **BracketGeneratorService**: Creates single elimination brackets (basic)

#### Real-Time Features (70%)

- ✅ **ActionCable Integration**: GroupStandingsChannel broadcasts standings updates
- ✅ **Stimulus Controller**: Auto-updating standings tables with smooth animations
- ✅ **Live Match Scores**: Instant standings recalculation on score entry

#### Views & UI (70%)

- ✅ Comprehensive tournament management interface
- ✅ Category tabs (Overview, Teams, Tournament Structure)
- ✅ Live-updating group standings tables
- ✅ Inline match score editing with Turbo
- ✅ Responsive Tailwind CSS design
- ✅ Navigation header with tournament context

#### Data & Testing

- ✅ Comprehensive seed data (48 players, 24 teams, 7 categories)
- ✅ Service object tests with 100% coverage
- ✅ Model associations and validations tested

---

## Critical Gaps

### What's Missing (Prevents Tournament Operation)

1. **Bracket Match Results** ❌ - Cannot complete knockout stage matches
2. **Repechage System** ❌ - No 2nd/3rd place playoff matches
3. **Match Scheduling** ❌ - No court assignments or timeslots
4. **User Authentication** ❌ - No login or access control
5. **Misto A/B Split** ❌ - Special category logic missing
6. **Pro Double Elimination** ❌ - Special category logic missing
7. **Tournament State Workflow** ⚠️ - Partial (no phase advancement guards)
8. **Public Dashboard** ⚠️ - Partial (only group standings public)

---

## Implementation Plan

---

## Sprint 1: Complete Knockout Stage 🎯

**Goal**: Enable end-to-end tournament flow from registration to winner declaration

**Duration**: 1-2 weeks
**Priority**: HIGHEST - Blocks all tournament operations

### 1.1 Tournament State Workflow

**Why First**: Defines the phases (groups, repechage, bracket) that are essential for the advancement logic to know "where" we are. Prevents data inconsistencies.

**Tasks**:

- [ ] Add state machine for Category phases (registration, groups, repechage, knockout, completed)
- [ ] Implement transition guards (e.g., can't generate brackets if groups incomplete)
- [ ] Add "Advance Phase" button for admins
- [ ] Validate all group matches complete before repechage generation
- [ ] Validate all repechage matches complete before bracket generation
- [ ] Show phase progress indicators in UI
- [ ] Add flash messages for invalid state transitions
- [ ] Lock editing of past phases

**Files to Create/Modify**:

- `app/models/category.rb` (add state machine)
- `app/controllers/categories_controller.rb` (add advance_phase action)
- `app/views/categories/_phase_control.html.erb` (new)
- `test/models/category_test.rb` (add state transition tests)

**State Transitions**:

```
draft → registration_open → registration_closed →
groups_in_progress → groups_complete →
repechage_in_progress → repechage_complete →
knockout_in_progress → completed
```

**Acceptance Criteria**:

- Cannot generate groups twice for same category
- Cannot advance to knockout until all groups complete
- Admin sees clear "Next Step" prompts
- Invalid transitions show helpful error messages

---

### 1.2 Bracket Match Result Entry & Advancement

**Why Second**: Makes the knockout stage actually playable. Depends on the State Workflow to know when brackets are "active".

**Tasks**:

- [ ] **Verify and enhance BracketGeneratorService** (ensure structure is correct before building advancement)
- [ ] Create `BracketMatchesController` with update action
- [ ] Implement automatic winner advancement logic to next round
- [ ] Handle winner/loser propagation through `winner_next_match_id`
- [ ] Add inline score editing UI (similar to group matches)
- [ ] Create `BracketAdvancementService` for complex advancement logic
- [ ] Add ActionCable broadcast for bracket updates
- [ ] Show match status (pending, in_progress, completed)
- [ ] Prevent editing completed matches
- [ ] Handle bracket completion detection (tournament winner)

**Files to Create/Modify**:

- `app/controllers/bracket_matches_controller.rb` (new)
- `app/services/bracket_advancement_service.rb` (new)
- `app/views/bracket_matches/_match.html.erb` (new)
- `app/channels/bracket_channel.rb` (new)
- `app/javascript/controllers/bracket_controller.js` (new)
- `test/controllers/bracket_matches_controller_test.rb` (new)
- `test/services/bracket_advancement_service_test.rb` (new)

**Acceptance Criteria**:

- Admin can enter scores for bracket matches
- Winners automatically advance to next round
- Final match declares tournament winner
- Real-time updates for connected clients
- Cannot edit completed matches

---

### 1.3 Repechage System Implementation

**Why Third**: Complex logic that fits between Groups and Brackets.

**Tasks**:

- [ ] **Prototype RepechageGeneratorService early** to validate data model
- [ ] Create `RepechageMatchesController` with CRUD actions
- [ ] Build `RepechageGeneratorService` to identify participants
- [ ] Implement logic to extract 2nd/3rd place teams from group standings
- [ ] Generate repechage matches based on category `advancement_rules`
- [ ] Link repechage winners to specific bracket positions
- [ ] Add repechage section to category show page
- [ ] Show repechage progression flow visually
- [ ] Handle repechage completion before bracket starts

**Files to Create/Modify**:

- `app/controllers/repechage_matches_controller.rb` (new)
- `app/services/repechage_generator_service.rb` (new)
- `app/views/categories/_repechage.html.erb` (new)
- `app/views/repechage_matches/_match.html.erb` (new)
- `test/controllers/repechage_matches_controller_test.rb` (new)
- `test/services/repechage_generator_service_test.rb` (new)

**Business Logic**:

- 2nd place teams: Enter repechage quarterfinals
- 3rd place teams: Enter repechage round of 16
- Repechage winners: Fill bracket positions 5-8
- Category advancement_rules define exactly how teams flow

**Acceptance Criteria**:

- Repechage matches generated from group standings
- 2nd/3rd place teams enter at correct positions
- Repechage winners advance to main bracket
- UI shows repechage structure clearly

---

**Sprint 1 Deliverable**: Fully functional tournament from start to finish for standard categories (Master, Iniciantes, A, B, C)

---

## Sprint 2: Scheduling & Authentication 🗓️

**Goal**: Enable actual tournament day operations with security

**Duration**: 1-2 weeks
**Priority**: HIGH - Required for real tournament use

### 2.1 Basic Match Scheduling

**Why First**: Critical for tournament day operations - must know what court/time each match plays

**Tasks**:

- [ ] Create `MatchSchedulesController` (CRUD for schedules)
- [ ] Build `SchedulerService` to auto-assign matches to courts/times
- [ ] Implement `ConflictDetectorService` for double-booking prevention
- [ ] Validate team rest time between matches (configurable minimum)
- [ ] Add court management UI (CRUD for courts within tournament)
- [ ] Create schedule timeline view (list of matches by court/time)
- [ ] Allow manual schedule editing with drag-and-drop (future enhancement)
- [ ] Add "Auto-schedule all matches" button
- [ ] Show scheduling conflicts in UI with warnings

**Files to Create/Modify**:

- `app/controllers/match_schedules_controller.rb` (new)
- `app/controllers/courts_controller.rb` (new)
- `app/services/scheduler_service.rb` (new)
- `app/services/conflict_detector_service.rb` (new)
- `app/views/match_schedules/index.html.erb` (new)
- `app/views/courts/index.html.erb` (new)
- `test/services/scheduler_service_test.rb` (new)
- `test/services/conflict_detector_service_test.rb` (new)

**Business Logic**:

- Match duration: Configurable per category (default 20-30 min)
- Rest time: Minimum time between team matches (default 60 min)
- Court capacity: Number of simultaneous matches per court (usually 1)
- Conflicts: Team playing two matches at same time, court double-booked

**Acceptance Criteria**:

- All matches assigned to court + timeslot
- No team double-booked
- Minimum rest time enforced
- Schedule printable/exportable
- Manual override allowed with conflict warnings

---

### 2.2 User Authentication & Authorization

**Why Second**: Security essential before public deployment

**Tasks**:

- [ ] Implement login/logout with bcrypt (`has_secure_password`)
- [ ] Create `SessionsController` (new, create, destroy)
- [ ] Add `current_user` helper method
- [ ] Implement role-based access control (admin, scorekeeper, observer)
- [ ] Add `before_action :require_admin` to admin controllers
- [ ] Create public vs admin layouts
- [ ] Add login/logout links to navigation
- [ ] Integrate `current_user` with audit logging
- [ ] Seed admin user for development
- [ ] Add "Remember Me" functionality (optional)

**Files to Create/Modify**:

- `app/controllers/sessions_controller.rb` (new)
- `app/controllers/application_controller.rb` (add auth helpers)
- `app/views/sessions/new.html.erb` (login form)
- `app/views/layouts/public.html.erb` (new)
- `app/helpers/sessions_helper.rb` (new)
- `test/controllers/sessions_controller_test.rb` (new)

**User Roles**:

- **Admin**: Full access (create tournaments, edit results, manage users)
- **Scorekeeper**: Enter match results only
- **Observer**: Read-only access (view standings, schedules)
- **Public**: No login required, view public pages only

**Acceptance Criteria**:

- Users can login with email/password
- Admin routes protected from non-admins
- Scorekeepers can only edit match scores
- Public pages accessible without login
- Audit log tracks who made changes

---

### 2.3 Enhanced UI & Progress Indicators

**Tasks**:

- [ ] Add tournament dashboard showing overall progress
- [ ] Show completion percentage for each category
- [ ] Add "Current Phase" indicator (e.g., "Groups: 12/24 matches complete")
- [ ] Create breadcrumb navigation
- [ ] Add quick stats cards (total teams, matches, courts)
- [ ] Improve mobile responsiveness
- [ ] Add loading spinners for async operations

**Files to Create/Modify**:

- `app/views/tournaments/dashboard.html.erb` (new)
- `app/views/shared/_progress_indicator.html.erb` (new)
- Tailwind config for custom progress bars

**Acceptance Criteria**:

- Admin sees tournament progress at a glance
- Clear visual indicators for what needs attention
- Mobile-friendly navigation
- Loading states for all async actions

---

**Sprint 2 Deliverable**: Secure, multi-user system with functional scheduling ready for real tournament use

---

## Sprint 3: Special Categories & Polish ✨

**Goal**: Complete all 7 category types and enhance public experience

**Duration**: 2-3 weeks
**Priority**: MEDIUM - Expands functionality

### 3.1 Misto Category A/B Split Logic

**Why First**: Completes the second-most common special category

**Tasks**:

- [ ] Build `MistoSplitterService` to rank 2nd place teams across groups
- [ ] Implement split algorithm (top 6 → Category A, bottom 6 → Category B)
- [ ] Generate two separate brackets (A bracket, B bracket)
- [ ] Add split visualization to category show page
- [ ] Allow admin override of A/B assignments
- [ ] Show why each team was assigned to A or B (ranking logic)
- [ ] Create dual bracket display for Misto

**Files to Create/Modify**:

- `app/services/misto_splitter_service.rb` (new)
- `app/views/categories/_misto_split.html.erb` (new)
- `test/services/misto_splitter_service_test.rb` (new)

**Business Logic** (from docs/features/misto_category.md):

- 4 groups of 3 teams each (12 teams total)
- Round-robin within groups
- Rank all 2nd place teams by: wins → differential → points for
- Top 6 second-place teams → Category A bracket
- Bottom 6 second-place teams → Category B bracket
- Separate finals for A and B

**Acceptance Criteria**:

- Misto category generates 4 groups correctly
- After groups, system ranks 2nd place teams
- Split into A/B happens automatically
- Two separate brackets displayed
- Admin can manually adjust A/B assignments

---

### 3.2 Pro Category Double Elimination

**Why Second**: Completes all category types

**Tasks**:

- [ ] Build `DoubleEliminationService` for Pro category
- [ ] Implement winners bracket and losers bracket generation
- [ ] Handle complex match linking (loser drops to losers bracket)
- [ ] Implement grand final logic (loser bracket winner gets rematch if they win)
- [ ] Add visual distinction between winners/losers bracket
- [ ] Track bracket side for each match
- [ ] Handle the 14-match Pro tournament structure

**Files to Create/Modify**:

- `app/services/double_elimination_service.rb` (new)
- `app/views/brackets/_double_elimination.html.erb` (new)
- `test/services/double_elimination_service_test.rb` (new)

**Pro Category Structure** (from docs/features/pro_category.md):

- 8 teams, no groups
- Winners Bracket: 4 matches (quarterfinals, semis, final)
- Losers Bracket: 7 matches (complex flow)
- Grand Final: 1 match (winners bracket champ vs losers bracket champ)
- If loser bracket winner wins grand final, rematch required
- Total: Up to 14 matches

**Acceptance Criteria**:

- Pro category generates double elimination bracket
- Losers correctly drop to losers bracket
- Grand final rematch triggers if needed
- Visual bracket shows both sides clearly

---

### 3.3 Public Dashboard & Real-time Enhancements

**Why Third**: Improves spectator experience

**Tasks**:

- [ ] Create public tournament overview dashboard
- [ ] Add "Now Playing" section showing active matches
- [ ] Build court timeline view (what's playing on each court)
- [ ] Implement team-focused view (all matches for one team)
- [ ] Add tournament progress visualization
- [ ] Create mobile-responsive public views
- [ ] Add color-coded match status (upcoming, live, completed)
- [ ] Implement public kiosk mode (full-screen, auto-refresh)
- [ ] Add tournament leaderboard (overall standings across categories)

**Files to Create/Modify**:

- `app/views/public/tournaments/show.html.erb` (new)
- `app/views/public/dashboard.html.erb` (new)
- `app/controllers/public_controller.rb` (new)
- `app/javascript/controllers/auto_refresh_controller.js` (new)

**Features**:

- **Live Match Feed**: Shows all in-progress matches with live scores
- **Court View**: Timeline of matches per court (past, current, upcoming)
- **Team View**: Search for a team, see all their matches
- **Category View**: Standings, brackets, results for one category
- **Kiosk Mode**: For displaying on TVs at tournament venue

**Acceptance Criteria**:

- Public can view tournament without login
- Real-time updates for all public views
- Mobile-friendly responsive design
- Kiosk mode works on large displays

---

### 3.4 Reports & Export

**Why Fourth**: Documentation and record-keeping

**Tasks**:

- [ ] PDF export of brackets (using Prawn gem)
- [ ] CSV export of all results
- [ ] Printable match schedules by court
- [ ] Final standings reports per category
- [ ] Tournament summary statistics
- [ ] Team performance reports

**Files to Create/Modify**:

- `app/services/pdf_generator_service.rb` (new)
- `app/views/reports/bracket.pdf.erb` (new)
- `app/controllers/reports_controller.rb` (new)

**Acceptance Criteria**:

- Admins can download printable brackets
- Results exportable as CSV
- Tournament summary PDF generated
- Reports include all relevant data

---

**Sprint 3 Deliverable**: All 7 category types functional, beautiful public interface, complete tournament management system

---

## Future Enhancements (Backlog)

### Phase 4: Advanced Features

- [ ] **Advanced Scheduling**

  - Drag-and-drop schedule editor with Stimulus
  - Automated schedule optimization algorithm
  - Rain delay and mass rescheduling tools
  - SMS notifications for upcoming matches

- [ ] **Enhanced Tiebreakers**

  - Head-to-head record calculation
  - Multi-way tie resolution (3+ teams tied)
  - Configurable tiebreak rules per category
  - Manual override with audit trail

- [ ] **Third Place Matches**

  - Bronze medal match generation
  - Integration with bracket flow
  - Scheduling third place matches

- [ ] **Admin Tools**

  - Bulk operations (mass result entry, team imports)
  - Bracket locking mechanism
  - Manual override logging
  - Undo/rollback functionality
  - Admin notification dashboard

- [ ] **Background Jobs**

  - Async standings calculation with Solid Queue
  - Scheduled bracket generation
  - Email notifications
  - Data export jobs

- [ ] **Performance Optimization**

  - Implement caching strategy with Solid Cache
  - Database query optimization
  - ViewComponents for complex partials
  - Fragment caching for standings

- [ ] **Multi-Tournament Support**
  - Tournament templates
  - Copy tournament structure
  - Season/series tracking
  - Historical analytics

---

## Technical Debt

### Known Issues to Address

1. **BracketGeneratorService** needs enhancement for edge cases
2. No validation preventing group regeneration after matches started
3. No protection against editing completed matches
4. Missing error handling in several controllers
5. Controller tests incomplete (only services tested)
6. Minimal JavaScript (only one Stimulus controller)
7. AuditLog model exists but not being used
8. Background jobs mentioned in architecture but not implemented

---

## Success Metrics

### Definition of Done (Project Complete)

- [ ] Can run a complete tournament from registration to winner
- [ ] All 7 category types working correctly
- [ ] Scheduling with conflict detection operational
- [ ] User authentication with role-based access
- [ ] Real-time updates for all public views
- [ ] Mobile-responsive UI
- [ ] Comprehensive test coverage (>80%)
- [ ] Production deployment on Kamal
- [ ] Documentation complete for end users

---

## Development Guidelines

### Coding Standards

- Follow Rails conventions and RESTful design
- Service objects for complex business logic
- Thin controllers, fat services
- Comprehensive tests for all service objects
- Real-time updates via ActionCable where beneficial
- Responsive Tailwind CSS styling

### Git Workflow

- Feature branches for each task
- Descriptive commit messages
- Tests must pass before merging
- Code review for major features

### Testing Strategy

- Unit tests for all models and services
- Controller tests for all CRUD actions
- System tests for critical user flows
- Test data in fixtures and seeds

---

## Questions & Decisions Log

### Open Questions

- Should we support single-elimination without groups for small tournaments?
- How to handle tournament cancellations or postponements?
- Should teams be able to view their own schedule separately?
- Do we need SMS/email notifications for matches?

### Key Decisions

- **Real-time strategy**: ActionCable with Turbo Streams (not polling)
- **Authentication**: Session-based with bcrypt (not Devise)
- **Scheduling algorithm**: Manual first, auto-optimization later
- **Special categories**: Build after standard categories work
- **Mobile support**: Responsive design (not native app)

---

**Last Updated**: 2025-11-24
**Next Review**: After Sprint 1 completion
