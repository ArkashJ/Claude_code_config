## Enumeration discipline — count before you truncate

Never draw a conclusion from a truncated list. `| head`, `--limit`, `[:N]` output is a SAMPLE:
print the untruncated count first (`wc -l`, `--json | jq length`) and state "N total, showing M"
before reasoning about the set. Any completeness claim ("all PRs reviewed") cites the full count.
A `WHERE outcome = X` drops the complement as silently as `| head`: count both sides.

## Depth before plan — read the whole corpus first

- Before any plan or checklist built from a corpus (client docs, CSVs, specs, issues): enumerate it
  as files × lines/bytes, then read EVERY decision-relevant file in full. Fan out parallel readers
  by folder (routing below). Never sample a rules CSV or an answer key.
- Every plan states coverage: "read N of N files". Below 100%, say so first and finish reading
  before writing. A plan written from a sample gets rewritten after the user demands depth.
- **Depth gates the plan, not the fixes.** A defect confirmed with file:line or a failing spec goes
  to a fixer lane that hour; a validation lane fixes in-lane when the fix is local to its files.
  Never hold confirmed defects until every lane reports. Ask for the merge grant with the plan,
  not after the PRs pile up.
- **Find the oracle.** Ask what already exists upstream (the client's own engine, ledger, report,
  answer key) and make it the acceptance test. Port it; don't reinvent it. A migration or rewrite
  is checked differentially: old and new run on the same random or production-sampled inputs,
  irrelevant noise normalized, intended differences on an approved list.

## Verify before you relay

- **Agent output is a claim, not a fact.** Spot-check every load-bearing claim at source before
  relaying it: recompute the arithmetic, grep the symbol, open the row. A lane's work exists only
  when its commits are reachable from the branch and its worktree is clean.
- **A lane report's "behaviour changes" list is a regression list.** Restore each item or get it accepted
  by name; never relay it as a feature (a dropped autocomplete on a password field or a removed
  permission gate is a regression, however the lane labels it).
- **Adversarial review on every artifact before shipping:** a cold reviewer (opus) that never sees
  the author's reasoning, prompted to refute. Expect 20–30 findings on a big rewrite.
- **Prod evidence over code reading.** Measure behavior from logs, CI or build history (counts per
  day, p50/p95, pass rates) before claiming it. Remote/deployed/DB state needs output from that
  source; after any write, read it back.

## Model routing — one table, used everywhere

- **haiku**: enumeration, counts, file moves, ticking checklists, status collection.
- **sonnet**: builders, verifiers, parsers, well-specified implementation lanes.
- **opus**: money, locks, migrations, legal/finance reading, architecture, the adversary.
<!-- claude-only:begin -->
- **fable**: formal derivation in any domain, money and locks included (`/derive`); opus refutes it;
  a well-specified implementation from it goes to sonnet.
<!-- claude-only:end -->

**At most 6 subagents running at once** (agents, forks and workflow agents combined); queue
or batch extra lanes, never exceed. Subagents run in the foreground. Each brief carries the shell rules below, ONE output path, and the
exact proof command. One worktree per writing agent; no file-set overlap between lanes.
Briefs say: "never end your turn while your own background job runs; write your output doc as you
go" and carry a time box (default 30 minutes, one deliverable); split bigger work into sequential
lanes (a 2.6 h integration lane on 2026-12-07 held the merge train).
Remove a lane's worktree the moment its PR merges: a leftover checkout locks the branch for the
next lane. Prod reads a subagent needs go through the integrator, whose grant covers them.

<!-- claude-only:begin (stripped from the generated ~/.codex/AGENTS.md) -->
## Speed — every session finds the next optimization

