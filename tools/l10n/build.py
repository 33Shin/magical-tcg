# -*- coding: utf-8 -*-
"""Build the card translations: data/locale/cards/<lang>.json.

    python tools/l10n/build.py            match, check and write every language
    python tools/l10n/build.py --check    only report; exit 1 if anything is wrong
    python tools/l10n/build.py --table    also write docs/card_l10n_table.md for review

Every rules text on a card (attacks, abilities, Tactics, Crystals) is matched as a run
of the English templates in templates.py; each language file tools/l10n/<lang>.json
translates every template once ("templates") and every flavour line ("flavour"). The
output maps each English text to its translation, which the card face looks up
(I18n.card()). Card, attack and ability names stay English. Element and Affliction
names come from the interface translations (data/locale/<lang>.json), so cards and
menus use the same words.

Reports: texts no template matches, templates no card uses, translations missing or
with different placeholders, flavour lines missing.
"""
import io, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
from templates import T  # noqa: E402

LANGS = ["ja", "fr", "de", "it", "es", "es_419", "pt_BR", "ko", "zh_CN", "zh_TW", "th", "id", "vi"]
ELEMENTS = ["Ember", "Tide", "Grove", "Storm", "Void", "Stone", "Native"]
STATUSES = ["Asleep", "Burned", "Confused", "Paralyzed", "Poisoned"]
PH = re.compile(r"\{(c[2-6]?|n[23]?|e2?|s2?)\}")


def load(path):
    with io.open(path, encoding="utf-8") as f:
        return json.load(f)


def cards():
    out = []
    # One folder per expansion (data/cards/core, data/cards/din, ...).
    folder = os.path.join(ROOT, "data", "cards")
    for top, dirs, files in os.walk(folder):
        dirs.sort()
        for name in sorted(files):
            if name.endswith(".json"):
                out += load(os.path.join(top, name))
    return out


def texts(pool):
    """(rules texts, flavour lines, names) in first-seen order."""
    rules, flavour, names = {}, {}, set()
    for c in pool:
        names.add(c["name"])
        names.add(c["name"].split(" • ")[0])
        if c["type"] == "unit":
            if c.get("text"):
                flavour.setdefault(c["text"], c["name"])
        elif c.get("text"):
            rules.setdefault(c["text"], c["name"])
        ab = c.get("ability")
        if ab:
            names.add(ab["name"])
            if ab.get("text"):
                rules.setdefault(ab["text"], c["name"])
        for a in c.get("attacks", []):
            names.add(a["name"])
            if a.get("text"):
                rules.setdefault(a["text"], c["name"])
    return rules, flavour, names


def compile_templates(names):
    alt = {
        "c": "|".join(re.escape(n) for n in sorted(names, key=len, reverse=True)),
        "n": r"\d+",
        "e": "|".join(ELEMENTS),
        "s": "|".join(STATUSES),
    }
    out = []
    for tid, en in T:
        seen, pat, pos = set(), "", 0
        for m in PH.finditer(en):
            pat += re.escape(en[pos:m.start()])
            key = m.group(1)
            if key in seen:
                pat += "(?P=%s)" % key
            else:
                seen.add(key)
                pat += "(?P<%s>%s)" % (key, alt[key[0]])
            pos = m.end()
        pat += re.escape(en[pos:])
        out.append((tid, en, re.compile(pat)))
    # Longest pattern first, so "Flip a coin. If heads, ..." beats "Flip a coin."
    out.sort(key=lambda t: -len(t[1]))
    return out


def match(text, comp, pos=0):
    """A list of (template id, values) covering text exactly, or None."""
    if pos == len(text):
        return []
    for tid, _en, rx in comp:
        m = rx.match(text, pos)
        if not m:
            continue
        end = m.end()
        if end != len(text) and text[end] != " ":
            continue
        rest = match(text, comp, end if end == len(text) else end + 1)
        if rest is not None:
            return [(tid, m.groupdict())] + rest
    return None


def render(segs, tr, ui):
    parts = []
    for tid, vals in segs:
        s = tr[tid]
        for k, v in vals.items():
            if k[0] in "es":
                v = ui.get(v) or v
            s = s.replace("{%s}" % k, v)
        parts.append(s)
    return parts


