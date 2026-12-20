"""Build the game's sound cues from ElevenLabs: sounds from its shared library and sounds
made new for a cue (tools/sfx_el_prompts.py). How it all goes is in docs/making_sounds.md.

Run it with ComfyUI's Python (it has numpy and soundfile); ffmpeg must be on the PATH:
    PY=D:/ComfyUI_windows_portable/python_embeded/python.exe
    $PY tools/sfx_el.py rank  library.json        rank the library search results per cue
    $PY tools/sfx_el.py review [parts]            write them as text to read and order by hand
    $PY tools/sfx_el.py need [depth]              list the picked sounds still to download (need.json)
    $PY tools/sfx_el.py unpack file.bin ...       unpack the audio the browser saved
    $PY tools/sfx_el.py build [cue ...]           measure, order and shape the takes of each cue
    $PY tools/sfx_el.py table [cue ...]           print the takes of each cue
    $PY tools/sfx_el.py install [cue=n ...]       copy takes into sfx/ (no names: take 1 of all;
                                                  cue=old puts back the sound from before,
                                                  cue=silent gives it the "silent sound")
    $PY tools/sfx_el.py page <dir>                write the listening page's files

library.json is what the Sound Effects page's search returned for every search in
tools/sfx_el_queries.py (saved from the browser: {search: {"p": by downloads, "t": trending}}).
sfx_takes_el/order.json is the hand order (cue: [library ids, best first]); a library sound
not in it was read and turned down. Library audio is in sfx_takes_el/_full/<id>.opus, a cue's
own generations in sfx_takes_el/_own/<cue>/. Takes go to sfx_takes_el/<cue>/<cue>_<n>.wav,
with sfx_takes_el/takes.json saying where each came from.

Every take is cut to the cue's length, faded, and matched in loudness to the shared sound
the cue borrowed, so the volumes in scripts/sfx.gd still fit.
"""
import json, math, os, re, shutil, subprocess, sys, urllib.request
import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SFX = os.path.join(ROOT, "sfx")
OUT = os.path.join(ROOT, "sfx_takes_el")
FULL = os.path.join(OUT, "_full")
OWN = os.path.join(OUT, "_own")
SR = 48000
TAKES = 4
POOL = 12  # library sounds kept per cue by rank()
BUCKET = "https://storage.googleapis.com/eleven-public-prod/"

sys.path.insert(0, HERE)
from sfx_cue_prompts import P as CUE_PROMPTS, MULTI
from sfx_el_queries import Q
from sfx_el_prompts import G as GEN, FIRST

