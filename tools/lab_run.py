"""Play AI-vs-AI games with the mechanics-lab decks and report which lab cards were
seen doing their thing and any script errors.

    python tools/lab_run.py [rounds]

The lab (data/lab/) holds one plain test card per effect script; it is only loaded
with --lab and is not part of the game's card pool. Each round plays the lab decks
against each other. A mechanic that never shows up is not necessarily broken:
the AI may simply not have drawn or wanted the card, so run more rounds.
"""
import json, re, subprocess, sys, os
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.path.join(ROOT, "..", "Godot_v4.7.2-stable_win64.exe")
rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 1
PAIRS = [("lab-a", "lab-b"), ("lab-c", "lab-a"), ("lab-b", "lab-c"), ("lab-e", "lab-f"), ("lab-g", "lab-h"), ("lab-h", "lab-g")]


def play(pair):
    r = subprocess.run([GODOT, "--path", ROOT, "--time-scale", "20", "--quit-after", "9000", "--",
                        "--auto", "--log", "--lab", "--deck=" + pair[0], "--deck2=" + pair[1]],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    return r.stdout + r.stderr


with ThreadPoolExecutor(3) as ex:
    logs = list(ex.map(play, PAIRS * rounds))
log = "\n".join(logs)
open(os.path.join(ROOT, "lab_run.log"), "w", encoding="utf-8").write(log)

units = json.load(open(os.path.join(ROOT, "data/lab/lab_units.json"), encoding="utf-8"))
tactics = json.load(open(os.path.join(ROOT, "data/lab/lab_tactics.json"), encoding="utf-8"))
want = {}
for u in units:
    for a in u["attacks"]:
        if a.get("fx"):
            want["attack  " + a["name"]] = " uses %s on" % a["name"]
    ab = u.get("ability")
    if ab and ab["kind"] == "active":
        want["ability " + ab["name"]] = "uses its ability " + ab["name"]
    elif ab and ab["kind"] == "enter":
        want["ability " + ab["name"]] = ": " + ab["name"]
    elif ab:
        want["passive " + u["name"]] = "plays " + u["name"]
for t in tactics:
    want["tactic  " + t["name"]] = "plays " + t["name"]

seen = [k for k, v in want.items() if v in log]
miss = [k for k in want if k not in seen]
errs = {}
for line in log.splitlines():
    if re.search(r"SCRIPT ERROR|Parse Error|^ERROR", line):
        errs[line.strip()] = errs.get(line.strip(), 0) + 1
wins = len(re.findall(r"GAME OVER", log))
print("%d games, %d finished, %d/%d lab cards seen in action" % (len(logs), wins, len(seen), len(want)))
print("not seen:", ", ".join(miss) or "none")
print("errors:", "none" if not errs else "")
for e, n in sorted(errs.items(), key=lambda kv: -kv[1]):
    print("  %4d  %s" % (n, e))