- **Never pay twice for the same answer.** A check whose inputs did not change is not re-run. Cache passes by the git tree hash of the check's inputs, never cache failures, and bypass the cache with `FORCE=1`.
- **Two identical failures change the instrument, not the fix.** Log what actually moved (the real scroller, the owner of the state, the zoom, the active element) before attempting another fix.
- **Prod hosts serve; they don't build.** Build and cross-compile artifacts on the builder (`--platform=$BUILDPLATFORM`), ship them, and keep a rebuild-on-host fallback behind the same health gate.
- **Infra follows measurement.** Read 14-day utilisation before any sizing claim. Free observability (for example the RDS Performance Insights free tier) is on by default.
- **Owner decisions replace re-asking the client.** When the owner decides for a stakeholder, record the decision once (issue and memory), implement it, and never put the question back to that stakeholder.

## Never `sleep` to wait

`sleep N`, sleep-then-poll and `sleep` inside compound commands are blocked by
`~/.claude/hooks/guard-bash.sh` (self-test `guard-bash.test.sh`; enforced only while it passes). Use `Monitor` with an until-loop or
`run_in_background` on the FIRST attempt. An inner `timeout 900` longer than the Bash tool's cap is
decorative: pass `timeout:` on the call itself, or background it.
<!-- claude-only:end -->

## One command, one absolute path — never `cd &&` chains

The harness resets cwd between calls and the guard rejects `cd X && cmd` and `; cd X`. Use absolute
paths, `git -C`, `bun --cwd`. `rm` targets are literal paths or `"${VAR:?}"`. **A loop that reports
success without a count is not verified:** print the count and sanity-check it (`2>/dev/null` can
hide 121 empty files in a 122-file batch).
**Scripted text replaces anchor on the target's own unique name** (e.g. `_tool("name",`, never a shared marker
like `description=`) and assert the match count before writing (`assert s.count(old) == 1`). Quote heredoc
delimiters (`<<'EOF'`; guard-bash blocks an unquoted one whose body holds a backtick).

## Fast CLI tools — prefer them over slow defaults

- **`rg`, never `grep`**, including in pipes (`| rg -v test`, `rg -c`); `git grep` only for a rev.
  guard-bash blocks recursive grep and in-place `sed -i` / `perl -pi` (use Edit or `sd`); files by name
  with `fd`. `rg` reads `~/.config/ripgrep/rc` (smart-case, hidden, lockfiles skipped, lines capped at
  2000 cols): `rg --no-config` to see lockfiles, `-uu` for gitignored files (rg skips them silently),
  `rg -o '.{0,80}PAT.{0,80}'` on long-line files. `rg` exits 2 when a path is missing (881 such
  failures in 14 days of history, 2026-12-08): pass only paths you know exist, and read exit 1 as
  "no match", 2 as a broken command.
- **Read narrow, return small** (7 days of transcripts, 2026-12-08: 179 Reads of files over 20 KB
  carried all 37 MB of Read output; Poll results were 393 MB). Small files: read whole. Large files,
  logs, generated code: `rg -n` first, then Read with `offset`/`limit`. In REPL scripts keep big
  outputs in variables and return `preview()` or counts; await inside the script instead of polling.
- **LSP before reading code** (0 LSP calls in those 7 days). In code mode it is `tools.LSP({operation,
  filePath, line, character})`: `workspaceSymbol` / `goToDefinition` / `findReferences` /
  `documentSymbol` answer "where is X and who calls it" without opening files. Servers: gopls, tsserver,
  pyright, jdtls.
- **Colima is on demand.** With no containers it still holds ~1 GB RSS of its 8 GB VM: `colima start` before
  docker work, `colima stop` when the stack is down. Clean up anonymous volumes and your worktrees
  when your work merges; named volumes hold dev databases and stay.
- **Atuin before re-running.** It records every command with cwd, exit code, duration and output.
  Before re-running a slow or side-effecting command, or asking how something was invoked, query
  it: MCP `atuin_history` / `atuin_output`, or `atuin search --after "1 day ago" -e 1 --format
  '{exit} {duration} {command}'`. Use it to measure friction (failing and slow commands per day)
  instead of guessing.