# Cues the old prompt table never had.
EXTRA = {
    "attack_hit_ember": ("A fire attack hits: a punchy impact with a quick roaring burst of flame and a crackle of sparks, short.", 1, 0.8),
    "attack_hit_weak_ember": ("A devastating fire strike: a sharp cracking impact, then a massive erupting fireball with a roaring blaze, a deep sub-bass boom and a rumbling shockwave with falling embers. Enormous and overwhelming.", 1, 1.4),
    "attack_hit_tide": ("A water attack hits: a punchy impact with a hard splash of water and a quick wet spray, short.", 1, 0.8),
    "attack_hit_weak_tide": ("A devastating water strike: a sharp cracking impact, then a colossal tidal wave crashing down, a deep sub-bass watery boom and a rumbling shockwave with heavy spray raining down. Enormous and overwhelming.", 1, 1.4),
    "attack_hit_grove": ("A nature attack hits: a punchy woody impact, a thick vine whip crack with a rustle of leaves and snapping twigs, short.", 1, 0.8),
    "attack_hit_weak_grove": ("A devastating nature strike: a sharp cracking whip impact, then a colossal ancient tree crashing down, huge trunks splintering, a deep sub-bass earthy boom and a rumbling shockwave with a storm of leaves. Enormous and overwhelming.", 1, 1.4),
    "attack_hit_storm": ("A lightning attack hits: a punchy impact with a sharp electric zap and a quick crackle of sparks, short.", 1, 0.8),
    "attack_hit_weak_storm": ("A devastating lightning strike: a blinding sharp electric crack, then a colossal thunderclap exploding overhead, a deep sub-bass boom and rolling thunder with crackling arcs of electricity. Enormous and overwhelming.", 1, 1.4),
    "attack_hit_void": ("A dark magic attack hits: a punchy impact with a deep hollow dark pulse and a short eerie reversed whoosh, short.", 1, 0.8),
    "attack_hit_weak_void": ("A devastating dark magic strike: a sharp cracking impact, then a colossal implosion sucking the air in and bursting out as a dark roaring shockwave, a deep sub-bass boom and a hollow tearing rumble. Enormous and overwhelming.", 1, 1.4),
    "attack_hit_stone": ("A rock attack hits: a punchy impact of heavy stone striking stone, a hard crack with a few falling pebbles, short.", 1, 0.8),
    "attack_hit_weak_stone": ("A devastating rock strike: a sharp cracking impact, then a colossal boulder shattering a cliff face, a deep sub-bass ground-shaking boom and a rumbling landslide of falling rubble. Enormous and overwhelming.", 1, 1.4),
    "attack_hit_native": ("A martial arts strike lands: a fast tight whoosh into a hard sharp punch impact, a dry fleshy smack with a solid body thud, like a kung fu film hit. Very short and punchy.", 1, 0.6),
    "attack_hit_weak_native": ("A devastating physical blast: a colossal punch landing with explosive force, a sharp bone-cracking impact, then a burst of compressed air blasting outward with a deep sub-bass boom and a short rumbling shockwave. Pure physical force, no magic, no fire. Enormous and overwhelming.", 1, 1.3),
    "mark_hush": ("A spell silenced, soft muffled magical gulp closing into quiet, short debuff.", 1, 0.6),
    "mark_exposed": ("Armor cracking open, short sharp crack with a dark low tone, defense broken.", 1, 0.6),
    "mark_reflect": ("A mirror shield forming, bright glassy shimmer with a ringing ping, short.", 1, 0.7),
}
MULTI = set(MULTI) | {"mark_reflect"}

STOP = set("a an the of to and or with for in on at by from into onto as is it its this that one single short very "
           "soft quick sound effect sfx game fantasy close up dry room clean bright card cards playing".split())
# Words that put a sound outside this game's world (painted fantasy, wood, parchment, crystal).
BAD = ("sci-fi scifi futuristic cyber cyberpunk robot robotic laser digital electronic synth synthesizer 8-bit 8bit "
       "chiptune retro arcade glitch glitchy horror scary creepy zombie gun gunshot pistol rifle car engine phone "
       "voice voices vocal speech says saying spoken announcer narrator scream screaming laugh laughing crowd "
       "applause cheering casino slot anime meme fart burp baby hologram holographic neon tech techno dubstep "
       "trap beat mobile cartoon cartoony comedic goofy whoop boing").split()
ALLOW = {  # bad words a cue may still want
    "confused_self_hit": {"cartoon", "cartoony", "comedic", "goofy", "boing"},
}
MANY = ("sequence of", "multiple", "variations", "variation", "pack of", "set of", "series of", "10 short",
        "several different", "compilation", "collection")
NOT_ONE_SHOT = ("ambience", "ambiance", "ambient", "loop", "looping", "seamless", "background", "soundscape",
                "atmosphere", "music track", "song", "melody loop")


def stem(w):
    for suf in ("ing", "ed", "es", "s"):
        if len(w) > len(suf) + 3 and w.endswith(suf):
            return w[:-len(suf)]
    return w


def words(s):
    return [stem(w) for w in re.findall(r"[a-z0-9\-]+", s.lower())]


def cue_spec(cue):
    """(what the cue should sound like, -, its length in seconds). A cue whose own new
    sound leads is as long as that sound was asked to be."""
    text, sec, keep = CUE_PROMPTS.get(cue) or EXTRA[cue]
    return (text, sec, GEN[cue][0]) if cue in FIRST else (text, sec, keep)


def cue_terms(cue):
    t = {}
    for w in words(cue_spec(cue)[0]):
        if w not in STOP:
            t[w] = 1.0
    for q in Q[cue].split(";"):
        for w in words(q):
            if w not in STOP:
                t[w] = 2.0
    return t


