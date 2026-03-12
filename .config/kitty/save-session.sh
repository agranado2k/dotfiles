#!/usr/bin/env bash
# Save the current Kitty session layout to a session file.
# Usage: save-session.sh [output_file]

set -euo pipefail

OUTPUT="${1:-$HOME/.config/kitty/sessions/saved.conf}"
SOCKET=$(ls /tmp/kitty-* 2>/dev/null | head -1)

if [ -z "$SOCKET" ]; then
    echo "Error: No kitty socket found. Is kitty running with allow_remote_control?" >&2
    exit 1
fi

# Get session state as JSON
SESSION_JSON=$(kitty @ --to "unix:$SOCKET" ls 2>/dev/null)

if [ -z "$SESSION_JSON" ]; then
    echo "Error: Could not query kitty session." >&2
    exit 1
fi

# Generate session file from JSON
python3 -c "
import json, sys

data = json.loads(sys.stdin.read())
lines = ['# Auto-saved Kitty session']

for os_window in data:
    for i, tab in enumerate(os_window.get('tabs', [])):
        title = tab.get('title', 'tab')
        lines.append('')
        lines.append(f'new_tab {title}')

        for window in tab.get('windows', []):
            cwd = window.get('cwd', '~')
            lines.append(f'cd {cwd}')
            lines.append('launch --type=window zsh')

print('\n'.join(lines))
" <<< "$SESSION_JSON" > "$OUTPUT"

echo "Session saved to: $OUTPUT"