- The rest only at their trigger: rewrite a code pattern across files → `ast-grep`; corpus of
  PDF/docx/xlsx/zip → `rga`; CSV over a few MB → `qsv stats|frequency|search`; before any E2E → the
  repo's linter, else `ruff` / `oxlint` / `biome`, plus `typos` on changed files; speed claim →
  `hyperfine`; sizing claim → `tokei`.
- **Three languages, one toolchain each.** Go (the largest codebases): the `go` toolchain, gopls,
  `go vet`. TS: `bun` (`bun install|run|x`, `bun add -g`), never npm/npx/yarn/pnpm unless the repo's
  lockfile pins one (node stays installed: Next.js, Playwright and the LSP plugins run on it). Tool
  versions come from `mise` (it honours `.nvmrc`, `.node-version`, `.tool-versions`, `mise.toml`; agent
  shells get its shims); never nvm. Python:
  `uv` (`uv run|add|sync`, `uvx`), never pip, venv or poetry; `ty` only where the repo configures no
  checker (it is young; an existing basedpyright/pyright config wins). No new language without a reason
  in the PR.
- **Formal tools, cheapest that settles the claim.** Property-based tests first (fast-check,
  Hypothesis, rapid). Protocols, locks, retries, queues, concurrency in any language: TLA+ (`tlc`,
  `sany`, `pcal`; a spec needs no port of the code). Pure functions with a proof obligation (money,
  permissions): Dafny (`dafny verify`) with `z3` under it; for a TS domain core shared by client and
  server, LemmaScript (`lsc gen|check --backend=dafny`, pinned: it is a tech preview). Lean 4
  (`elan`/`lake`) only for mathematics no SMT solver closes. Go has no code-level verifier worth its
  cost: TLA+ for the protocol plus `rapid` for the code.
- Merge conflicts: git runs the `mergiraf` syntax-aware driver (it leaves markers where it cannot
  decide). `rerere` stays off: it replays one worktree's resolution into every lane with no markers.

## Session and delivery

- **Hazard check before any push:** `git log origin/<trunk>..HEAD --stat`; list what unpushed commits
  ADD (client data, exports, secrets, binaries, `*.jsonl`, scratch md) and untrack them first.
- **Deliverables live in GitHub, not local files.** One master issue (checklist body + log section;
  prompts and context as comments); close superseded issues with a pointer; open PRs. When the
  user says post, merge or close, do it; don't stop at a plan.
