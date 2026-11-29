---
description: Formal derivation - reconstruct the contract from observable behaviour, derive the minimal structure, prove the code refines it (CLAUDE.md "Formal method"), then a cold opus refutation
argument-hint: <module | function | question> [--fix]
---
Run the **Formal method** section of `~/.claude/CLAUDE.md` on `$ARGUMENTS` (else ask for the target).
The existing code is a hypothesis, not the spec.

1. **Read first, count first.** List the files the target spans and its callers (LSP
   `findReferences`, else `rg`) with counts; read every decision-relevant one in full ("read N of N").
2. **Derive on fable.** Spawn one foreground `Agent` (`model: "fable"`) with the target paths, the
   file list from step 1, the Formal method section, the shell rules, one output path
   `$TMPDIR/derive-<target>.md` (scratch, never committed) and the proof command; "write your output
   as you go; never end your turn while your own background job runs". It runs each step in order,
   skipping one only with a line saying why; claims carry the method's labels, bounds a machine model.
3. **Experiments** are journey assertions, type-level rejections, or throwaway scripts in `$TMPDIR`
   (command + seed printed). Never a new test file.
4. **Refute.** Spawn one foreground `Agent` (`model: opus`) that sees only the target paths and the
   deliverable's formal statements, never your reasoning, prompted to break each statement with a
   concrete input, interleaving or counterexample. Verify each of its findings at source; mark
   CONFIRMED / REFUTED / UNVERIFIED and fix the deliverable for every CONFIRMED one. Send only the
   changed statements, with the earlier findings, to one more cold round; still disputed = conjectured.
5. **Stop at the deliverable** unless `--fix` or the user says go. With `--fix`: the derived
   implementation goes to a sonnet lane in its own worktree and branch, the state rules' order
   applies, and the commit carries the contract plus `Verified: <cmd>`.

Report: specification, falsifiable hypotheses, proofs or minimized counterexamples, complexity with
machine model, verification strategy, derived implementation (or a diff sketch), refutation results,
and precise gaps.
