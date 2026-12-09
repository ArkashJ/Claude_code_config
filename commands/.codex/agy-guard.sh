#!/usr/bin/env bash
# Antigravity run_command hook adapter (PreToolUse + PostToolUse). Single sources of truth:
#  - ~/.claude/hooks/guard-bash.sh decides blocks (it reads Claude's {"tool_input":{"command":...}},
#    exits 2 with the reason on stderr);
#  - atuin records the command, through its claude-code hook format, so agy runs show in history.
# agy reads {} as a deny, so a pass must say "ask" (defer to the user's permission policy).
set -u
in=$(cat)
ev=$(jq -r '.hookEventName // ""' <<<"$in" 2>/dev/null)
claude=$(jq -c '{session_id: .conversationId, cwd: .cwd, hook_event_name: .hookEventName,
  tool_name: "Bash", tool_use_id: .toolCall.id, tool_input: {command: (.toolCall.args.CommandLine // "")},
  tool_response: {stdout: "", stderr: (.error // ""), interrupted: false}}' <<<"$in" 2>/dev/null) || { echo '{"decision":"ask"}'; exit 0; }
cmd=$(jq -r '.tool_input.command' <<<"$claude")
atuin_log() { [ -x ~/.atuin/bin/atuin ] && ~/.atuin/bin/atuin hook claude-code <<<"$claude" >/dev/null 2>&1; true; }
if [ "$ev" = PostToolUse ]; then atuin_log; echo '{}'; exit 0; fi
[ -n "$cmd" ] || { echo '{"decision":"ask"}'; exit 0; }
reason=$(bash ~/.claude/hooks/guard-bash.sh <<<"$claude" 2>&1 >/dev/null)
if [ $? -eq 2 ]; then jq -n --arg r "$reason" '{decision:"deny", reason:$r}'; exit 0; fi
atuin_log
echo '{"decision":"ask"}'
