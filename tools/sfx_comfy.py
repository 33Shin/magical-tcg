"""Generate the game's sound effects with Stable Audio 3 Medium in a local ComfyUI.

Run it with ComfyUI's own Python (it has soundfile):
    D:/ComfyUI_windows_portable/python_embeded/python.exe tools/sfx_comfy.py gen [name ...]
    D:/ComfyUI_windows_portable/python_embeded/python.exe tools/sfx_comfy.py install name=variant ...

gen      queues every shared sound, every cue (`gen cues`), or only the named ones on the server
         at 127.0.0.1:8188,
         VARIANTS takes each, and writes trimmed, loudness-matched candidates to
         sfx_takes/<name>/<name>_<n>.wav (outside the game, never imported by Godot).
install  copies the picked takes over sfx/<name>.wav.

The game plays cues (scripts/sfx.gd, CUES): each borrows one of the shared sounds in
SOUNDS until sfx/<cue>.wav exists. To give a cue its own sound, add its prompt to
CUE_PROMPTS, `gen` it, then `install cue=n`. Its takes are matched in loudness to the
shared sound it borrowed, so the cue's volume in CUES still fits.

The graph is tools/sfx_workflow_api.json; the same graph for the ComfyUI editor is
saved as "Magical TCG - SFX (Stable Audio 3)" in ComfyUI's workflows.
"""
import json, os, sys, time, uuid, urllib.request, urllib.parse, io, shutil, zlib
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SFX = os.path.join(ROOT, "sfx")
TAKES = os.path.join(ROOT, "sfx_takes")
SERVER = "http://127.0.0.1:8188"
SR = 44100
VARIANTS = 4

# name: (prompt, seconds generated, longest kept, seed).
# Prompts follow the SFX style of ComfyUI's Stable Audio 3 blueprint: source, material,
# space, how it evolves, then "Length: N seconds". The kept length is cut afterwards:
# the game fires many of these at once, so tails stay short.
SOUNDS = {
    "hover": ("Tiny soft card hover tick, a single light crisp flick of a fingertip brushing the edge of a stiff playing card, dry close-up, very short subtle UI feedback.", 1, 0.14, 101),
    "tap": ("Single small crystal tap, a fingertip tapping a polished magic glass shard, bright clean glassy ping with a short sparkling ring, dry close-up, fantasy card game UI.", 1, 0.5, 202),
    "draw": ("One thick playing card drawn quickly from the top of a deck, crisp paper slide with a soft airy swish, close-up, dry room.", 1, 0.5, 303),
    "land": ("One thick playing card slapped flat onto a wooden table, soft papery smack with a light wooden knock, close-up, dry room.", 1, 0.4, 404),
    "slam": ("Heavy magical card slammed onto a wooden table, deep powerful bass thud with a short rumbling magical shockwave tail, cinematic fantasy impact.", 2, 1.2, 505),
    "cast": ("Short magical spell cast, a quick rising shimmer of sparkling bell chimes with a soft airy whoosh, bright clean fantasy magic.", 1, 0.7, 606),
    "hit": ("Punchy fantasy combat hit, a creature's strike landing with a solid body thump and a sharp crack, short dry game impact.", 1, 0.35, 707),
    "blast": ("Magical energy blast impact, a bright burst of arcane energy with a deep punchy boom and crackling sparks, short cinematic fantasy spell hit.", 2, 0.8, 808),
    "die": ("Magical creature dissolving into embers, a soft crackle of burning sparks fading away with a falling airy whoosh and a low descending magical tone, fantasy defeat.", 2, 1.2, 909),
    "turn": ("Turn start chime, a warm two-note bell chime rising gently, fantasy card game notification, soft short reverb tail.", 2, 1.1, 1010),
    "swing": ("Fast short whoosh of a creature lunging to attack, a quick airy swish cutting through the air, clean and close.", 1, 0.3, 1111),
}

# cue: (prompt, seconds generated, longest kept), in sfx_cue_prompts.py. Each cue's seed
# comes from its name, so a cue's takes come out the same on every run.
sys.path.insert(0, HERE)
from sfx_cue_prompts import P as CUE_PROMPTS, MULTI


def borrowed(cue):
    """The shared sound a cue borrows, read from the CUES table in scripts/sfx.gd."""
    import re
    src = open(os.path.join(ROOT, "scripts", "sfx.gd"), encoding="utf-8").read()
    m = re.search(r'^\t"%s": \["([a-z]+)"' % re.escape(cue), src, re.M)
    if m is None:
        raise SystemExit("no cue %s in scripts/sfx.gd" % cue)
    return m.group(1)


def api(path, data=None):
    req = urllib.request.Request(SERVER + path, data=json.dumps(data).encode() if data is not None else None,
                                 headers={"Content-Type": "application/json"} if data is not None else {})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()


def graph(prompt, seconds, seed, prefix):
    g = json.load(open(os.path.join(HERE, "sfx_workflow_api.json"), encoding="utf-8"))
    g["6"]["inputs"]["text"] = "%s Length: %d second%s" % (prompt, seconds, "" if seconds == 1 else "s")
    g["11"]["inputs"]["seconds"] = float(seconds)
    g["11"]["inputs"]["batch_size"] = VARIANTS
    g["3"]["inputs"]["seed"] = seed
    g["13"]["inputs"]["filename_prefix"] = prefix
    return g