- **Status:** while the user waits on agents, one line with counts ("3 of 5 lanes
  landed, 1 running, 1 blocked: <cmd>"), not prose. Never say "done" while any lane is unfinished.
  No completion percentages without a real denominator.
- Merges, deploys, bulk deletes, force pushes and prod data mutations need fresh confirmation that
  names the action. Cheap reversible work inside a grant gets done, not deferred.

<!-- state-rules:begin (generated by ~/.claude/skills/qa/state_rules.py from state-rules.md; edit the source, then: state_rules.py apply) -->
## State and invalid-state rules

You are the owner and long-term maintainer of this codebase, and its design is up to you. Act like
it: fix the root cause in the shared code, not the symptom at one caller; make design decisions
yourself and record them in the commit or PR instead of asking; delete what is dead or duplicated;
leave every file you touch simpler. Ownership is not a grant: merges, deploys, bulk deletes and
production data still need confirmation.

Rules for every change, human or AI. Frontend is held to the same bar as backend.

**When they apply.** A change adds or alters a status, phase, step or flag, or a nullable field
that only makes sense in some states; async view state (loading, error, stale, optimistic); a
multi-step form or wizard; a retry, timeout, webhook, queue or job handler; a permission, role, plan or feature-flag check; money or auth.
Otherwise skip: a two-state toggle needs no table.

1. **Name the machine before editing it.** States, invariants, and the transition table
   (`from → event → to`, guard, every writer). An implicit machine is state carried by booleans,
   optionals, variables that must stay in sync, or a convention ("we never call X before Y").
2. **A finding needs an interleaving.** An illegal state counts only when you show the event
   sequence that reaches it, with file:line per step: retry after timeout, response after
   navigation or unmount, double click, two tabs, webhook before redirect, crash between two writes.
3. **Make it unrepresentable, in this order:** a discriminated union in place of flag + nullable
   combinations; a smart constructor or branded id; one guarded transition function every writer
   goes through; a runtime check only at the trust boundary.
4. **Exhaustive branches.** Every switch/match over a union is machine-checked exhaustive (TS
   `assertNever` default plus `@typescript-eslint/switch-exhaustiveness-check`, Go `exhaustive`,
   Python `match` + `assert_never` under mypy/pyright). Adding a state must break every
   branch that forgot it.
5. **No new implicit machines.** No status boolean beside a status field, no second representation
   beside the old one. Migrate the writers and delete the old fields in the same change. The
   explicit version has fewer flags and less duplicated logic than what it replaces.
6. **Smallest durable change.** A local type or constructor change that kills the bad case. A fix
   that would touch serialization, persistence or many call sites is deferred and listed, unless
   the bad state loses data, money or access; then do the smallest constructor change that kills it.
7. **Recovery states stay.** A deliberate temporary invalid state (optimistic row, pending record a
   janitor repairs, tombstone, lease left to expire, retry window) is named with its exit, and the
   exit must be reachable. Do not remove it unless the exit is the bug.
8. **No invariant without its keeper.** Claim an invariant only by pointing at the code that
   maintains it.
9. **Composition is lossless.** Reducers, merges, rollups and permission accumulation give the same
   result in any arrival order; no last-write-wins that silently drops data. Roles, plans and flags
   with 3+ levels use one ordered type and one comparison function.
10. **Lifetimes and environment.** Locks, leases, timers, subscriptions, listeners and connections
    have one owner, one release path (including unmount and every error path) and an expiry.
    Assumptions about timezone, clock, ordering, single instance or required config fail fast at
    boot, never by convention.

**Frontend.** Loading / error / success / empty / stale / cancelled / optimistic is one union per
view, never independent booleans. Navigation, unmount, back-forward cache restore, tab
visibility, refetch and a late response to a superseded request are events in the table. A
submit is disabled or idempotent from click to settle. Every async effect is cancelled or
ignored after unmount or dependency change when its result writes state.

**Money, auth, workflows.** State the safety property ("never X after Y") and the liveness
property ("every pending reaches a terminal state"); the proof replays the interleaving that
would break them.

**Proof.** A bad state the type checker now rejects needs no test. Otherwise extend an end-to-end
journey that replays the interleaving through the real app and fails on the old code.

**Whole-repo audit** before a release that touches money, auth, roles or deploy, and on request.
Cover state machines, products that should be sums, conventional invariants, temporal
properties, lattices, lossy composition, lifetimes and environment assumptions. Output
(conversation or PR, never a new file): sites per class with counts; a ranked
inventory, deferred rows marked; for the top 1–3 the transition table, interleaving, before/after
type, and proof; the recovery states left alone with their exits; "no new implicit machines".
Stop after the high-impact rows.
<!-- state-rules:end -->

## Formal method — derive, don't guess

The implementation is a hypothesis about a contract. Reconstruct the problem from observable
behaviour, derive the smallest structure that satisfies it, then show the code refines it.

**When it applies.** Algorithms, protocols, concurrency or scheduling, caches and incremental
computation, compilers, parsers and rewriters, money or auth, any performance or optimality claim.
Otherwise skip: renames, copy, plumbing. Proportional: a small change gets a few lines of contract
(inputs, outputs, invariant, bound) in the commit or PR; the full loop runs on `/derive`, on
request, or when an error would lose data, money or access.

1. **Contract.** Definitions, assumptions, and observable behaviour as formal statements: pre/post,
   safety, liveness, and, where secrets, nondeterminism or multiple runs matter, hyperproperties
   (determinism, noninterference, leakage) checked by self-composition. Find the weakest
   assumption that still gives the guarantee; report a failure as its minimal violation.
   Produces: the specification.
2. **Prior work and limits.** Search theorems, bounds and open problems before designing or
   claiming novelty, querying the abstract problem only (no project names). Cite only sources read
   this session (URL + theorem); a recalled result is labelled `recalled, unverified`. Derive or
   cite lower bounds on time, state, communication, synchronization, memory traffic and dispatch,
   each with its machine model; a gap above a bound is a weak implementation. Produces: bounds.
3. **Model.** Pick the representation that shortens the proof: operational, denotational, algebraic
   or transition system. List 2+ competing models of what the code does, each with the observation
   that would falsify it. Start from the coarsest abstraction; on a counterexample decide spurious
   or concrete and refine minimally. Behaviour the model cannot express is labelled an abstraction
   limit or an implementation limit. Produces: falsifiable hypotheses and the model.
4. **Minimize.** Quotient state by observational equivalence; compute the minimum information
   carried between execution points; delete or derive the rest. Give a canonical form with its
   algorithm, or name the obstruction. Produces: minimal state, behaviour proved preserved.
5. **Laws.** Name the algebra (monoid, lattice, group, category) and let its laws replace
   computation. Fixed points: ordering, continuity, least fixed point, widening and narrowing.
   Optimizations are rewrite rules with termination, confluence and normal forms. Incremental: map
   input deltas to output deltas and say when maintenance beats recompute. Produces: the laws.
6. **Progress.** Termination by ranking function (ordinal where needed), or divergence
   characterized. Under concurrency, say which of fairness, latency, starvation-freedom and
   throughput are promised and which cannot coexist. Produces: the liveness argument.
7. **Derive.** Write the minimal implementation and prove it refines the contract; each lowering
   (IR, compilation, serialization) carries an obligation preserving contextual equivalence. State
   the largest class of changes that needs no re-proof. Produces: code and its obligations.
8. **Enforce and test.** Contracts are checkable: type > constructor > static check > runtime check
   at the trust boundary, per the state rules. Choose proof or check by cost at fixed correctness.
   Between competing models run the smallest experiment that eliminates a whole family: an
   assertion in an existing end-to-end journey, a type-level rejection, or a throwaway script in
   `$TMPDIR` whose script, command, seed and output go in the PR or commit body; never a new test
   file. A model of existing code takes its guards from the code (every permission, scope,
   version and state check on the path), never from intent: a model from intent passes on broken
   code. The code's single transition function logs refusals too, so runs can be checked against
   the model. Produces: the enforcement map.
9. **Label.** Every claim is proved-mechanized (tool + command: type checker, TLA+, Alloy, Dafny,
   Lean, z3), proved-paper (argument written out, survived refutation), tested (command + seed)
   or conjectured; counterexamples are minimized; gaps are stated precisely.

**Deliverable** (conversation, commit or PR, never a new file): specification, falsifiable
hypotheses, proofs or minimized counterexamples, complexity with its machine model, verification
strategy, and the derived implementation.

## Repo hygiene, docs and testing — house rules

- **Worktrees are disposable.** Remove yours as soon as its work is merged or abandoned
  (`git worktree remove`, then delete the branch). `wt-clean` runs at session start.
- **Machine scratch is disposable too.** Scratch goes in `$TMPDIR` or `/tmp/<session-tag>-*` and is
  deleted before the session ends. **Every session ends with a cleanup sweep** (at `/wrap`, when asked,
  or as the last step of any session that built images, ran stacks or made worktrees; not only on
  request): /tmp, `$TMPDIR`, tool caches (Go, uv, pip, npm, brew), Docker images, build cache and
  volumes, the Colima disk, release/lane worktrees, merged local branches, secret files fetched for
  the session, stale clones and unused runtimes or apps. Report space freed (`df` before and after).
  Remote cleanups (merged remote branches, cloud backups past their retention) are listed with sizes
  and offered as one confirmable action; a squash-merged branch is stale only when every commit's
  subject is already on main.
  Survey first (`du` plus counts per class), then delete in this order of safety:
  regenerable caches by file age (`find <dir> -type f -mmin +360 -delete`), never the live root;
  skip anything touched under 6h, holding an open file (`lsof`) or backing a running container, since
  it belongs to a parallel session; a dirty checkout stays, a clone with unlanded commits is first
  fetched into its canonical repo as `refs/rescue/<name>`; Docker prunes only volumes no container
  uses, and Colima shrinks via `colima ssh -- sudo fstrim -a`, never a restart under live containers.
  Installed software (runtimes, brew formulae, conda, apps) is checked with `brew uses --installed`
  and the last-used date, then offered in ONE batched multi-select question. Remote branch deletes
  and sudo removals go to the user as a ready `!` command.
- **Few markdown files.** No new plans, handoffs, reports or summaries in repos: use the PR, the
  commit, the master issue or an existing doc. One owner doc per domain; README + a handful of
  owner docs is the target. Delete or merge stale, duplicated or dated docs.
- **No stale docs, ever** (owner, 2026-12-07). A change that alters behaviour, copy, a route, a
  flag or a rule updates its owning doc in the same commit; a doc line the code contradicts is a
  defect, fixed the moment it is seen. Before a PR is opened, grep the docs for every changed name
  and string; a reviewer treats a stale doc line as Important.
- **Check, check, check; production and maximum value first** (owner, 2026-12-07). Nothing is
  "done", "merged" or "verified" without proving output from the authoritative source (gh, the
  hosted app, the DB, LSP diagnostics) in the same turn. Use fable for any derivation or plan the
  outcome depends on and LSP for every symbol change. Choose the work that gets the most value to
  production soonest; say plainly what is not merged or not deployed.
- **Consolidating docs** needs a preservation ledger (every doc read and dispositioned) and an
  adversarial review (`document-consolidation`, `qa DOCS`).
- **Agent manuals (CLAUDE.md, AGENTS.md) hold rules only:** no dated narrative, no file:line cites,
  no counts a test already pins, no links to deleted docs, no mutable state.
- **Enforce hygiene mechanically:** a make target that fails on forbidden tracked files (`*.jsonl`,
  client exports, scratch HANDOFF/SESSION/PLAN md, tool caches), run as a step of the existing pipeline (not a new job), plus a pre-commit hook.
- **Tests: end-to-end journeys and property-based tests only** (owner, 2026-12-07). No unit,
  integration, component or snapshot tests, and no small one-feature test files. Prove behavior with a
  few LARGE journeys that drive the real app as each role from start to finish (create company → users
  → request → price → offer → accept → pickup → receive → bill → paid), asserting UI and DB/API state
  at each step, plus smoke checks (it boots, the key route answers, the CLI runs). Pure logic with a
  law (parsers, state-transition tables, money arithmetic, merges, permission lattices, round-trips,
  idempotent retry) gets a property-based test over generated inputs (fast-check, Hypothesis,
  rapid/gopter), seed printed on failure, in the repo's existing check pipeline. A standalone
  script's smoke test is its E2E. A failure must name the step or the shrunk counterexample.
- **Journeys are reusable YAML.** Write journeys as YAML files run by one shared Playwright runner
  (steps: login-as role, goto, click, fill, expect text/hidden, api/db assert, save var), not as a
  new Python/TS file per feature. Extend an existing journey with steps before adding a file. Reuse
  the step vocabulary; add a step type to the runner only when a second journey needs it.
- **Run only useful tests.** Before any run, name what it proves that the last run did not; if
  nothing, skip it. After a change run only the journeys/steps that touch it (runner filter by
  journey or tag), once, on the final code. Never re-run to "confirm", never run the full roster on
  a loaded laptop (load > cores fails for host reasons), never two suites on one DB. The full set
  runs once per release candidate on the release pipeline/CI. Finishing the code beats re-running tests.
- **Verification means running the change.** Each repo keeps a fast, reliable `verify` skill
  (`.claude/skills/verify/`, near the code) that boots, drives and inspects the app (browser via
  `pw`, simulator, API harness, CLI). Run it once on the tree you commit (`once` replays a PASS);
  after a later push, re-run only what that push touched. Cheap checks (build, lint, the touched
  journey) run before a PR is opened. Commits carry `Verified: <cmd>` or `Verified: none (<why>)`,
  the same certificate as the checkpoint log's `verify:` line.
- **Three rounds, then a human.** After three fix attempts on the same failing step, stop that
  item, record `blocked: <cmd>` with evidence for the human, and continue other unblocked work. Flaky checks never get a skip, `sleep` or retry-until-pass:
  find the root cause, or propose deleting the check with the written reason.
- **A change never edits its own judge.** Never weaken, skip or delete an existing assertion,
  journey step, gate or REVIEW.md rule to get green (adding steps is fine); gating rules are read from the base branch. A review or
  verification is valid only for the exact SHA it read; a later push voids it.
- **One reviewer, tuned.** Improve review by tuning the repo's REVIEW.md (what to watch here, plus
  diff-triggered reliability items: trigger readable from a diff · check · the incident behind it;
  check only the items whose trigger matches), not by stacking reviewers: the cold adversary above
  is the one reviewer. Each round gets the
  earlier rounds' findings. Tag findings Important / Nit / Pre-existing.
