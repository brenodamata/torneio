---
description: Remove Player-Tournament Dependency
---

# Implementation Plan: Make Players Independent from Tournaments

## Current State Analysis

Currently, players are tightly coupled to tournaments:

- **Database**: `players` table has `tournament_id` foreign key (NOT NULL)
- **Model**: `Player` belongs_to `:tournament` with uniqueness validation scoped to `tournament_id`
- **Controller**: `PlayersController` is nested under tournaments and scopes all queries by tournament
- **Routes**: Players are accessed via `/tournaments/:tournament_id/players`

## Desired State

Players should be global entities that can participate in multiple tournaments:

- **Database**: Remove `tournament_id` from `players` table
- **Model**: Remove `belongs_to :tournament` association
- **Uniqueness**: Players should be unique globally (by name or email)
- **Teams**: Teams still belong to tournaments, but reference global players
- **Access**: Players can be managed globally and associated with tournaments through teams

## Implementation Steps

### 1. Database Migration

Create a migration to remove the tournament_id foreign key from players:

```ruby
# db/migrate/YYYYMMDDHHMMSS_remove_tournament_from_players.rb
class RemoveTournamentFromPlayers < ActiveRecord::Migration[8.1]
  def up
    # Remove the foreign key constraint
    remove_foreign_key :players, :tournaments

    # Remove the index on tournament_id and name
    remove_index :players, name: "index_players_on_tournament_id_and_name"

    # Remove the index on tournament_id
    remove_index :players, name: "index_players_on_tournament_id"

    # Remove the tournament_id column
    remove_column :players, :tournament_id

    # Add a unique index on name (or email if you prefer)
    add_index :players, :name, unique: true
  end

  def down
    # Add tournament_id column back
    add_column :players, :tournament_id, :integer

    # Add indexes back
    add_index :players, :tournament_id
    add_index :players, [:tournament_id, :name]

    # Add foreign key back
    add_foreign_key :players, :tournaments
  end
end
```

**Note**: Before running this migration, you'll need to handle duplicate player names across tournaments. You may want to:

- Merge duplicate players (if they're the same person)
- Rename players to make them unique (e.g., "John Doe" → "John Doe (Tournament 1)")

### 2. Update Player Model

**File**: `app/models/player.rb`

```ruby
class Player < ApplicationRecord
  # Associations
  has_many :team_players, dependent: :destroy
  has_many :teams, through: :team_players

  # Validations
  validates :name, presence: true, uniqueness: true
  # Consider adding email uniqueness if email is required
  # validates :email, uniqueness: true, allow_blank: true

  # Helper method to get tournaments this player has participated in
  def tournaments
    teams.includes(:tournament).map(&:tournament).uniq
  end
end
```

### 3. Update Tournament Model

**File**: `app/models/tournament.rb`

Remove the `has_many :players` association and add a method to get players:

```ruby
class Tournament < ApplicationRecord
  # Associations
  has_many :categories, dependent: :destroy
  has_many :courts, dependent: :destroy
  has_many :teams, dependent: :destroy
  has_many :audit_logs, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :num_courts, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true, inclusion: { in: %w[draft active completed cancelled] }
  validate :end_date_after_start_date

  # Get all players participating in this tournament
  def players
    Player.joins(:teams).where(teams: { tournament_id: id }).distinct
  end

  private

  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?

    if end_date < start_date
      errors.add(:end_date, "must be after start date")
    end
  end
end
```

### 4. Update PlayersController

**File**: `app/controllers/players_controller.rb`

Make the controller work globally instead of being scoped to tournaments:

```ruby
class PlayersController < ApplicationController
  before_action :set_player, only: [:show, :edit, :update, :destroy]

  def index
    @players = Player.order(:name)
  end

  def show
    @teams = @player.teams.includes(:tournament)
  end

  def new
    @player = Player.new
  end

  def create
    @player = Player.new(player_params)

    if @player.save
      redirect_to @player, notice: "Player was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @player.update(player_params)
      redirect_to @player, notice: "Player was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @player.destroy
    redirect_to players_url, notice: "Player was successfully deleted."
  end

  private

  def set_player
    @player = Player.find(params[:id])
  end

  def player_params
    params.require(:player).permit(:name, :email, :phone, :notes)
  end
end
```

### 5. Update Routes

**File**: `config/routes.rb`

Change players from nested under tournaments to a top-level resource:

```ruby
# Before:
resources :tournaments do
  resources :players
  # ... other nested resources
end

# After:
resources :players
resources :tournaments do
  # resources :players removed
  # ... other nested resources
end
```

### 6. Update Views

You'll need to update all player views to remove tournament context:

**Files to update**:

- `app/views/players/index.html.erb` - Remove tournament references
- `app/views/players/show.html.erb` - Show all tournaments this player participated in
- `app/views/players/new.html.erb` - Update form path
- `app/views/players/edit.html.erb` - Update form path
- `app/views/players/_form.html.erb` - Update form path

**Example for show page**:

```erb
<h1><%= @player.name %></h1>

<div>
  <strong>Email:</strong> <%= @player.email %>
</div>

<div>
  <strong>Phone:</strong> <%= @player.phone %>
</div>

<h2>Teams</h2>
<% @teams.group_by(&:tournament).each do |tournament, teams| %>
  <h3><%= tournament.name %></h3>
  <ul>
    <% teams.each do |team| %>
      <li><%= link_to team.name, [tournament, team] %></li>
    <% end %>
  </ul>
<% end %>

<%= link_to "Edit", edit_player_path(@player) %>
<%= link_to "Back", players_path %>
```

### 7. Update Teams Controller/Views

**File**: `app/controllers/teams_controller.rb`

Update the team creation/editing to select from all available players (not just tournament-scoped):

```ruby
def new
  @team = @tournament.teams.new
  @available_players = Player.order(:name)
end

def edit
  @available_players = Player.order(:name)
end
```

### 8. Handle Data Migration

Before deploying, you'll need to handle existing data:

**Option A**: Merge duplicate players

```ruby
# Create a rake task or run in console
Player.select(:name).group(:name).having("COUNT(*) > 1").each do |duplicate|
  players = Player.where(name: duplicate.name).order(:created_at)
  primary = players.first

  players[1..-1].each do |player|
    # Move team_players to primary player
    player.team_players.update_all(player_id: primary.id)
    # Delete duplicate
    player.destroy
  end
end
```

**Option B**: Rename duplicates

```ruby
# Create a rake task or run in console
Player.select(:name).group(:name).having("COUNT(*) > 1").each do |duplicate|
  players = Player.where(name: duplicate.name).order(:created_at)

  players.each_with_index do |player, index|
    next if index == 0 # Keep first one as-is
    tournament = player.teams.first&.tournament
    player.update(name: "#{player.name} (#{tournament&.name || 'Unknown'})")
  end
end
```

### 9. Update Tests

Update all tests that create players to not require tournament_id:

```ruby
# Before:
player = Player.create(name: "John Doe", tournament: tournament)

# After:
player = Player.create(name: "John Doe")
```

## Rollback Plan

If issues arise, you can rollback by:

1. Running the down migration to restore tournament_id
2. Reverting model, controller, and view changes
3. Restoring the original routes

## Testing Checklist

- [ ] Players can be created without a tournament
- [ ] Player names are globally unique
- [ ] Teams can still be created with players
- [ ] A player can be on teams in multiple tournaments
- [ ] Player show page displays all tournaments they've participated in
- [ ] Existing data is properly migrated (no duplicates or data loss)
- [ ] All existing functionality (team creation, bracket generation, etc.) still works

## Benefits

1. **Reusability**: Players can participate in multiple tournaments without duplication
2. **Data Integrity**: Single source of truth for player information
3. **Simplified Management**: Update player info once, reflects across all tournaments
4. **Better Analytics**: Track player performance across multiple tournaments
5. **Flexibility**: Players can be registered before tournament creation