def run(g):
    pid = json.loads(api("/prompt", {"prompt": g, "client_id": str(uuid.uuid4())}))["prompt_id"]
    while True:
        h = json.loads(api("/history/" + pid))
        if pid in h and h[pid].get("status", {}).get("completed"):
            break
        if pid in h and h[pid].get("status", {}).get("status_str") == "error":
            raise RuntimeError(json.dumps(h[pid]["status"])[:2000])
        time.sleep(0.5)
    files = []
    for out in h[pid]["outputs"].values():
        for a in out.get("audio", []):
            q = urllib.parse.urlencode({"filename": a["filename"], "subfolder": a["subfolder"], "type": a["type"]})
            files.append(api("/view?" + q))
    return files


def rms(x):
    return float(np.sqrt(np.mean(x ** 2) + 1e-12))


def active_rms(x):
    """Loudness of the part that sounds, so long quiet tails don't skew the match."""
    env = np.abs(x)
    keep = env > 0.1 * env.max()
    return rms(x[keep]) if keep.any() else rms(x)


def shape(x, keep):
    """Mono, onset at 0, cut to the kept length (earlier if it has died away), faded."""
    if x.ndim > 1:
        x = x.mean(axis=1)
    win = int(SR * 0.004)
    env = np.convolve(np.abs(x), np.ones(win) / win, "same")
    peak = env.max() + 1e-9
    on = int(np.argmax(env > 0.06 * peak))
    on = max(0, on - int(SR * 0.004))
    x = x[on:]
    env = env[on:]
    alive = np.nonzero(env > 0.01 * peak)[0]
    end = min(len(x), int(SR * keep), (alive[-1] + int(SR * 0.03)) if len(alive) else len(x))
    x = x[:end].copy()
    fi = min(int(SR * 0.003), len(x))
    x[:fi] *= np.linspace(0, 1, fi)
    fo = min(int(len(x) * 0.35), int(SR * 0.25))
    x[len(x) - fo:] *= np.linspace(1, 0, fo) ** 2
    x -= np.mean(x)  # no DC click
    return x


def main_event(x):
    """Only the loudest sound of a take. Stable Audio often adds a softer hit before or
    after the one asked for within the second it makes, which for a click or a thud
    sounds like a double click. Keep the loudest from where it starts to where the next
    sound would begin, with short fades."""
    win = int(SR * 0.01)
    e = np.convolve(np.abs(x), np.ones(win) / win, "same")
    e /= e.max() + 1e-9
    pk = int(np.argmax(e))
    step = int(SR * 0.002)
    start = pk
    while start > 0 and e[start] > 0.08:
        start -= step
    start = max(0, start - int(SR * 0.004))
    end, fell = len(x), None
    for k in range(pk, len(e), step):
        if fell is None and e[k] < 0.12:
            fell = k
        elif fell is not None and e[k] > 0.3:
            end = max(fell, k - int(SR * 0.006))
            break
    y = x[start:end].copy()
    fi = min(int(SR * 0.002), len(y))
    y[:fi] *= np.linspace(0, 1, fi)
    fo = min(int(SR * 0.015), len(y))
    y[len(y) - fo:] *= np.linspace(1, 0, fo) ** 2
    return y


def match(x, ref):
    """Keep the old placeholder's loudness so the volumes set in code stay right."""
    x = x * (active_rms(ref) / active_rms(x))
    p = np.abs(x).max()
    return x * (0.98 / p) if p > 0.98 else x


def gen(names):
    for name in names:
        if name in SOUNDS:
            prompt, secs, keep, seed = SOUNDS[name]
            ref_path = os.path.join(TAKES, "_placeholder", name + ".wav")
            if not os.path.exists(ref_path):
                os.makedirs(os.path.dirname(ref_path), exist_ok=True)
                shutil.copy(os.path.join(SFX, name + ".wav"), ref_path)
        elif name in CUE_PROMPTS:
            prompt, secs, keep = CUE_PROMPTS[name]
            seed = zlib.crc32(name.encode())
            ref_path = os.path.join(SFX, borrowed(name) + ".wav")
        else:
            raise SystemExit("no prompt for %s: add it to CUE_PROMPTS" % name)
        ref, _ = sf.read(ref_path)
        t0 = time.time()
        blobs = run(graph(prompt, secs, seed, "magical_tcg_sfx/" + name))
        out = os.path.join(TAKES, name)
        os.makedirs(out, exist_ok=True)
        for i, b in enumerate(blobs, 1):
            x, sr = sf.read(io.BytesIO(b), always_2d=True)
            if sr != SR:
                raise RuntimeError("unexpected rate %d" % sr)
            y = shape(x, keep)
            if name in CUE_PROMPTS and name not in MULTI:
                y = main_event(y)
            y = match(y, ref)
            sf.write(os.path.join(out, "%s_%d.wav" % (name, i)), y, SR, subtype="PCM_16")
        print("%-6s %d takes  %.1fs" % (name, len(blobs), time.time() - t0), flush=True)


def install(picks):
    for p in picks:
        name, n = p.split("=")
        src = os.path.join(TAKES, name, "%s_%s.wav" % (name, n))
        shutil.copy(src, os.path.join(SFX, name + ".wav"))
        print("installed", name, "take", n)


if __name__ == "__main__":
    cmd, rest = sys.argv[1], sys.argv[2:]
    if cmd == "gen":
        gen(list(CUE_PROMPTS) if rest == ["cues"] else (rest or list(SOUNDS)))
    elif cmd == "install":
        install(rest)
