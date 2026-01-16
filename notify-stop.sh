#!/bin/bash

# Claude Stop Notification Script
# Sends push notification via ntfy.sh when sleep prevention is active

NTFY_TOPIC="claude-stop-henghonglee"

# Check if sleep prevention is active
is_sleep_prevented() {
    pmset -g assertions 2>/dev/null | grep -qE "PreventUserIdleSystemSleep.*1|PreventUserIdleDisplaySleep.*1"
}

if is_sleep_prevented; then
    curl -s \
        -H "Title: Claude Stopped" \
        -H "Priority: high" \
        -H "Tags: robot,stop_sign" \
        -d "Claude Code has finished and is waiting for input" \
        "https://ntfy.sh/${NTFY_TOPIC}" > /dev/null 2>&1
fi
