"""The Nameplates icon: an enemy's skull with his health bar over it.

Run from the addon folder: python -B .dev/make_icon.py media/Nameplates-Icon.tga [preview folder]
(Pillow). It writes a 64x64 32-bit TGA, as the 1.12 client reads; with a
preview folder, two enlarged PNGs to look at. The look is the family's
(ActionBars' first): a dark round backdrop, the addons' orange, the part that
matters lit."""
import sys
from PIL import Image, ImageDraw, ImageFilter

S = 256
ORANGE, ORANGE_HI, ORANGE_LO = (255, 158, 56), (255, 214, 150), (178, 110, 39)
DIM, DIM_HI, DIM_LO = (120, 92, 66), (170, 140, 110), (84, 64, 46)
BLACK = (0, 0, 0, 255)


def frame_rect(d, box, base, hi, r=0, edge=4):
    x0, y0, x1, y1 = box
    d.rounded_rectangle((x0 - edge, y0 - edge, x1 + edge, y1 + edge), radius=r + edge, fill=BLACK)
    d.rounded_rectangle(box, radius=r, fill=base)


def plate(d, g):  # Nameplates: an enemy's skull with his health bar floating over it
    frame_rect(d, (46, 40, 210, 70), DIM_LO, None, r=3, edge=6)
    d.rectangle((46, 40, 160, 70), fill=ORANGE)
    d.rectangle((50, 44, 156, 51), fill=ORANGE_HI)
    g.rectangle((46, 40, 160, 70), fill=(255, 158, 56, 130))
    d.ellipse((70, 86, 186, 194), fill=BLACK)              # the skull
    d.rounded_rectangle((92, 160, 164, 222), radius=12, fill=BLACK)
    d.ellipse((76, 92, 180, 188), fill=DIM_HI)
    d.rounded_rectangle((98, 160, 158, 216), radius=9, fill=DIM_HI)
    d.ellipse((92, 128, 124, 160), fill=BLACK)              # eyes
    d.ellipse((132, 128, 164, 160), fill=BLACK)
    d.polygon([(128, 164), (120, 180), (136, 180)], fill=BLACK)  # nose
    for x in (110, 128, 146):
        d.line((x, 196, x, 216), fill=BLACK, width=5)       # teeth


def render(draw):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(img).ellipse((6, 6, S - 6, S - 6), fill=(12, 10, 8, 235))
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    draw(ImageDraw.Draw(layer), ImageDraw.Draw(glow))
    out = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(10)))
    out = Image.alpha_composite(out, layer)
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).ellipse((6, 6, S - 6, S - 6), fill=255)
    out.putalpha(Image.composite(out.getchannel("A"), Image.new("L", (S, S), 0), mask))
    return out.resize((64, 64), Image.LANCZOS)


small = render(plate)
small.save(sys.argv[1])
if len(sys.argv) < 3:
    sys.exit()
from pathlib import Path
out_dir = Path(sys.argv[2])
small.resize((256, 256), Image.NEAREST).save(out_dir / "preview_big.png")
# What the minimap shows: 20x20 on a green map.
bg = Image.new("RGBA", (40, 40), (90, 110, 80, 255))
bg.alpha_composite(small.resize((20, 20), Image.LANCZOS), (10, 10))
bg.resize((160, 160), Image.NEAREST).save(out_dir / "preview_minimap.png")
