"""Convert Claude Code commands and subagents into Antigravity skills and subagents.
Usage: python3 -I agy-convert.py <plugin_dir> <skills_lib>   (called by sync-agy.sh)
Commands already in the shared skills library (~/.agents/skills) are skipped, so nothing is duplicated."""
import os, re, sys, glob
plugin, lib = sys.argv[1], os.path.expanduser(sys.argv[2])
H = os.path.expanduser("~")
def split(text):
    m = re.match(r"^---\n(.*?)\n---\n?(.*)$", text, re.S)
    if not m: return {}, text
    meta = {}
    for line in m.group(1).splitlines():
        k = re.match(r"^([A-Za-z_-]+):\s*(.*)$", line)
        if k: meta[k.group(1)] = k.group(2).strip().strip('"')
    return meta, m.group(2)
def q(s): return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'
cmds = sorted(glob.glob(f"{H}/.claude/commands/*.md"))
n_s = 0
for f in cmds:
    name = os.path.basename(f)[:-3]
    if os.path.isdir(os.path.join(lib, name)): continue
    meta, body = split(open(f).read())
    desc = meta.get("description") or next((l for l in body.splitlines() if l.strip() and not l.startswith("#")), name)
    body = re.sub(r"\$ARGUMENTS|\$\d|\{\{args\}\}", "(what the user asked for)", body)
    d = os.path.join(plugin, "skills", name); os.makedirs(d, exist_ok=True)
    open(os.path.join(d, "SKILL.md"), "w").write(f"---\nname: {name}\ndescription: {q(desc[:1000])}\n---\n\n{body}")
    n_s += 1
TOOLS = {"Read": "read_file", "Glob": "read_file", "Grep": "read_file", "Edit": "edit_file", "MultiEdit": "edit_file",
         "Write": "write_file", "Bash": "run_command", "WebSearch": "search_web", "WebFetch": "search_web"}
ALL = ["read_file", "edit_file", "write_file", "run_command", "manage_task", "search_web"]
agents = sorted(glob.glob(f"{H}/.claude/agents/*.md"))
n_a = 0
os.makedirs(os.path.join(plugin, "agents"), exist_ok=True)
for f in agents:
    meta, body = split(open(f).read())
    name = "claude-" + (meta.get("name") or os.path.basename(f)[:-3]).split(":")[-1]
    desc = (meta.get("description") or body.strip().splitlines()[0]).replace("\\n", " ")
    grants = [t.strip() for t in re.split(r"[,\s]+", meta.get("tools", "")) if t.strip()]
    tools = ALL if not grants or "*" in grants else sorted({TOOLS[g] for g in grants if g in TOOLS} | ({"manage_task"} if "Bash" in grants else set()))
    open(os.path.join(plugin, "agents", name + ".md"), "w").write(
        f"---\nname: {name}\ndescription: {q(desc[:1000])}\nsubagent: true\nmainAgent: false\ntools: [{', '.join(tools)}]\n---\n\n{body}")
    n_a += 1
# agy plugin import claude copies Claude's "model: opus|sonnet|haiku" into agents, and agy rejects those tiers
# (the loader skips the agent). Strip the line from every imported plugin's agents.
n_m = 0
for f in glob.glob(os.path.join(os.path.dirname(plugin), "*", "agents", "*.md")):
    t = open(f).read()
    meta_end = t.find("\n---", 4)
    if t.startswith("---\n") and meta_end > 0:
        head = re.sub(r"(?m)^model:\s*(opus|sonnet|haiku|inherit)\s*\n", "", t[:meta_end + 1])
        if head != t[:meta_end + 1]:
            open(f, "w").write(head + t[meta_end + 1:]); n_m += 1
print(f"stripped model tiers from {n_m} imported agents")
print(f"converted {n_s} commands -> skills, {n_a} subagents")