def rank(lib_path):
    lib = json.load(open(lib_path, encoding="utf-8"))
    out = {}
    for cue in Q:
        keep = cue_spec(cue)[2]
        terms = cue_terms(cue)
        tot = sum(terms.values())
        allow = ALLOW.get(cue, set())
        pool = {}
        for qi, q in enumerate(s.strip() for s in Q[cue].split(";")):
            for kind in "pt":
                for r, x in enumerate(lib.get(q, {}).get(kind, [])):
                    b = (1.0, 0.75, 0.55)[min(qi, 2)] * (1 - r / 25.0) * (1.0 if kind == "t" else 0.8)
                    e = pool.setdefault(x["id"], dict(x, pos=0.0))
                    e["pos"] = max(e["pos"], b)
        seen_text = {}
        cands = []
        for x in pool.values():
            txt = x["t"].lower()
            ws = set(words(txt))
            if any(k in txt for k in NOT_ONE_SHOT):
                continue
            d = x["d"]
            if d is not None and (d > max(6.0, keep * 6) or d < keep * 0.35):
                continue
            s = sum(v for w, v in terms.items() if w in ws) / tot
            s += 0.6 * x["pos"]
            s += 0.35 * min(math.log10(1 + x["n"]) / 3.0, 1.0)
            s -= 0.5 * sum(1 for w in BAD if w in ws and w not in allow)
            if any(k in txt for k in MANY) and cue not in MULTI:
                s -= 0.5
            if d is None:
                s -= 0.15
            if len(txt) > 450:
                s -= 0.2
            # the same prompt generated many times: keep the most downloaded few
            k = re.sub(r"\W+", " ", txt)[:80]
            seen_text[k] = seen_text.get(k, 0) + 1
            cands.append(dict(id=x["id"], t=x["t"], d=d, n=x["n"], m=x["m"], u=x["u"], s=round(s, 3), k=k))
        cands.sort(key=lambda c: (-c["s"], -c["n"]))
        used, top = {}, []
        for c in cands:
            if used.get(c["k"], 0) >= 2:
                continue
            used[c["k"]] = used.get(c["k"], 0) + 1
            top.append(c)
            if len(top) >= POOL:
                break
        out[cue] = top
    os.makedirs(OUT, exist_ok=True)
    open(os.path.join(OUT, ".gdignore"), "w").close()
    json.dump(out, open(os.path.join(OUT, "ranked.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("ranked %d cues, %d candidates" % (len(out), sum(len(v) for v in out.values())))
    thin = [c for c, v in out.items() if len(v) < 4]
    if thin:
        print("thin:", thin)


def picks():
    """cue: [ids, best first]: the hand-made order (order.json) where a cue has one,
    else rank()'s."""
    ranked = json.load(open(os.path.join(OUT, "ranked.json"), encoding="utf-8"))
    order_path = os.path.join(OUT, "order.json")
    order = json.load(open(order_path, encoding="utf-8")) if os.path.exists(order_path) else {}
    return {cue: order.get(cue) or [c["id"] for c in v] for cue, v in ranked.items()}


def need(depth=3):
    """Write the ids of picked sounds whose audio is not on disk yet (for the browser):
    every cue's best first, then every cue's second, so a rate limit starves no cue."""
    ids = []
    for k in range(int(depth)):
        for v in picks().values():
            if k < len(v) and v[k] not in ids and not os.path.exists(os.path.join(FULL, v[k] + ".opus")):
                ids.append(v[k])
    json.dump(ids, open(os.path.join(OUT, "need.json"), "w"))
    print("need %d" % len(ids))


def review(parts=4):
    """Write the ranked sounds as text files to read and order by hand (review_<n>.txt)."""
    ranked = json.load(open(os.path.join(OUT, "ranked.json"), encoding="utf-8"))
    src = open(os.path.join(ROOT, "scripts", "sfx.gd"), encoding="utf-8").read()
    what = dict(re.findall(r'^\t"([a-z_]+)": \[.*, "([^"]+)"\],', src, re.M))
    cues = list(ranked)
    per = -(-len(cues) // int(parts))
    for n in range(int(parts)):
        with open(os.path.join(OUT, "review_%d.txt" % (n + 1)), "w", encoding="utf-8") as f:
            for cue in cues[n * per:(n + 1) * per]:
                prompt, _, keep = cue_spec(cue)
                f.write("\n### %s | plays when: %s | wanted length %.2fs%s\n    wanted sound: %s\n" % (
                    cue, what.get(cue, ""), keep, " | may be several sounds" if cue in MULTI else " | ONE sound", prompt))
                for c in ranked[cue]:
                    f.write("  %s | %s | %d dl | %s | %s\n" % (
                        c["id"], ("%.1fs" % c["d"]) if c["d"] is not None else "?s", c["n"], c["m"],
                        re.sub(r"\s+", " ", c["t"])[:330]))
    print("wrote %d review files" % int(parts))


def unpack(paths):
    """Unpack what the browser saved: [u16 id length, id, u32 length, Ogg Opus bytes] repeated.
    A library sound's id is its own; a generation's is <cue>__<take> and goes to _own/<cue>/."""
    import struct
    os.makedirs(FULL, exist_ok=True)
    n = 0
    for path in paths:
        b = open(path, "rb").read()
        o = 0
        while o < len(b):
            k, = struct.unpack_from("<H", b, o)
            i = b[o + 2:o + 2 + k].decode()
            m, = struct.unpack_from("<I", b, o + 2 + k)
            o += 6 + k
            d = FULL
            if "__" in i:
                d = os.path.join(OWN, i.split("__")[0])
                os.makedirs(d, exist_ok=True)
            open(os.path.join(d, i + ".opus"), "wb").write(b[o:o + m])
            o += m
            n += 1
    print("unpacked %d" % n)


def decode(path):
    """Any audio file as float32 [n, 2] at SR."""
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"],
                         capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32).reshape(-1, 2).copy()


def envelope(x, ms):
    m = np.abs(x).max(axis=1)
    win = max(1, int(SR * ms / 1000))
    return np.convolve(m, np.ones(win) / win, "same")


def events(x):
    """[start, end] sample spans of the separate sounds in x (a gap of 90 ms parts them)."""
    e = envelope(x, 8)
    pk = e.max() + 1e-9
    on = e > 0.07 * pk
    spans, start, last = [], None, None
    gap = int(SR * 0.09)
    idx = np.nonzero(on)[0]
    if not len(idx):
        return []
    start = last = idx[0]
    for i in idx[1:]:
        if i - last > gap:
            spans.append((start, last))
            start = i
        last = i
    spans.append((start, last))
    return [s for s in spans if s[1] - s[0] > int(SR * 0.004)]


def rms(x):
    return float(np.sqrt(np.mean(x ** 2) + 1e-12))


def active_rms(x):
    env = np.abs(x)
    keep = env > 0.1 * env.max()
    return rms(x[keep]) if keep.any() else rms(x)


def measure(x, keep, multi, made=0.0):
    """How well a sound fits a cue of length `keep`: numbers and one audio score. A library
    sound is cut to its loudest event (the rest is often another take or a noise) and to the
    cue's length. A sound made for the cue (`made`: the seconds it was asked to be) is kept
    from its start to the end of its tail, as long as it was asked to be; where one sound is
    wanted it stops before a second one that starts about the cue's length in."""
    if len(x) < SR * 0.02 or np.abs(x).max() < 1e-4:
        return None
    sp = events(x)
    if not sp:
        return None
    e = envelope(x, 8)
    lim = keep
    if made:
        lim = max(made, keep)
        start = sp[0][0]
        end = int(np.nonzero(e > 0.004 * e.max())[0][-1])
        later = [] if multi else [s for s in sp[1:] if s[0] >= start + int(SR * keep * 0.9)]
        if later:
            end = max(sp[0][1], later[0][0] - int(SR * 0.01))
        sp = [s for s in sp if s[0] < end]
        span = (start, end)
    else:
        # the loudest event
        main = max(sp, key=lambda s: e[s[0]:s[1] + 1].max())
        span = (sp[0][0], sp[-1][1]) if multi else main
    seg = x[span[0]:span[1] + 1]
    dur = len(seg) / SR
    es = envelope(seg, 4)
    attack = float(np.argmax(es > 0.5 * es.max())) / SR
    # the part of the sound's energy that survives the cut to the cue's length
    cut = seg[:int(SR * lim)]
    kept = float((cut ** 2).sum() / ((seg ** 2).sum() + 1e-12))
    # hiss or room noise under the sound: level of the quietest tenth of the whole file
    q = np.sort(envelope(x, 30))
    floor = float(q[len(q) // 10] / (q[-1] + 1e-9))
    clip = float((np.abs(x) > 0.985).mean())
    n = len(sp)
    s = 0.0
    s += 0.5 * min(kept, 1.0)
    fit = dur / keep
    s += 0.3 if 0.45 <= fit <= 1.6 else (0.15 if 0.3 <= fit <= 3.0 else 0.0)
    if not multi:
        s += 0.2 if n == 1 else (0.1 if n == 2 else 0.0)
    else:
        s += 0.2
    s -= 0.0 if made else min(0.3, floor * 3.0)
    s -= 0.3 if clip > 0.002 else 0.0
    return dict(dur=round(dur, 3), n=n, attack=round(attack, 3), kept=round(kept, 2), floor=round(floor, 3),
                clip=round(clip, 4), span=span, lim=lim, audio=round(s, 3))


def shape(x, span, keep, stereo):
    seg = x[max(0, span[0] - int(SR * 0.004)):span[1] + int(SR * 0.05)].copy()
    seg = seg[:int(SR * keep)]
    if not stereo:
        seg = seg.mean(axis=1, keepdims=True)
    fi = min(int(SR * 0.003), len(seg))
    seg[:fi] *= np.linspace(0, 1, fi)[:, None]
    fo = min(int(len(seg) * 0.35), int(SR * 0.25))
    seg[len(seg) - fo:] *= (np.linspace(1, 0, fo) ** 2)[:, None]
    seg -= seg.mean(axis=0)
    return seg


def borrowed(cue):
    src = open(os.path.join(ROOT, "scripts", "sfx.gd"), encoding="utf-8").read()
    return re.search(r'^\t"%s": \["([a-z]+)"' % re.escape(cue), src, re.M).group(1)


def match(x, ref):
    x = x * (active_rms(ref) / active_rms(x))
    p = np.abs(x).max()
    return x * (0.98 / p) if p > 0.98 else x


def own_files(cue):
    d = os.path.join(OWN, cue)
    return sorted(os.path.join(d, f) for f in os.listdir(d)) if os.path.isdir(d) else []


def build(cues):
    ranked = json.load(open(os.path.join(OUT, "ranked.json"), encoding="utf-8"))
    meta_path = os.path.join(OUT, "takes.json")
    meta = json.load(open(meta_path, encoding="utf-8")) if os.path.exists(meta_path) else {}
    order_path = os.path.join(OUT, "order.json")  # cue: [ids, best first], set by hand
    order = json.load(open(order_path, encoding="utf-8")) if os.path.exists(order_path) else {}
    for cue in cues or list(Q):
        keep = cue_spec(cue)[2]
        multi = cue in MULTI
        ref, _ = sf.read(os.path.join(SFX, borrowed(cue) + ".wav"))
        lib, own = [], []
        hi = {os.path.splitext(os.path.basename(p))[0]: p for p in own_files(cue)}
        for c in ranked.get(cue, []):
            if cue in order and c["id"] not in order[cue]:
                continue  # read and turned down
            p = os.path.join(FULL, c["id"] + ".opus")
            if not os.path.exists(p):
                continue
            x = decode(p)
            m = measure(x, keep, multi)
            if m is None:
                continue
            lib.append(dict(c, dl=c["n"], src="library", path=p, x=x, **m, total=round(c["s"] + 1.2 * m["audio"], 3)))
        for name, p in hi.items():  # generations made for this cue
            x = decode(p)
            m = measure(x, keep, multi, GEN[cue][0])
            if m is None:
                continue
            own.append(dict(id=name, t="generated: " + GEN[cue][1], d=None, dl=0, m="v3", s=0, src="generated",
                            path=p, x=x, **m, total=round(m["audio"], 3)))
        lib.sort(key=lambda r: -r["total"])
        if cue in order:
            pos = {k: i for i, k in enumerate(order[cue])}
            # the hand order, but a sound that measures badly (several events where one is
            # wanted, noisy, far too short) goes behind the ones that measure well
            lib.sort(key=lambda r: (r["audio"] < 0.45, pos[r["id"]]))
        own.sort(key=lambda r: -r["total"])
        # The game's own sounds lead where they were made to (FIRST); elsewhere the library's
        # do, and the generations are the other choices. A library sound that measures badly
        # (mostly cut away, noisy, several sounds where one is wanted) never leads.
        ok = [r for r in lib if r["audio"] >= 0.6 and r["kept"] >= 0.7 and r["dur"] >= 0.4 * keep and r["floor"] <= 0.05]
        if cue in FIRST:
            rows = own[:4] + (ok or lib)[:2]
        elif own:
            rows = ok[:3] + own[:max(3, TAKES - len(ok))]
        else:
            rows = (ok + [r for r in lib if r not in ok])[:TAKES]
        d = os.path.join(OUT, cue)
        if os.path.isdir(d):
            shutil.rmtree(d)
        os.makedirs(d)
        meta[cue] = []
        for i, r in enumerate(rows, 1):
            y = match(shape(r["x"], r["span"], r["lim"], keep >= 0.5), ref)
            sf.write(os.path.join(d, "%s_%d.wav" % (cue, i)), y, SR, subtype="PCM_16")
            meta[cue].append({k: r[k] for k in ("id", "src", "t", "dl", "m", "dur", "kept", "floor", "total", "audio")}
                             | {"events": r["n"], "len": round(len(y) / SR, 3),
                                "path": os.path.relpath(r["path"], OUT).replace("\\", "/")})
        print("%-20s %d takes (%d library, %d generated to choose from)" % (cue, len(meta[cue]), len(lib), len(own)), flush=True)
    json.dump(meta, open(meta_path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


def table(cues):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    meta = json.load(open(os.path.join(OUT, "takes.json"), encoding="utf-8"))
    for cue in cues or list(Q):
        print("%s  [%.2fs%s]" % (cue, cue_spec(cue)[2], " multi" if cue in MULTI else ""))
        for i, t in enumerate(meta.get(cue, []), 1):
            print("  %d %s %4d dl  %.2fs ev%d kept%.2f fl%.3f  %s" % (
                i, "G" if t["src"] == "generated" else "L", t["dl"], t["dur"], t["events"],
                t["kept"], t["floor"], re.sub(r"\s+", " ", t["t"])[:105]))


SILENT = ("loading_in", -14.0)  # the cue whose old sound it is, and the volume that cue plays at


def silent(cue):
    """Give `cue` the "silent sound": the small, barely noticeable sound loading_in had before
    December 2026 (_was/loading_in.wav), which the user named so on 2026-12-20. Its level is
    shifted by the difference between the two cues' volumes in sfx.gd, so it is as quiet in
    this cue as it was in loading_in."""
    src = open(os.path.join(ROOT, "scripts", "sfx.gd"), encoding="utf-8").read()
    db = float(re.search(r'^\t"%s": \["[a-z]+", (-?[\d.]+)' % re.escape(cue), src, re.M).group(1))
    x, sr = sf.read(os.path.join(OUT, "_was", SILENT[0] + ".wav"), always_2d=True, dtype="float32")
    x = x * 10 ** ((SILENT[1] - db) / 20)
    p = np.abs(x).max()
    if p > 0.98:
        x = x * (0.98 / p)
    sf.write(os.path.join(SFX, cue + ".wav"), x, sr, subtype="PCM_16")


def install(picks):
    meta = json.load(open(os.path.join(OUT, "takes.json"), encoding="utf-8"))
    if not picks:
        picks = ["%s=1" % c for c in Q if meta.get(c)]
    # installed.json remembers which take each cue has in the game (the listening page marks it)
    inst = os.path.join(OUT, "installed.json")
    now = json.load(open(inst, encoding="utf-8")) if os.path.exists(inst) else {}
    for p in picks:
        cue, n = p.split("=")
        if n == "silent":
            silent(cue)
            now[cue] = n
            continue
        # `old` puts back the sound the game had before these (kept in _was/)
        src = os.path.join(OUT, "_was", cue + ".wav") if n == "old" else os.path.join(OUT, cue, "%s_%s.wav" % (cue, n))
        shutil.copy(src, os.path.join(SFX, cue + ".wav"))
        now[cue] = n if n == "old" else int(n)
    with open(inst, "w", encoding="utf-8") as f:
        json.dump(now, f, indent=0, sort_keys=True)
    print("installed", len(picks))


def page(out):
    """Write the listening page's files into `out`: cues.json and takes/<cue>.wav, where a
    cue's takes are joined one after another, the sound the game had before (git HEAD)
    first; and music.json with music/<track>.mp3."""
    import io
    meta = json.load(open(os.path.join(OUT, "takes.json"), encoding="utf-8"))
    src = open(os.path.join(ROOT, "scripts", "sfx.gd"), encoding="utf-8").read()
    rows = re.findall(r'^\t"([a-z_]+)": \["([a-z]+)", (-?[\d.]+), ([\d.]+), "([^"]+)", "([^"]+)"\],', src, re.M)
    os.makedirs(os.path.join(out, "takes"), exist_ok=True)
    inst = os.path.join(OUT, "installed.json")
    live = json.load(open(inst, encoding="utf-8")) if os.path.exists(inst) else {}
    cues = []
    for cue, base, db, _, group, what in rows:
        if cue not in meta:
            continue
        parts = []
        old = subprocess.run(["git", "-C", ROOT, "show", "HEAD:sfx/%s.wav" % cue], capture_output=True).stdout
        if old[:4] == b"RIFF":
            tmp = os.path.join(out, "_old.wav")
            open(tmp, "wb").write(old)
            x = decode(tmp)
            os.remove(tmp)
            if sf.info(io.BytesIO(old)).channels == 1:
                x = x[:, :1]
            parts.append(("old", "old", x, "The sound the game had (Stable Audio)"))
        for i, t in enumerate(meta[cue], 1):
            x, _ = sf.read(os.path.join(OUT, cue, "%s_%d.wav" % (cue, i)), always_2d=True, dtype="float32")
            parts.append((i, t["src"], x, re.sub(r"\s+", " ", t["t"]).replace("generated: ", "")[:300]))
        ch = max(x.shape[1] for _, _, x, _ in parts)
        gap = np.zeros((int(SR * 0.05), ch), dtype="float32")
        buf, off, takes = [], 0.0, []
        for k, kind, x, note in parts:
            if x.shape[1] < ch:
                x = np.repeat(x, ch, axis=1)
            takes.append({"k": k, "src": kind, "off": round(off, 4), "dur": round(len(x) / SR, 4), "note": note})
            buf += [x, gap]
            off += (len(x) + len(gap)) / SR
        sf.write(os.path.join(out, "takes", cue + ".wav"), np.concatenate(buf), SR, subtype="PCM_16")
        cues.append({"cue": cue, "what": what, "group": group, "base": base, "db": float(db), "installed": live.get(cue, 1),
                     "prompt": GEN[cue][1] if cue in GEN else cue_spec(cue)[0], "takes": takes})
    with open(os.path.join(out, "cues.json"), "w", encoding="utf-8") as f:
        f.write("[\n" + ",\n".join(json.dumps(c, ensure_ascii=False) for c in cues) + "\n]\n")
    # the music
    import music_el
    os.makedirs(os.path.join(out, "music"), exist_ok=True)
    index = {m["file"]: m for m in json.load(open(os.path.join(ROOT, "music_takes", "mus_index.json"), encoding="utf-8"))} \
        if os.path.exists(os.path.join(ROOT, "music_takes", "mus_index.json")) else {}
    tracks = []
    for name, take in music_el.TRACKS.items():
        ogg = os.path.join(ROOT, "music", name + ".ogg")
        subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", ogg, "-c:a", "libmp3lame", "-b:a", "160k",
                        os.path.join(out, "music", name + ".mp3")], check=True)
        kind = name.rsplit("_", 1)[0]
        key = {"battle_1": "battle_a", "battle_3": "battle_a", "battle_2": "battle_b", "battle_4": "battle_b"}.get(name, kind)
        tracks.append({"track": name, "set": kind, "title": index.get(take, {}).get("title", ""),
                       "dur": round(sf.info(ogg).duration, 1), "prompt": music_el.PROMPTS[key][1]})
    json.dump(tracks, open(os.path.join(out, "music.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("page files: %d cues, %d tracks" % (len(cues), len(tracks)))


if __name__ == "__main__":
    cmd, rest = sys.argv[1], sys.argv[2:]
    if cmd == "rank":
        rank(rest[0])
    elif cmd == "need":
        need(*rest)
    elif cmd == "review":
        review(*rest)
    elif cmd == "unpack":
        unpack(rest)
    elif cmd == "build":
        build(rest)
    elif cmd == "table":
        table(rest)
    elif cmd == "install":
        install(rest)
    elif cmd == "page":
        page(rest[0])
