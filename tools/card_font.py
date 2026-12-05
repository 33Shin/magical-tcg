"""Make the fonts the card faces are written in (scripts/card_face.gd).

    python tools/card_font.py

Titles (names, stage, HP, type line, footer) are in Almendra Bold, used as it is. The
rules, attack names and flavour text are in Noto Serif, which comes as one variable font
of several MB: this cuts the three styles the cards use (Regular, SemiBold, Italic) out
of it as plain fonts (and SemiBold Italic, for card names in rules text), keeping the
Latin characters (with accents, for when card text is translated) and punctuation, and
writes

    art/fonts/Almendra-Bold.ttf
    art/fonts/NotoSerif-Card-Regular.ttf
    art/fonts/NotoSerif-Card-SemiBold.ttf
    art/fonts/NotoSerif-Card-Italic.ttf
    art/fonts/NotoSerif-Card-SemiBoldItalic.ttf

The source fonts are downloaded into art/fonts/src/ the first time (ignored by git and by
Godot). Both are under the SIL Open Font License 1.1: art/fonts/OFL-Almendra.txt and
art/fonts/OFL-NotoSerif.txt.
"""
import os, shutil, sys, urllib.request

from fontTools import subset, ttLib
from fontTools.varLib import instancer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.join(ROOT, "art", "fonts")
SRC = os.path.join(FONTS, "src")
GF = "https://raw.githubusercontent.com/google/fonts/main/ofl/"
FILES = {
    "Almendra-Bold.ttf": GF + "almendra/Almendra-Bold.ttf",
    "NotoSerif-VF.ttf": GF + "notoserif/NotoSerif%5Bwdth,wght%5D.ttf",
    "NotoSerif-Italic-VF.ttf": GF + "notoserif/NotoSerif-Italic%5Bwdth,wght%5D.ttf",
}
# out name: (variable source, weight)
STYLES = {
    "NotoSerif-Card-Regular.ttf": ("NotoSerif-VF.ttf", 400),
    "NotoSerif-Card-SemiBold.ttf": ("NotoSerif-VF.ttf", 600),
    "NotoSerif-Card-Italic.ttf": ("NotoSerif-Italic-VF.ttf", 400),
    "NotoSerif-Card-SemiBoldItalic.ttf": ("NotoSerif-Italic-VF.ttf", 600),
}
# Latin with every accent, combining marks, and the general punctuation and symbol blocks.
KEEP = [(0x20, 0x24F), (0x300, 0x36F), (0x1E00, 0x1EFF), (0x2000, 0x2BFF)]


def main():
    os.makedirs(SRC, exist_ok=True)
    # Godot must not import the source fonts.
    open(os.path.join(SRC, ".gdignore"), "w").close()
    for name, url in FILES.items():
        path = os.path.join(SRC, name)
        if not os.path.exists(path):
            print("downloading", name)
            urllib.request.urlretrieve(url, path)
    shutil.copyfile(os.path.join(SRC, "Almendra-Bold.ttf"), os.path.join(FONTS, "Almendra-Bold.ttf"))
    unicodes = [c for a, b in KEEP for c in range(a, b + 1)]
    for out, (src, wght) in STYLES.items():
        font = ttLib.TTFont(os.path.join(SRC, src))
        font = instancer.instantiateVariableFont(font, {"wght": wght, "wdth": 100}, updateFontNames=True)
        opts = subset.Options()
        opts.layout_features = ["*"]
        opts.name_IDs = ["*"]
        opts.notdef_outline = True
        s = subset.Subsetter(opts)
        s.populate(unicodes=unicodes)
        s.subset(font)
        dest = os.path.join(FONTS, out)
        font.save(dest)
        print("%s: %d KB" % (out, os.path.getsize(dest) // 1024))


if __name__ == "__main__":
    sys.exit(main())
