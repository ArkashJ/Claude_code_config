#!/usr/bin/env bash
# Weekly read-only Mac security check (launchd com.arkash.security-weekly).
# Notifies only when a WARN appears that the previous run did not have.
set -u
LAST=/Users/arkashjain/Library/Logs/security-weekly.last
out=$(bash /Users/arkashjain/Developer/personal/Personal-Website/private/security/mac-audit.sh 2>&1)
echo "== $(date)"; echo "$out"
# Port numbers change between boots, so compare warnings with digits removed.
now=$(grep ' WARN ' <<<"$out" | sed -E 's/[0-9]+//g' | sort -u)
new=$(comm -13 <(sort -u "$LAST" 2>/dev/null) <(echo "$now") | grep -c . || true)
echo "$now" > "$LAST"
if [ "$new" -gt 0 ]; then
  osascript -e "display notification \"$new new warning(s). See ~/Library/Logs/security-weekly.log\" with title \"Security check\""
fi
