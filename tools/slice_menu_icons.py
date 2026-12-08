"""Cut the icons in front of a battle's menu items (UiKit.item_icon) out of their sheet.

    python tools/slice_menu_icons.py

The sheet, art/sheets/menu_icons/sheet.png (git-ignored, made in ChatGPT), is a 4 x 4
grid of white glyphs on black. Each cell becomes art/ui/icon_<name>.png: 96 x 96, white,
its brightness turned into see-through, the glyph centred and scaled to fill FILL pixels
on its longer side, like the menu screens' own icons (tools/make_ui.py).
"""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHEET = os.path.join(ROOT, "art", "sheets", "menu_icons", "sheet.png")
OUT = os.path.join(ROOT, "art", "ui")
NAMES = [
    "withdraw", "cards", "card", "deck",
    "hand", "sigil", "heal", "skip",
    "attack", "draw", "cog", "flag",
    "home", "exit", "eye", "play",
]
SIZE = 96
FILL = 82
# Darker than this is background (the sheet's black is not quite black everywhere).
FLOOR = 40


def main():
    sheet = Image.open(SHEET).convert("L")
    w, h = sheet.size
    for i, name in enumerate(NAMES):
        if name is None:
            continue
        r, c = divmod(i, 4)
        cell = sheet.crop((c * w // 4, r * h // 4, (c + 1) * w // 4, (r + 1) * h // 4))
        a = cell.point(lambda v: 0 if v < FLOOR else min(255, int((v - FLOOR) * 255 / (235 - FLOOR))))
        box = a.getbbox()
        glyph = a.crop(box)
        k = FILL / max(glyph.size)
        glyph = glyph.resize((max(1, round(glyph.width * k)), max(1, round(glyph.height * k))), Image.LANCZOS)
        alpha = Image.new("L", (SIZE, SIZE), 0)
        alpha.paste(glyph, ((SIZE - glyph.width) // 2, (SIZE - glyph.height) // 2))
        out = Image.new("RGBA", (SIZE, SIZE), (255, 255, 255, 0))
        out.putalpha(alpha)
        out.save(os.path.join(OUT, "icon_%s.png" % name))
    print("%d icons written to %s" % (sum(1 for n in NAMES if n), OUT))


main()
