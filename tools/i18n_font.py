"""Cut the Japanese fallback fonts down to the characters the translations use.

    python tools/i18n_font.py

The game's own fonts (Palatino and friends, see scripts/card_face.gd) have no Japanese
glyphs, so text in Japanese falls back on Noto Serif JP. The full font is over 6 MB per
weight; the game only needs the few hundred characters in data/locale/ja.json, so
this keeps those (plus ASCII and the punctuation the interface uses) and writes

    art/fonts/NotoSerifJP-Sub-Regular.otf
    art/fonts/NotoSerifJP-Sub-Bold.otf

Run it again after the Japanese translations change. The full fonts are downloaded
into art/fonts/src/ the first time (ignored by git and by Godot); they are licensed
under the SIL Open Font License 1.1 (art/fonts/OFL.txt).
"""
import io, json, os, sys, urllib.request

from fontTools import subset

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.join(ROOT, "art", "fonts")
SRC = os.path.join(FONTS, "src")
URL = "https://github.com/notofonts/noto-cjk/raw/main/Serif/SubsetOTF/JP/NotoSerifJP-%s.otf"
WEIGHTS = ["Regular", "Bold"]


def chars():
    text = "".join(chr(c) for c in range(0x20, 0x7F))
    # Punctuation the interface writes in every language.
    text += "·×–—…‘’“”«»¡¿°%"
    # Japanese punctuation and the kana, whole, so a new string rarely needs a new run.
    text += "".join(chr(c) for c in range(0x3000, 0x3040))
    text += "".join(chr(c) for c in range(0x3040, 0x3100))
    text += "".join(chr(c) for c in range(0xFF01, 0xFF5F))
    ja = json.load(io.open(os.path.join(ROOT, "data", "locale", "ja.json"), encoding="utf-8"))
    for k, v in ja.items():
        text += v
    return "".join(sorted(set(text)))


def main():
    os.makedirs(SRC, exist_ok=True)
    # Godot must not import the full fonts.
    io.open(os.path.join(SRC, ".gdignore"), "w").close()
    keep = chars()
    for w in WEIGHTS:
        src = os.path.join(SRC, "NotoSerifJP-%s.otf" % w)
        if not os.path.exists(src):
            print("downloading", os.path.basename(src))
            urllib.request.urlretrieve(URL % w, src)
        out = os.path.join(FONTS, "NotoSerifJP-Sub-%s.otf" % w)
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
