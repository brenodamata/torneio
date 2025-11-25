# Real-time Standings Updates with ActionCable

## Overview

This implementation adds real-time updates to the group standings table using ActionCable. When a match score is saved, the standings table automatically updates for all connected users without requiring a page refresh.

## Components Created

### 1. ActionCable Channel

- **File**: `app/channels/group_standings_channel.rb`
- **Purpose**: Manages WebSocket subscriptions for group-specific standings updates
- Clients subscribe to a specific group and receive updates when standings change

### 2. Stimulus Controller

- **File**: `app/javascript/controllers/group_standings_controller.js`
- **Purpose**: Handles the client-side ActionCable subscription and DOM updates
- Features:
  - Automatically connects to the GroupStandingsChannel when the page loads
  - Listens for standings updates
  - Replaces the table body with new HTML when updates are received
  - Adds a subtle animation to indicate the update

### 3. Partial Template

- **File**: `app/views/groups/_standings_table_body.html.erb`
- **Purpose**: Reusable template for the standings table body
- Used both for initial page render and ActionCable broadcasts

### 4. Controller Updates

- **File**: `app/controllers/group_matches_controller.rb`
- **Changes**: Added `broadcast_standings_update` method
- **Purpose**: After updating standings, broadcasts the new HTML to all subscribed clients

### 5. View Updates

- **File**: `app/views/groups/show.html.erb`
- **Changes**:
  - Added Stimulus controller data attributes
  - Replaced inline tbody with partial render

### 6. CSS Animation

- **File**: `app/assets/stylesheets/application.css`
- **Purpose**: Subtle blue highlight animation when standings update

### 7. Import Map

- **File**: `config/importmap.rb`
- **Changes**: Added ActionCable pin for JavaScript imports

## How It Works

1. **Page Load**: When a user visits the group show page, the Stimulus controller initializes and subscribes to the GroupStandingsChannel for that specific group

2. **Match Score Update**: When any user saves a match score:

   - The GroupMatchesController updates the match
   - Standings are recalculated via StandingsCalculatorService
   - The controller renders the standings partial to HTML
   - The HTML is broadcast to all subscribed clients via ActionCable

3. **Real-time Update**: All connected clients receive the broadcast and:
   - The Stimulus controller receives the new HTML
   - The table body is replaced with the updated standings
   - A subtle animation plays to indicate the update

## Benefits

- **No Page Refresh**: Users see updates instantly without refreshing
- **Multi-user Support**: All users viewing the same group see updates simultaneously
- **Smooth UX**: Subtle animation provides visual feedback
- **Efficient**: Only the table body is updated, not the entire page

## Testing

To test the implementation:

1. Open the group show page in two different browser windows/tabs
2. In one window, update a match score
3. Observe that the standings table updates in both windows automatically
4. Notice the subtle blue highlight animation indicating the update
