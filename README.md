# Claude Stop Notifier

Push notifications to your phone when Claude Code stops and is waiting for input. Only sends notifications when your Mac has sleep prevention active (e.g., Amphetamine, Lungo, or `caffeinate`).

## Why?

When running long Claude Code tasks, you might step away from your computer. This tool pings your phone when Claude finishes so you know to come back and continue the conversation.

The sleep prevention check ensures you only get notifications when you're intentionally away (indicated by keeping your Mac awake), not during normal usage.

## Prerequisites

- macOS
- [Claude Code](https://claude.ai/download) CLI
- [ntfy](https://ntfy.sh) app on your phone

## Setup

### 1. Install ntfy on your phone

- **iOS**: [App Store](https://apps.apple.com/app/ntfy/id1625396347)
- **Android**: [Play Store](https://play.google.com/store/apps/details?id=io.heckel.ntfy)

### 2. Subscribe to your topic

1. Open the ntfy app
2. Tap the `+` button
3. Enter a unique topic name (e.g., `claude-stop-yourname`)
4. Save

> **Note**: Anyone who knows your topic name can send you notifications. Use something unique and hard to guess.

### 3. Configure the script

Edit `notify-stop.sh` and set your topic name on line 6:

```bash
NTFY_TOPIC="claude-stop-yourname"
```

### 4. Add to Claude Code hooks

Add to your `~/.claude/settings.json`:

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "/path/to/notify-stop.sh"
          }
        ]
      }
    ]
  }
}
```

Replace `/path/to/notify-stop.sh` with the actual path to the script.

### 5. Make executable

```bash
chmod +x notify-stop.sh
```

## Testing

1. Enable sleep prevention (start an Amphetamine session, run `caffeinate &`, etc.)
2. Run the script manually:
   ```bash
   ./notify-stop.sh
   ```
3. You should receive a notification on your phone

To verify sleep prevention is active:
```bash
pmset -g assertions | grep -E "PreventUserIdleSystemSleep|PreventUserIdleDisplaySleep"
```

## How It Works

1. Claude Code's Stop hook triggers the script when Claude finishes
2. Script checks `pmset -g assertions` for active sleep prevention
3. If sleep prevention is active, sends a POST request to ntfy.sh
4. ntfy.sh delivers the push notification to your phone

## Customization

Edit `notify-stop.sh` to customize the notification:

```bash
curl -s \
    -H "Title: Claude Stopped" \        # Notification title
    -H "Priority: high" \               # low, default, high, urgent
    -H "Tags: robot,stop_sign" \        # Emoji tags
    -d "Your message here" \            # Notification body
    "https://ntfy.sh/${NTFY_TOPIC}"
```

See [ntfy documentation](https://docs.ntfy.sh/publish/) for more options like actions, attachments, and click URLs.

## Troubleshooting

**No notification received?**
- Check sleep prevention is active: `pmset -g assertions`
- Test ntfy directly: `curl -d "test" ntfy.sh/your-topic`
- Verify topic name matches in app and script

**Notifications when you don't want them?**
- Some apps (Handoff, certain browsers) create sleep assertions
- Check what's creating assertions: `pmset -g assertions`

## License

MIT
