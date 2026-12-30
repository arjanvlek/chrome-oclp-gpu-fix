#!/bin/bash
# Remove the LaunchAgent, restore the browsers' original helpers, delete installed files.
# If other apps are still patched, the installed files stay, because they include the
# backups needed to restore those apps.
#
# Usage: uninstall.sh [path/to/Browser.app ...]   (default: all supported browsers in /Applications)
set -euo pipefail

SUPPORT="$HOME/Library/Application Support/LegacyMetalShim"
AGENT_LABEL="local.legacymetalshim"
AGENT="$HOME/Library/LaunchAgents/$AGENT_LABEL.plist"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

launchctl bootout "gui/$(id -u)/$AGENT_LABEL" 2>/dev/null || true
rm -f "$AGENT"

# Use the repo's script: it knows every backup layout, including older ones.
"$ROOT/scripts/patch.sh" --uninstall "$@"

# patch.sh drops each backup it no longer needs, so what is left belongs to apps
# that were not restored in this run.
REMAINING=""
if [[ -d "$SUPPORT/backup" ]]; then
  REMAINING="$(cd "$SUPPORT/backup" && find . -mindepth 3 -maxdepth 3 -type d -name '*.app' | cut -d/ -f2 | sort -u)"
fi

if [[ -n "$REMAINING" ]]; then
  echo "Automatic re-patching is off. Quit and reopen any browser listed as restored above."
  echo
  echo "Backups were kept for these apps, which were not restored:"
  echo "$REMAINING" | sed 's/^/  /'
  echo "To restore one, run:"
  echo "  $0 \"/path/to/App.app\""
  echo "To turn automatic re-patching back on, run install.sh with the apps to keep patched."
  echo "If an app is no longer installed, delete its folder in:"
  echo "  $SUPPORT/backup"
  exit 0
fi

rm -rf "$SUPPORT"
echo "Uninstalled. Quit and reopen the browser."