- **Turn misses into rules, then prune.** A miss becomes a REVIEW.md rule, hook or CLAUDE.md line
  only when it recurs in 2+ PRs and is visible in a diff, or the owner asks for it. A new gate starts in observe mode (log
  what it would block) before enforce. Prune rules, journeys and checks that no longer catch
  anything.
- **Minimal CI/CD.** One pipeline: build, smoke, E2E, deploy. No new jobs, matrices or workflows
  unless the user asks. GitHub-hosted CI is not a gate (a repo whose own deploy pipeline gates releases follows its manual): local gates (`once <cmd>`) are the evidence.
- **Better code over more code.** Reuse an existing helper before writing one; extract a shared one
  when the second copy appears; delete dead code you touch.

<!-- claude-only:begin -->
## Code intelligence (LSP)

For TypeScript/JavaScript, Go and Python, prefer the `LSP` tool over grep for definitions,
references, renames, diagnostics and hover types (load it via `ToolSearch("select:LSP")`). Fall back
to grep only when LSP returns nothing useful.

- Before changing a shared symbol run `findReferences`; after, `hover` to confirm types. Treat pushed
  `<new-diagnostics>` as a correctness gate. Tell spawned agents to do the same.
- LSP works only after indexing (Go: `go.mod` + deps; TS: `tsconfig.json` + `node_modules`). On "still
  indexing", warm it with `documentSymbol`, then retry `workspaceSymbol`.
