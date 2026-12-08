#!/usr/bin/env bash
# PreToolUse guard for the Bash tool (global). Runs on every Bash call, so it
# forks nothing on the common path: one jq to read the input, then bash [[ =~ ]]. Exit 2 blocks the call and the
# stderr text is shown to the model. Documented in ~/.claude/CLAUDE.md; the
# self-test is guard-bash.test.sh — this guard is only trusted while it passes.
#
# Blocks:
#   1. `sleep <number>` anywhere in the command (compound, nohup, loops): use
#      Monitor / run_in_background instead of sleep-then-poll.
#   2. `cd <path> &&` at command start, or `; cd <path>` / `&& cd <path>` later:
#      cwd leaks into the next call; use absolute paths, `git -C`, `uv --directory`.
#   4. pkill / killall / kill $(pgrep …): name-matched kills hit other sessions.
#   3. `git commit` while CHERRY_PICK_HEAD exists in the target repo. On
#      2026-09-21 a fixer agent cherry-picked another session's commit
#      (267da99e, deriq page-context) into the shared jev/fix-all worktree; it
#      conflicted and CHERRY_PICK_HEAD plus an unmerged test file sat there
#      until the orchestrator noticed at 05:32Z. A plain `git commit` in that
#      state folds the foreign diff AND its message into whatever is committed
#      next. REBASE_HEAD is deliberately not checked: git leaves it behind after
#      a finished rebase (the main worktree had one with no rebase in progress).
#   5. Recursive grep (any flag position, env/xargs/-exec prefixes): use rg.
#   6. In-place edits: sed/gsed -i / --in-place, perl -pi: use Edit or sd.
set -u
input=$(cat)
if command -v jq >/dev/null 2>&1; then
    cmd=$(jq -r '.tool_input.command // ""' <<<"$input" 2>/dev/null || true)