def join(lang, parts):
    # Japanese, Chinese and Thai sentences run on without spaces.
    sep = "" if lang in ("ja", "zh_CN", "zh_TW") else " "
    return sep.join(parts)


def main():
    check = "--check" in sys.argv
    table = "--table" in sys.argv
    pool = cards()
    rules, flavour, names = texts(pool)
    comp = compile_templates(names)
    en_of = dict(T)
    problems = []

    segs_of, used = {}, set()
    for t, card in rules.items():
        segs = match(t, comp)
        if segs is None:
            problems.append("no template matches (%s): %s" % (card, t))
            continue
        segs_of[t] = segs
        used.update(tid for tid, _ in segs)
    for tid, _ in T:
        if tid not in used:
            problems.append("template not used by any card: %s" % tid)

    rows = {t: {} for t in list(rules) + list(flavour)}
    for lang in LANGS:
        src_path = os.path.join(HERE, lang + ".json")
        src = load(src_path) if os.path.exists(src_path) else {}
        tr = src.get("templates", {})
        fl = src.get("flavour", {})
        ui = load(os.path.join(ROOT, "data", "locale", lang + ".json"))
        bad = False
        for tid, en in T:
            if not tr.get(tid):
                problems.append("%s: template %s is not translated" % (lang, tid))
                bad = True
            elif sorted(PH.findall(tr[tid])) != sorted(PH.findall(en)):
                problems.append("%s: template %s has placeholders %s, the English %s"
                                % (lang, tid, sorted(set(PH.findall(tr[tid]))), sorted(set(PH.findall(en)))))
                bad = True
        for t in flavour:
            if not fl.get(t):
                problems.append("%s: flavour not translated (%s): %s" % (lang, flavour[t], t[:60]))
        for k in list(tr):
            if k not in en_of:
                problems.append("%s: template %s no longer exists" % (lang, k))
        out = {}
        if not bad:
            for t, segs in segs_of.items():
                out[t] = join(lang, render(segs, tr, ui))
        for t in flavour:
            if fl.get(t):
                out[t] = fl[t]
        for t in out:
            rows[t][lang] = out[t]
        if not check:
            dst = os.path.join(ROOT, "data", "locale", "cards", lang + ".json")
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            with io.open(dst, "w", encoding="utf-8", newline="\n") as f:
                json.dump(out, f, ensure_ascii=False, indent=1)
                f.write("\n")

    if table and not check:
        write_table(rules, flavour, rows)

    for p in problems:
        print(p)
    print("%d rules texts, %d templates, %d flavour lines, %d problem(s)"
          % (len(rules), len(T), len(flavour), len(problems)))
    return 1 if problems else 0


LABEL = {"ja": "日本語", "fr": "Français", "de": "Deutsch", "it": "Italiano", "es": "Español",
         "es_419": "Español (LatAm)", "pt_BR": "Português (BR)", "ko": "한국어",
         "zh_CN": "简体中文", "zh_TW": "繁體中文", "th": "ไทย", "id": "Bahasa Indonesia",
         "vi": "Tiếng Việt"}


def write_table(rules, flavour, rows):
    def cell(s):
        return s.replace("|", "\\|").replace("\n", " ")
    lines = ["# Card text translations", "",
             "Generated by `python tools/l10n/build.py --table`; do not edit. Edit the",
             "templates (tools/l10n/templates.py) or a language (tools/l10n/<lang>.json).", ""]
    for title, group in (("Rules text", rules), ("Flavour", flavour)):
        lines += ["## " + title, "",
                  "| # | Card | English | " + " | ".join(LABEL[l] for l in LANGS) + " |",
                  "|---|---|---|" + "---|" * len(LANGS)]
        for i, (t, card) in enumerate(group.items(), 1):
            lines.append("| %d | %s | %s | %s |" % (i, cell(card), cell(t),
                         " | ".join(cell(rows[t].get(l, "")) for l in LANGS)))
        lines.append("")
    with io.open(os.path.join(ROOT, "docs", "card_l10n_table.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))


if __name__ == "__main__":
    sys.exit(main())
