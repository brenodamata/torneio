# ActionCable Setup - Testing Instructions

## Changes Made to Fix Real-time Updates

### 1. Added ActionCable Meta Tag

**File**: `app/views/layouts/application.html.erb`

- Added `<%= action_cable_meta_tag %>` to the head section
- This provides the WebSocket URL to the JavaScript client

### 2. Mounted ActionCable Server

**File**: `config/routes.rb`

- Added `mount ActionCable.server => '/cable'`
- This creates the `/cable` endpoint for WebSocket connections

### 3. Enabled ActionCable in Development

**File**: `config/environments/development.rb`

- Uncommented `config.action_cable.disable_request_forgery_protection = true`
- This allows WebSocket connections in development mode

### 4. Added Logging

**Files**:

- `app/controllers/group_matches_controller.rb`
- `app/channels/group_standings_channel.rb`

Added detailed logging to help debug:

- When clients subscribe to the channel
- When broadcasts are sent
- Channel names being used

## How to Test

### Step 1: Restart the Rails Server

**IMPORTANT**: You MUST restart the Rails server for these changes to take effect!

```bash
# Stop the current server (Ctrl+C)
# Then start it again
bin/rails server
```

### Step 2: Test Real-time Updates

1. Open the group show page in **two different browser windows or tabs**

   - Example: `http://localhost:3000/groups/5`

2. Open the browser console in both windows (F12 or right-click → Inspect → Console)

3. Look for the connection message in the console:

   ```
   Connected to GroupStandingsChannel for group 5
   ```

4. In one window, update a match score and click "Save"

5. Watch the other window - the standings table should update automatically!

6. Check the console for the received message:
   ```
   Received standings update: {html: "..."}
   ```

### Step 3: Check Rails Logs

In your Rails server terminal, you should see:

```
Client subscribed to channel: group_standings:5
Broadcasting to channel: group_standings:5
HTML length: 1234
Broadcast completed
```

## Troubleshooting

### If the standings don't update:

1. **Check browser console** - Look for JavaScript errors or connection messages
2. **Check Rails logs** - Verify the broadcast is happening
3. **Verify WebSocket connection** - In browser dev tools, go to Network tab, filter by "WS" (WebSocket), you should see a connection to `/cable`
4. **Clear browser cache** - Sometimes old JavaScript is cached
5. **Hard refresh** - Ctrl+Shift+R (or Cmd+Shift+R on Mac)

### Common Issues:

- **"Failed to upgrade to WebSocket"** - Make sure you restarted the Rails server
- **No console messages** - Check that the Stimulus controller is loading
- **Broadcast not happening** - Check Rails logs for errors in the controller

## What Should Happen

When everything is working correctly:

1. You save a match score
2. The match updates via Turbo Streams (existing functionality)
3. The standings are recalculated
4. A broadcast is sent via ActionCable
5. ALL connected clients receive the update
6. The standings table updates with a subtle blue highlight animation
7. No page refresh needed!
