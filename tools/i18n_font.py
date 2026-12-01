"""Cut the fallback fonts for Japanese, Korean, Chinese and Thai down to the characters
the translations use.

    python tools/i18n_font.py

The game's own fonts (Palatino and friends, see scripts/card_face.gd) have only Latin
glyphs, so text in these languages falls back on a Noto Serif font, one per script
(scripts/i18n.gd puts the one for the language in use first). The full fonts are
several MB per weight; the game needs only the characters in its translation files (the
interface's and the cards', data/locale/cards), so this keeps those (plus ASCII, the
punctuation the interface uses, and every language's own name, which the language menu
shows) and writes art/fonts/Noto*-Sub-<weight>.*

Run it again after any of these translations change. The full fonts are downloaded
into art/fonts/src/ the first time (ignored by git and by Godot); they are licensed
under the SIL Open Font License 1.1 (art/fonts/OFL.txt).
"""
import io, json, os, re, sys, urllib.request

from fontTools import subset

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.join(ROOT, "art", "fonts")
SRC = os.path.join(FONTS, "src")
CJK = "https://github.com/notofonts/noto-cjk/raw/main/Serif/SubsetOTF/%s/NotoSerif%s-%%s.otf"
THAI = "https://github.com/notofonts/notofonts.github.io/raw/main/fonts/NotoSerifThai/hinted/ttf/NotoSerifThai-%s.ttf"
WEIGHTS = ["Regular", "Bold"]


def span(a, b):
    return "".join(chr(c) for c in range(a, b))


# name: (language file, download URL with %s for the weight, extension, whole blocks kept
# so a new string rarely needs a new run)
SCRIPTS = {
    "NotoSerifJP": ("ja", CJK % ("JP", "JP"), "otf", span(0x3000, 0x3100) + span(0xFF01, 0xFF5F)),
    "NotoSerifKR": ("ko", CJK % ("KR", "KR"), "otf", span(0x3000, 0x3040) + span(0x3130, 0x3190) + span(0xFF01, 0xFF5F)),
    "NotoSerifSC": ("zh_CN", CJK % ("SC", "SC"), "otf", span(0x3000, 0x3040) + span(0xFF01, 0xFF5F)),
    "NotoSerifTC": ("zh_TW", CJK % ("TC", "TC"), "otf", span(0x3000, 0x3040) + span(0xFF01, 0xFF5F)),
    "NotoSerifThai": ("th", THAI, "ttf", span(0x0E00, 0x0E80)),
}


def lang_names():
    """Every language's own name, from I18n.LANGS: the language menu shows them all."""
    gd = io.open(os.path.join(ROOT, "scripts", "i18n.gd"), encoding="utf-8").read()
    return "".join(re.findall(r'\["[\w]+", "([^"]+)"\]', gd))


def chars(code, extra):
    text = span(0x20, 0x7F)
    # Punctuation the interface writes in every language.
    text += "·×–—…‘’“”«»¡¿°%"
    text += extra + lang_names()
    tr = json.load(io.open(os.path.join(ROOT, "data", "locale", code + ".json"), encoding="utf-8"))
    for v in tr.values():
        text += v
    # The card text (data/locale/cards, from tools/l10n/build.py).
    cards = os.path.join(ROOT, "data", "locale", "cards", code + ".json")
    if os.path.exists(cards):
        for v in json.load(io.open(cards, encoding="utf-8")).values():
            text += v
    return "".join(sorted(set(text)))


def main():
    os.makedirs(SRC, exist_ok=True)
    # Godot must not import the full fonts.
    io.open(os.path.join(SRC, ".gdignore"), "w").close()
    for name, (code, url, ext, extra) in SCRIPTS.items():
        keep = chars(code, extra)
        for w in WEIGHTS:
            src = os.path.join(SRC, "%s-%s.%s" % (name, w, ext))
            if not os.path.exists(src):
                print("downloading", os.path.basename(src))
                urllib.request.urlretrieve(url % w, src)
            out = os.path.join(FONTS, "%s-Sub-%s.%s" % (name, w, ext))
            opts = subset.Options()
            opts.layout_features = ["*"]
            opts.name_IDs = ["*"]
            opts.notdef_outline = True
            font = subset.load_font(src, opts)
            s = subset.Subsetter(opts)
            s.populate(text=keep)
            s.subset(font)
            subset.save_font(font, out, opts)
            print("%s: %d characters, %d KB" % (os.path.basename(out), len(keep), os.path.getsize(out) // 1024))


if __name__ == "__main__":
    sys.exit(main())
