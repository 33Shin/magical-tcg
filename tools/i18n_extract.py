"""Collect every interface string from the scripts and bring data/locale/<code>.json up
to date (see scripts/i18n.gd).

    python tools/i18n_extract.py           update the files, report what is missing
    python tools/i18n_extract.py --check   only report; exit 1 if anything is missing

A key is the English text of:
  - a string literal passed to tr("...") or I18n.t("...")
  - every string literal on a line that ends with the comment #i18n (for the words in a
    const table, which are translated where they are used: tr(PAGES[i]))

A translation must hold the same placeholders (%s, %d, %%...) in the same order as its
key: GDScript's % fills them in order and cannot reorder them. --check reports any that
do not, and any translation that drops a "P%d" (the log turns it into "you" / "the
opponent") or the leading and trailing spaces of its key.

Each language file keeps its translations, gains the new keys (as "", to be
translated) and loses the keys no script uses any more. Keys are kept in the order the
scripts use them, so a file reads screen by screen.
"""
import io, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOCALE = os.path.join(ROOT, "data", "locale")
LANGS = ["ja", "fr", "de", "it", "es", "es_419", "pt_BR", "ko", "zh_CN", "zh_TW", "th", "id", "vi"]

# A GDScript string literal, double or single quoted, with its escapes.
LIT = r'"(?:[^"\\\n]|\\.)*"|\'(?:[^\'\\\n]|\\.)*\''
CALL = re.compile(r'(?<![\w.])(?:tr|I18n\.t)\(\s*(' + LIT + r')\s*[,)]')
ANY_LIT = re.compile(LIT)
PH = re.compile(r"%[-+ 0#]*[0-9]*(?:\.[0-9]+)?[sdifxXc%]")
ESC = {"n": "\n", "t": "\t", '"': '"', "'": "'", "\\": "\\"}


def unquote(lit):
    body = lit[1:-1]
    return re.sub(r"\\(.)", lambda m: ESC.get(m.group(1), "\\" + m.group(1)), body)


def keys():
    out = {}
    for base, _dirs, files in os.walk(os.path.join(ROOT, "scripts")):
        for f in sorted(files):
            if not f.endswith(".gd"):
                continue
            path = os.path.join(base, f)
            rel = os.path.relpath(path, ROOT).replace("\\", "/")
            for n, line in enumerate(io.open(path, encoding="utf-8"), 1):
                found = [m.group(1) for m in CALL.finditer(line)]
                if line.rstrip().endswith("#i18n"):
                    code = line.rstrip()[: -len("#i18n")]
                    found += ANY_LIT.findall(code)
                for lit in found:
                    k = unquote(lit)
                    if k.strip() and k not in out:
                        out[k] = "%s:%d" % (rel, n)
    return out


def main():
    check = "--check" in sys.argv
    ks = keys()
    os.makedirs(LOCALE, exist_ok=True)
    bad = 0
    for code in LANGS:
        path = os.path.join(LOCALE, code + ".json")
        old = {}
        if os.path.exists(path):
            old = json.load(io.open(path, encoding="utf-8"))
        new = {k: old.get(k, "") for k in ks}
        missing = [k for k in ks if not new[k]]
        gone = [k for k in old if k not in ks]
        bad += len(missing)
        for k, v in new.items():
            if not v:
                continue
            why = []
            if PH.findall(k) != PH.findall(v):
                why.append("placeholders %s -> %s" % (PH.findall(k), PH.findall(v)))
            if (k[:1] == " ") != (v[:1] == " ") or (k[-1:] == " ") != (v[-1:] == " "):
                why.append("leading/trailing space")
            if k.count("\n") != v.count("\n"):
                why.append("line breaks")
            if k.count("P%d") != v.count("P%d"):
                why.append('"P%d" (who did it) is lost')
            if why:
                bad += 1
                print("  %s %r: %s" % (code, k, "; ".join(why)))
        print("%s: %d keys, %d untranslated, %d dropped" % (code, len(ks), len(missing), len(gone)))
        if not check:
            with io.open(path, "w", encoding="utf-8", newline="\n") as fh:
                json.dump(new, fh, ensure_ascii=False, indent=1)
                fh.write("\n")
    if check and bad:
        sys.exit(1)


if __name__ == "__main__":
    main()
