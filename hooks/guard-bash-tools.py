#!/usr/bin/env python3
"""Called by guard-bash.sh with the Bash command on stdin. Prints 'grep' for a recursive grep,
'sed' for an in-place sed/perl edit, nothing otherwise. Looks only at command words (shlex tokens
in command position), so quoted text, commit messages and heredoc bodies never match."""
import os, re, shlex, sys

s = sys.stdin.read().replace("\\\n", " ")
# Heredoc bodies are data, not commands: drop them before tokenizing.
out, pos = [], 0
for m in re.finditer(r"<<-?[ \t]*['\"]?([A-Za-z_][A-Za-z0-9_]*)['\"]?[^\n]*\n", s):
    if m.start() < pos:
        continue
    out.append(s[pos:m.end()])
    end = re.search(r"(?m)^[ \t]*" + m.group(1) + r"[ \t]*$", s[m.end():])
    pos = m.end() + (end.end() if end else len(s) - m.end())
s = "".join(out) + s[pos:]

lex = shlex.shlex(s.replace("\n", " ; "), posix=True, punctuation_chars=True)
lex.whitespace_split = True
try:
    toks = list(lex)
except ValueError:  # unbalanced quotes: let bash report it
    sys.exit(0)

OPS = set(";|&()") | {"&&", "||", "|&", ";;", "!", "{", "}", "if", "then", "elif", "else", "while", "until", "do"}
PREFIX = {"sudo", "env", "command", "time", "nice", "nohup", "exec", "xargs", "-exec", "-execdir", "builtin"}
expect, prefix = True, False
for i, t in enumerate(toks):
    if t in OPS or all(c in "();|&<>" for c in t):
        expect, prefix = True, False
        continue
    if t in ("-exec", "-execdir", "-ok"):  # find's argument list starts a new command
        expect, prefix = True, False
        continue
    if not expect:
        continue
    if t in PREFIX or t.endswith("=") or ("=" in t and not t.startswith("-") and re.match(r"^\w+=", t)):
        expect, prefix = True, True
        continue
    if prefix and t.startswith("-"):  # flags of a prefix: xargs -0, env -i, sudo -u is a known miss
        continue
    name = os.path.basename(t.lstrip("\\`$("))
    args = []
    for a in toks[i + 1:]:
        if a in OPS or all(c in "();|&<>" for c in a):
            break
        args.append(a)
    if name in ("grep", "egrep", "fgrep", "ggrep"):
        for j, a in enumerate(args):
            if (re.match(r"^-[A-Za-z0-9]*[rR]", a) or a in ("--recursive", "--dereference-recursive")
                    or a.startswith("--directories=rec") or (a in ("-d", "--directories") and j + 1 < len(args) and args[j + 1].startswith("rec"))):
                print("grep"); sys.exit(0)
    if name in ("sed", "gsed") and any(re.match(r"^-[A-Za-z]*i", a) or a.startswith("--in-place") for a in args):
        print("sed"); sys.exit(0)
    if name == "perl" and any(re.match(r"^-[pnlaw0-9]*i", a) for a in args):
        print("sed"); sys.exit(0)
    expect, prefix = False, False
