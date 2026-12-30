#!/usr/bin/env bash
#
# configure-spotlight.sh — Idempotently exclude noisy directories from Spotlight
# on macOS (/System/Volumes/Data/.Spotlight-V100/VolumeConfiguration.plist).
#

set -euo pipefail

if [[ "$(uname)" != "Darwin" ]]; then
  echo "Spotlight exclusions: macOS only, skipping."
  exit 0
fi

# Skip gracefully in non-interactive environments where sudo requires a password.
if ! sudo -n true 2>/dev/null && [ ! -t 0 ]; then
  echo "⚠ Spotlight exclusions: sudo requires a password in non-interactive mode, skipping."
  exit 0
fi

PLIST="/System/Volumes/Data/.Spotlight-V100/VolumeConfiguration.plist"
if ! sudo test -f "$PLIST"; then
  echo "⚠ Spotlight VolumeConfiguration.plist not found at $PLIST" >&2
  exit 1
fi

EXCLUSIONS=(
  "$HOME/.agent"
  "$HOME/.agents"
  "$HOME/.claude"
  "$HOME/.cline"
  "$HOME/.codex"
  "$HOME/.cursor"
  "$HOME/.gemini"
  "$HOME/.gradle"
  "$HOME/.junie"
  "$HOME/.m2"
  "$HOME/.orca"
  "$HOME/.paseo"
  "$HOME/Library/Android/sdk"
  "$HOME/Library/Application Support/Antigravity"
  "$HOME/Library/Application Support/Claude"
  "$HOME/Library/Application Support/Codex"
  "$HOME/Library/Caches"
  "$HOME/work/git"
)

existing="$(sudo /usr/libexec/PlistBuddy -c "Print :Exclusions" "$PLIST" 2>/dev/null || true)"
changed=0

if [ -z "$existing" ]; then
  sudo /usr/libexec/PlistBuddy -c "Add :Exclusions array" "$PLIST"
fi

for path in "${EXCLUSIONS[@]}"; do
  if grep -Fxq "    $path" <<< "$existing"; then
    continue
  fi
  sudo /usr/libexec/PlistBuddy -c "Add :Exclusions: string $path" "$PLIST"
  echo "✓ Excluded from Spotlight: $path"
  changed=1
done

if [ "$changed" -eq 1 ]; then
  mdutil_status="$(mdutil -s / 2>/dev/null || true)"
  if [[ "$mdutil_status" == *"Indexing enabled"* ]]; then
    sudo mdutil -i off / >/dev/null
    sudo mdutil -i on / >/dev/null
    echo "✓ Spotlight indexing reloaded"
  else
    echo "✓ Spotlight exclusions updated (indexing is currently disabled)"
  fi
else
  echo "✓ Spotlight exclusions already up to date"
fi