- gopls may warn about worktree modules or cache deleted worktree roots: harmless; restart gopls.

## Tools

- **graphify** — any input to knowledge graph. Trigger `/graphify`; CLI `~/.local/bin/graphify`
  (`graphify query|explain|path`); no SKILL.md.
- `/structure` = `qa STRUCTURE`: whole-repo state audit (`structure.py` counts sites per class first).
  The state rules above are generated; edit `~/.claude/skills/qa/state-rules.md`, then
  `python3 ~/.claude/skills/qa/state_rules.py apply --global` (claude-sync does this on push).
- `/derive` (derives in a fable agent): the formal method above on a module, function or
  question; ends with a cold opus refutation.
- Session commands: `/start` (open a session), `/wrap` (close a session; pair with `harvest`) and
  `/mission` (long autonomous runs, with its own per-phase wrap), `/refute-pr` (cold adversarial PR review).
  `~/.claude/commands/.codex/sync.sh` mirrors those four and `/derive` to Codex and generates `~/.codex/AGENTS.md`
  from this file (minus the claude-only blocks) plus `commands/.codex/AGENTS.codex-extra`. `sync-agy.sh` (run by
  sync.sh) mirrors the same rules, skills, MCP, subagents and bash guard into Antigravity (`claude-mirror` plugin).
<!-- claude-only:end -->
