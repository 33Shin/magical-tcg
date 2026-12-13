"""Play AI-vs-AI games with the mechanics-lab decks and report which lab cards were
seen doing their thing and any script errors.

    python tools/lab_run.py [rounds]

The lab (data/lab/) holds one plain test card per effect script; it is only loaded
with --lab and is not part of the game's card pool. Each round plays the lab decks
against each other. A mechanic that never shows up is not necessarily broken:
the AI may simply not have drawn or wanted the card, so run more rounds.
"""
import glob, json, re, subprocess, sys, os, tempfile
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = os.path.join(ROOT, "..", "Godot_v4.7.2-stable_win64.exe")
rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 1
PAIRS = [("lab-a", "lab-b"), ("lab-c", "lab-a"), ("lab-b", "lab-c"), ("lab-e", "lab-f"), ("lab-g", "lab-h"), ("lab-h", "lab-g")]
# The Darkness Invasion lab decks (lab-din-<part>-<letter>), each against the next one of
# its part, last against first.
_lab_ids = [d["id"] for d in json.load(open(os.path.join(ROOT, "data/lab/decks.json"), encoding="utf-8"))]
for part in sorted({i.rsplit("-", 1)[0] for i in _lab_ids if i.startswith("lab-din-")}):
    ids = sorted(i for i in _lab_ids if i.rsplit("-", 1)[0] == part)
    PAIRS += [(ids[k], ids[(k + 1) % len(ids)]) for k in range(len(ids))]


def play(pair):
    # Off screen, so the runs stay out of the way; script errors go to the log file, not
    # always to stdout, so each run keeps its own and both are read.
    fd, logf = tempfile.mkstemp(suffix=".log", prefix="lab_run_")
    os.close(fd)
    r = subprocess.run([GODOT, "--path", ROOT, "--position", "-2600,200", "--resolution", "1280x720",
                        "--time-scale", "20", "--quit-after", "9000", "--log-file", logf, "--",
                        "--auto", "--log", "--lab", "--deck=" + pair[0], "--deck2=" + pair[1]],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    with open(logf, encoding="utf-8", errors="replace") as f:
        errs = "\n".join(l for l in f if re.search(r"SCRIPT ERROR|Parse Error|^ERROR", l))
    os.remove(logf)
    return r.stdout + "\n" + errs


with ThreadPoolExecutor(3) as ex:
    logs = list(ex.map(play, PAIRS * rounds))
log = "\n".join(logs)
open(os.path.join(ROOT, "lab_run.log"), "w", encoding="utf-8").write(log)

cards = []
for f in sorted(glob.glob(os.path.join(ROOT, "data/lab/lab_*.json"))):
    cards += json.load(open(f, encoding="utf-8"))
units = [c for c in cards if c.get("type") == "unit"]
tactics = [c for c in cards if c.get("type") == "tactic"]
want = {}
for u in units:
    for a in u.get("attacks", []):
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
