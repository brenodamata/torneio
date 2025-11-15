# System Architecture

This document provides a comprehensive overview of the Torneio application's architecture, including system design, technical patterns, and key architectural decisions.

## Table of Contents
1. [High-Level Architecture](#high-level-architecture)
2. [Technology Stack](#technology-stack)
3. [Application Layers](#application-layers)
4. [Domain Model Architecture](#domain-model-architecture)
5. [Real-Time Architecture](#real-time-architecture)
6. [Scheduling & Conflict Detection](#scheduling--conflict-detection)
7. [Security & Authorization](#security--authorization)
8. [API Design](#api-design)
9. [Deployment Architecture](#deployment-architecture)
10. [Key Design Decisions](#key-design-decisions)

---

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         Client Layer                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Admin UI   │  │  Public UI   │  │ Scorekeeper  │      │
│  │  (Hotwire)   │  │  (Hotwire)   │  │     UI       │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                             ↕
                    TurboStreams/ActionCable
                             ↕
┌─────────────────────────────────────────────────────────────┐
│                    Rails Application Layer                   │
│  ┌────────────────────────────────────────────────────┐     │
│  │              Controllers (MVC)                      │     │
│  │  - TournamentsController  - MatchesController      │     │
│  │  - CategoriesController   - BracketsController     │     │
│  │  - GroupsController       - SchedulesController    │     │
│  └────────────────────────────────────────────────────┘     │
│  ┌────────────────────────────────────────────────────┐     │
│  │           Service Layer (Business Logic)           │     │
│  │  - BracketGeneratorService                         │     │
│  │  - StandingsCalculatorService                      │     │
│  │  - SchedulerService                                │     │
│  │  - ConflictDetectorService                         │     │
│  │  - TiebreakerService                               │     │
│  │  - MistoSplitterService                            │     │
│  └────────────────────────────────────────────────────┘     │
│  ┌────────────────────────────────────────────────────┐     │
│  │               Models (Domain Layer)                │     │
│  │  Tournament, Category, Team, Player, Group,        │     │
│  │  Match (GroupMatch, BracketMatch), Bracket, etc.   │     │
│  └────────────────────────────────────────────────────┘     │
│  ┌────────────────────────────────────────────────────┐     │
│  │                 Background Jobs                     │     │
│  │  - StandingsUpdateJob                              │     │
│  │  - BracketAdvancementJob                           │     │
│  │  - NotificationJob                                 │     │
│  │  - ScheduleOptimizationJob                         │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                             ↕
┌─────────────────────────────────────────────────────────────┐
│                      Data Layer                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │  PostgreSQL  │  │ Solid Cache  │  │ Solid Queue  │      │
│  │  (Primary)   │  │  (Caching)   │  │  (Job Queue) │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│  ┌──────────────┐                                           │
│  │ Solid Cable  │                                           │
│  │ (WebSockets) │                                           │
│  └──────────────┘                                           │
└─────────────────────────────────────────────────────────────┘
```

**Architecture Pattern:** Monolithic Rails application with service objects for complex business logic.

**Communication:** Server-driven UI using Hotwire (Turbo + Stimulus) for reactive updates without heavy JavaScript.

---

## Technology Stack

### Backend
- **Framework:** Ruby on Rails 8.1.1
- **Language:** Ruby 3.3+
- **Database:** PostgreSQL (production) / SQLite3 (development)
- **Job Queue:** Solid Queue
- **Caching:** Solid Cache
- **WebSockets:** Solid Cable (ActionCable backed by Solid)

### Frontend
- **HTML Rendering:** Rails Views (ERB)
- **JavaScript Framework:** Hotwire
  - **Turbo:** Page updates, form submissions, real-time updates
  - **Stimulus:** Lightweight JavaScript for interactivity
- **CSS Framework:** Tailwind CSS
- **Asset Pipeline:** Propshaft

### Infrastructure
- **Web Server:** Puma
- **Deployment:** Kamal (Docker-based)
- **HTTP Acceleration:** Thruster

### Development Tools
- **Testing:** Minitest (Rails default), Capybara (system tests)
- **Code Quality:** RuboCop (Omakase style), Brakeman, Bundler Audit
- **Debugging:** Debug gem

---

## Application Layers

### 1. Presentation Layer (Views + Controllers)

**Controllers:**
- Thin controllers following Rails conventions
- Delegate complex logic to service objects
- Handle authentication/authorization
- Respond with Turbo Stream updates for real-time UI

**Views:**
- ERB templates with Tailwind CSS
- Turbo Frames for isolated updates
- Turbo Streams for real-time broadcasts
- Partials for reusable components

**JavaScript (Stimulus):**
- Minimal JavaScript controllers for:
  - Drag-and-drop scheduling
  - Modal dialogs
  - Form validations
  - Interactive bracket editing

### 2. Application Layer (Service Objects)

Service objects encapsulate complex business logic:

```ruby
# Example service structure
app/services/
  ├── bracket_generator_service.rb
  ├── standings_calculator_service.rb
  ├── scheduler_service.rb
  ├── conflict_detector_service.rb
  ├── tiebreaker_service.rb
  ├── misto_splitter_service.rb
  └── double_elimination_service.rb
```

**Key Services:**

- **BracketGeneratorService:** Creates knockout brackets from group results
- **StandingsCalculatorService:** Computes group standings with tiebreakers
- **SchedulerService:** Assigns matches to courts and timeslots
- **ConflictDetectorService:** Validates no double-bookings
- **TiebreakerService:** Resolves ties based on category rules
- **MistoSplitterService:** Splits Misto category into A/B brackets
- **DoubleEliminationService:** Manages Pro category bracket flow

### 3. Domain Layer (Models)

**ActiveRecord Models:**
- Encapsulate database entities
- Define associations and validations
- Implement domain-specific methods
- Use callbacks sparingly (prefer explicit service calls)

**Concerns:**
```ruby
app/models/concerns/
  ├── scoreable.rb        # Shared scoring logic
  ├── schedulable.rb      # Shared scheduling logic
  └── auditable.rb        # Audit logging
```

### 4. Data Access Layer

**Database:**
- PostgreSQL with JSONB for flexible data (advancement_rules, tiebreak_rules)
- Foreign key constraints for referential integrity
- Database-level indexes for performance
- Partial indexes for conditional queries

**Migrations:**
- Versioned schema changes
- Rollback-safe migrations
- Data migrations separate from schema migrations

---

## Domain Model Architecture

### Aggregate Roots

The system is organized around these aggregate roots:

1. **Tournament** - Top-level aggregate
   - Owns: Categories, Courts, Teams, Players
   - Lifecycle: draft → active → completed

2. **Category** - Competition format aggregate
   - Owns: Groups, Brackets, Matches
   - Lifecycle: draft → groups_in_progress → knockout_in_progress → completed

3. **Group** - Group stage aggregate
   - Owns: GroupTeams, GroupMatches, GroupStandings
   - Lifecycle: pending → in_progress → completed

4. **Bracket** - Knockout stage aggregate
   - Owns: BracketMatches
   - Lifecycle: pending → in_progress → completed

### Entity Lifecycle State Machines

```ruby
# Tournament States
draft → active → completed
         ↓
      cancelled

# Category States
draft → groups_in_progress → knockout_in_progress → completed

# Match States
scheduled → in_progress → completed
                ↓
            cancelled

# Team States
active → withdrawn
   ↓
disqualified
```

### Value Objects

Potential value objects to extract:

- **Score:** Encapsulates team_1_score, team_2_score
- **TimeRange:** Encapsulates start/end times
- **AdvancementRule:** Encapsulates complex JSON logic
- **TiebreakerCriteria:** Ordered list of tiebreak rules

---

## Real-Time Architecture

### Turbo Streams & ActionCable

**Broadcasting Strategy:**

```ruby
# When a match result is entered:
1. Update database (GroupMatch, GroupStanding)
2. Broadcast updates via Turbo Streams:
   - "tournament_#{id}:matches" → All match updates
   - "category_#{id}:standings" → Standings table update
   - "group_#{id}:results" → Group-specific updates
   - "admin:notifications" → Admin alerts
```

**Channel Structure:**

```ruby
# app/channels/
├── tournament_channel.rb     # General tournament updates
├── category_channel.rb       # Category-specific updates
├── admin_channel.rb          # Admin notifications
└── public_channel.rb         # Public dashboard
```

**Update Flow:**

```
User enters match result
         ↓
Controller validates & saves
         ↓
Service updates standings
         ↓
Background job (optional)
         ↓
Broadcast Turbo Stream
         ↓
All connected clients receive update
         ↓
Turbo morphs DOM automatically
```

### Caching Strategy

**Multi-Level Caching:**

1. **HTTP Caching:** ETags for unchanged resources
2. **Fragment Caching:** Standings tables, brackets
3. **Database Caching:** Solid Cache for computed values
4. **Russian Doll Caching:** Nested cache dependencies

**Cache Invalidation:**

```ruby
# When GroupMatch updates:
- Invalidate group_standings_#{group_id}
- Invalidate category_dashboard_#{category_id}
- Invalidate tournament_overview_#{tournament_id}
```

---

## Scheduling & Conflict Detection

### Constraint Satisfaction Problem

Scheduling is modeled as a CSP:

**Variables:** Match assignments to (court, timeslot) pairs

**Domains:** Available courts × available timeslots

**Constraints:**
1. No court double-booking
2. No team double-booking (including players)
3. Minimum rest time between team's matches
4. Sequential round ordering (quarters before semis)
5. Category priority/preferences

### Algorithm Approach

**Phase 1: Greedy Assignment**
- Assign matches in priority order
- Fill earliest available slot satisfying constraints

**Phase 2: Local Optimization**
- Minimize team waiting time
- Balance court utilization
- Respect category time preferences

**Phase 3: Conflict Resolution**
- Detect conflicts via ConflictDetectorService
- Suggest automated swaps
- Escalate to manual admin resolution

### Real-Time Conflict Detection

```ruby
# On manual schedule change:
ConflictDetectorService.check(match_schedule)
  → Returns: {
       court_conflicts: [],
       team_conflicts: [],
       rest_time_warnings: []
     }
```

---

## Security & Authorization

### Authentication

**Strategy:** Rails `has_secure_password` (bcrypt)

```ruby
# Session-based authentication
# No API tokens (for now)
# Future: Add OAuth2 if needed
```

### Authorization

**Role-Based Access Control (RBAC):**

```ruby
# User Roles:
- admin:       Full access
- scorekeeper: Match results, scheduling only
- observer:    Read-only access
- public:      Public-facing views only
```

**Implementation Options:**

1. **Simple approach:** Controller-level checks
   ```ruby
   before_action :require_admin, except: [:index, :show]
   ```

2. **Future:** Pundit gem for policy objects

### Audit Logging

All privileged actions logged:

```ruby
# On any admin action:
AuditLog.create!(
  tournament: tournament,
  user: current_user,
  action: 'update',
  resource: match,
  changes: match.previous_changes,
  ip_address: request.remote_ip
)
```

---

## API Design

### Internal API (Hotwire)

**Primary interface:** HTML over the wire (Turbo Streams)

**JSON endpoints:** Minimal, for AJAX requests

---

## Deployment Architecture

### Development Environment

```yaml
Database: SQLite3
Cache: Memory
Queue: Async (in-process)
Cable: Async (in-process)
Server: Puma (1 worker, 3 threads)
```

### Production Environment (Kamal)

```yaml
Database: PostgreSQL (managed or self-hosted)
Cache: Solid Cache (database-backed)
Queue: Solid Queue (database-backed)
Cable: Solid Cable (database-backed)
Server: Puma (multiple workers)
Load Balancer: Kamal/Thruster
Container: Docker
Orchestration: Kamal
```

**Infrastructure:**

```
Internet
    ↓
[Load Balancer / Thruster]
    ↓
[Docker Container - Rails App]
    ↓
[PostgreSQL Database]
```

---

## Key Design Decisions

### 1. Monolith vs Microservices

**Decision:** Monolithic Rails application

**Rationale:**
- Team size: Small team, single codebase easier
- Domain: Tightly coupled (matches → standings → brackets)
- Real-time: Turbo Streams simpler in monolith
- Deployment: Single deployment easier to manage

### 2. Database Choice

**Decision:** PostgreSQL

**Rationale:**
- JSONB support for flexible schemas (advancement_rules)
- Solid's backing store compatibility
- Production-grade reliability
- Full-text search if needed

**Note:** Gemfile currently has SQLite3; will migrate to PostgreSQL.

### 3. Real-Time Strategy

**Decision:** Hotwire (Turbo Streams) over WebSocket frameworks

**Rationale:**
- Server-side rendering: Leverage Rails views
- Simplicity: No React/Vue complexity
- ActionCable: Built-in, proven technology
- SEO-friendly: HTML-first approach

### 4. Service Objects vs Fat Models

**Decision:** Service objects for complex business logic

**Rationale:**
- Bracket generation: Too complex for model
- Standings calculation: Involves multiple models
- Testability: Easier to test services in isolation
- Reusability: Services can be composed

**Where to use:**
- Multi-step processes
- Cross-aggregate operations
- Complex algorithms
- External API calls

**Where NOT to use:**
- Simple CRUD operations
- Single-model validations
- Association management

### 5. JSONB for Rules vs Separate Tables

**Decision:** JSONB for advancement_rules and tiebreak_rules

**Rationale:**
- Flexibility: Rules vary by category
- Complexity: Avoid excessive normalization
- Query performance: Rules rarely queried directly
- Admin UI: Easier to edit JSON than multiple records

**Trade-off:** Less type safety, harder to validate

### 6. Polymorphic MatchSchedule

**Decision:** Single polymorphic table for all match scheduling

**Rationale:**
- Unified scheduling logic
- Single conflict detection algorithm
- Simpler calendar views
- Easier to reschedule across match types

**Alternative considered:** Separate schedules per match type (rejected as too complex)

### 7. Soft Deletes vs Hard Deletes

**Decision:** Soft deletes (status flags) for teams and matches

**Rationale:**
- Audit trail preservation
- Referential integrity with historical data
- Ability to "uncancel" or "reinstate"
- Regulatory compliance

**Implementation:** Status columns (active/withdrawn/cancelled)

### 8. Background Jobs for Standings

**Decision:** Synchronous updates for now, async optional later

**Rationale:**
- Standings calculations are fast (< 100ms)
- Immediate feedback better UX
- Simplicity in v1
- Can move to async if performance degrades

### 9. Test Coverage Strategy

**Decision:** Focus on service objects and models, lighter on integration

**Rationale:**
- Business logic in services → high test priority
- Models have validations → test thoroughly
- Controllers are thin → lighter coverage
- System tests for critical paths only

**Coverage targets:**
- Services: 95%+
- Models: 90%+
- Controllers: 70%+
- Overall: 85%+

### 10. Internationalization (i18n)

**Decision:** English-only for v1, i18n-ready for v2

**Rationale:**
- Initial scope: Single tournament in Brazil (Portuguese/English)
- Rails i18n built-in: Easy to add later
- String extraction: Use I18n.t() from start

**Implementation:** Use I18n keys even for English strings to ease future translation.

---

## Architectural Patterns Summary

| Pattern | Usage | Rationale |
|---------|-------|-----------|
| MVC | Core structure | Rails convention |
| Service Objects | Complex business logic | Separation of concerns |
| Concerns | Shared model behavior | DRY principle |
| Decorators/Presenters | View logic | Keep views clean |
| State Machines | Entity lifecycle | Explicit state transitions |
| Repository (optional) | Data access abstraction | Future flexibility |
| Pub/Sub | Real-time updates | Turbo Streams broadcasts |
| Adapter | External integrations | Future-proofing |

---

**Database config:**

```yaml
# config/database.yml
production:
  adapter: postgresql
  encoding: unicode
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
  database: torneio_production
  username: torneio
  password: <%= ENV["DATABASE_PASSWORD"] %>
  host: <%= ENV["DATABASE_HOST"] %>
```

---

## Technology Radar

### Adopt
- Hotwire (Turbo + Stimulus)
- Tailwind CSS
- Solid Stack (Cache, Queue, Cable)
- Kamal deployment

### Trial
- ViewComponent for reusable UI

### Assess
- Stimulus Reflex (enhanced Hotwire)

---

## Conclusion

The Torneio architecture prioritizes:

1. **Simplicity:** Monolithic Rails app with proven patterns
2. **Developer productivity:** Rails conventions, Hotwire for real-time
3. **Performance:** Strategic caching, database optimization
4. **Maintainability:** Service objects, clear separation of concerns
5. **Real-time UX:** Turbo Streams for live updates
6. **Auditability:** Comprehensive logging of admin actions

This architecture supports the initial tournament requirements while remaining flexible for future growth and feature additions.