else
    cmd=$(python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' <<<"$input" 2>/dev/null || true)
fi
[ -n "$cmd" ] || exit 0

# Line-wise like grep -E: ^ anchors at each line start. No subprocess.
matches() {
    local re=$1 line
    while IFS= read -r line || [ -n "$line" ]; do
        [[ $line =~ $re ]] && return 0
    done <<<"$cmd"
    return 1
}
# Every refusal is also appended to ~/.claude/logs/guard-bash.tsv (epoch, cwd, first 60 chars of the
# reason) so rules that never fire can be pruned and dodged rules show up; mac-sweep --weekly counts them.
block() {
    printf '%s\t%s\t%.60s\n' "$(date +%s)" "$PWD" "$1" >> "${GUARD_LOG:-$HOME/.claude/logs/guard-bash.tsv}" 2>/dev/null
    echo "BLOCKED by ~/.claude/hooks/guard-bash.sh: $1" >&2; exit 2
}

re_sleep='(^|[^[:alnum:]_./-])sleep[[:space:]]+[0-9]'
matches "$re_sleep" && block "'sleep N' found. Do not sleep-then-poll; use the Monitor tool with an until-loop, or run_in_background and wait for the notification."

# Same wait, renamed to dodge the rule above. 2026-10-23 harvest of 14 days of Claude transcripts:
# `perl -e 'select(undef,undef,undef,N)'` 540x and `read -t N` 145x, versus 111 blocked `sleep N`.
re_dsleep='select\(undef|(^|[;&|[:space:]])read[[:space:]]+(-[a-zA-Z]+[[:space:]]+)*-t[[:space:]]*[0-9]'
matches "$re_dsleep" && block "a disguised sleep (perl select / read -t). Same rule as 'sleep N': use the Monitor tool with an until-loop, or run_in_background."

# Empty-body wait loop, the inverse dodge: `until grep -q X log; do :; done` spins a CPU and forks grep
# thousands of times a second. 2026-10-24: 11 of them in one session plus a helper's took load to 105 on 8 CPUs.
re_spin='(^|[;&|[:space:]])do[[:space:]]+(:|true)?[[:space:]]*;?[[:space:]]*done([;&|[:space:]]|$)'
matches "$re_spin" && block "empty-body busy-wait loop ('do :; done'). It spins a CPU forever; use run_in_background and wait for its notification, or a Monitor until-loop with 'timeout 15 tail -f /dev/null' as the pause."

re_cd='(^[[:space:]]*cd[[:space:]]+[^;&|]+&&)|((;|&&)[[:space:]]*cd[[:space:]]+[^;&|]+(;|&&|$))'
matches "$re_cd" && block "'cd X &&' / '; cd X' chain found. The harness resets cwd between calls and the chain leaks it into the next command; use an absolute path, 'git -C <path>', or 'uv --directory <path>'."

# 2026-10-17 (Spot missions #821/#823 running side by side): two lanes ran
# `pkill -f "bun test --isolate"` and `pkill -f next-server`, which can kill the OTHER
# session's web gate and dev server and make its run report a false red. Kill only a PID
# you recorded at launch (`echo $! > /tmp/<lane>.pid`; `kill "$(cat /tmp/<lane>.pid)"`).
re_pkill='(^|[;&|(`][[:space:]]*|sudo[[:space:]]+)(pkill|killall)([[:space:]]|$)'
re_killsub='kill[^;&|]*(\$\(|`)[[:space:]]*(pgrep|pidof)'
re_killx='(pgrep|pidof)[^;&]*\|[[:space:]]*xargs([[:space:]]+-[^[:space:]]+)*[[:space:]]+kill'
if matches "$re_pkill" || matches "$re_killsub" || matches "$re_killx"; then
    block "pkill/killall (or kill via pgrep/pidof) matches processes by name and can kill OTHER sessions' dev servers and test runs (2026-10-17). Record your own PID at launch and use 'kill <pid>'."
fi

# Incident 2026-10-02: a backgrounded compound command named a worktree for every step but two
# relative ./scripts/ steps, which ran from the harness cwd and exited 127 next to green steps.
re_wt='/\.claude/worktrees/'
re_rel='(^|[;&|(][[:space:]]*)\./scripts/'
if matches "$re_wt" && matches "$re_rel"; then
    block "relative './scripts/...' in a command that names a .claude/worktrees/ path. The harness cwd is not that worktree (2026-10-02: exit 127 next to green steps). Use 'env -C <worktree> ./scripts/x.sh' or the absolute path."
fi

# Session afac82d1 (2026-09-27): a sub-agent ran `playwright-cli close-all`, which closes EVERY
# playwright-cli session on the machine, including other lanes' logged-in browsers.
re_pw='playwright-cli[^;&|]*[[:space:]](close-all|kill-all)([[:space:]]|$)'
matches "$re_pw" && block "'playwright-cli close-all/kill-all' closes every browser session on this machine, including other lanes'. Close only your own: 'playwright-cli -s=<name> close' (see 'playwright-cli list')."

# 2026-10-24 (lane-1 session c569eb61): `gh pr merge 1931 --squash --delete-branch` deleted the
# branch another lane's open #1936 was stacked on; GitHub auto-CLOSED #1936. Retarget children first.
re_merge='gh[[:space:]]+pr[[:space:]]+merge[[:space:]]'
if matches "$re_merge" && [[ $cmd == *--delete-branch* ]]; then
    gh_bin=${GUARD_GH:-gh}
    pr=$(printf '%s' "$cmd" | sed -nE 's/.*gh[[:space:]]+pr[[:space:]]+merge[[:space:]]+([0-9]+).*/\1/p' | head -1)
    repo=$(printf '%s' "$cmd" | sed -nE 's/.*gh[[:space:]]+pr[[:space:]]+merge[[:space:]].*(-R|--repo)[[:space:]]+([^[:space:]]+).*/\2/p' | head -1)
    if [ -n "$pr" ]; then
        rflag=(); [ -n "$repo" ] && rflag=(-R "$repo")
        head=$("$gh_bin" pr view "$pr" "${rflag[@]}" --json headRefName -q .headRefName 2>/dev/null || true)
        if [ -n "$head" ]; then
            kids=$("$gh_bin" pr list "${rflag[@]}" --base "$head" --state open --json number -q '[.[].number]|join(" ")' 2>/dev/null || true)
            [ -n "$kids" ] && block "open PR(s) $kids are based on '$head'; --delete-branch would make GitHub CLOSE them (2026-10-24: #1936 closed this way). Retarget first: 'gh pr edit <child> --base <new-base>', or merge without --delete-branch."
        fi
    fi
fi

re_commit='(^|[;&|][[:space:]]*)git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+commit([[:space:]]|$)'
if matches "$re_commit"; then
    dir=$(printf '%s' "$cmd" | sed -nE 's/.*git[[:space:]]+-C[[:space:]]+([^[:space:]]+)[[:space:]]+commit.*/\1/p' | head -1 | tr -d "\"'")
    dir=${dir:-$PWD}
    cp_head=$(git -C "$dir" rev-parse --git-path CHERRY_PICK_HEAD 2>/dev/null || true)
    # --git-path answers relative to the worktree for the main checkout and absolute for linked worktrees.
    case "$cp_head" in ""|/*) ;; *) cp_head="$dir/$cp_head" ;; esac
    if [ -n "$cp_head" ] && [ -f "$cp_head" ]; then
        what=$(git -C "$dir" log -1 --format='%h %s' CHERRY_PICK_HEAD 2>/dev/null || echo "unknown commit")
        block "a cherry-pick is in progress in $dir ($what). A plain 'git commit' would fold that foreign diff and its message into your commit. Run 'git cherry-pick --continue' if it is yours, or 'git cherry-pick --abort' if it is not, then commit."
    fi
fi

# 2026-12-08 harvest of 30 days of transcripts (166k Bash calls): 2278 recursive `grep -r` (walks
# node_modules/.git, floods context) and 380 `sed -i` (BSD vs GNU flags differ) despite rg/sd installed.
# guard-bash-tools.py tokenizes, so quoted text and heredoc bodies that only mention these pass. The
# bash pre-check is a superset of what it detects, so python forks only on candidate commands.
re_rflag='-[[:alnum:]]*[rR]'
re_iflag='-[[:alnum:]]*i'
if [[ $cmd == *grep* && ( $cmd == *rec* || $cmd =~ $re_rflag ) ]] \
   || [[ ( $cmd == *sed* || $cmd == *perl* ) && $cmd =~ $re_iflag ]]; then
    case "$(printf '%s' "$cmd" | python3 "$(dirname "$0")/guard-bash-tools.py" 2>/dev/null)" in
        grep) block "recursive grep. Use 'rg <pattern> <path>' (respects .gitignore, skips node_modules/.git); 'rg --no-config' to include lockfiles, '-uu' for ignored files." ;;
        sed) block "in-place sed/perl edit (flags differ on macOS vs GNU). Use the Edit tool, or 'sd <find> <replace> <file>' for a mechanical replace." ;;
    esac
fi

# 2026-11-02 (S1 war room): an unquoted `<<EOF` heredoc carrying markdown ran its backticks as
# commands and posted mangled text. Python only runs when the command has both << and a backtick.
if [[ $cmd == *'<<'* && $cmd == *'`'* ]]; then
    if ! printf '%s' "$cmd" | python3 -c '
import re, sys
s = sys.stdin.read()
for m in re.finditer(r"<<-?[ \t]*([A-Za-z_][A-Za-z0-9_]*)[^\n]*\n", s):
    end = re.search(r"(?m)^[ \t]*" + m.group(1) + r"[ \t]*$", s[m.end():])
    if "`" in s[m.end(): m.end() + end.start() if end else len(s)]:
        sys.exit(1)
'; then
        block "an unquoted heredoc (<<EOF) whose body contains a backtick; the shell runs it as a command. Quote the delimiter (<<'EOF') and pass variables another way (argv, env, --body-file)."
    fi
fi
exit 0
