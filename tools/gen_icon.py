"""To the Yield's card icon for Magelight's mod list (magelight/ToTheYield/icon.png, 256x256 PNG).

    python -I tools/gen_icon.py

Two crossed blades in the page's accent gold on its card colour, drawn with Pillow; no art is copied.
"""
import math, os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(HERE, 'magelight', 'ToTheYield', 'icon.png')
S = 4                      # supersample, then shrink for smooth edges
N = 256 * S
CARD = (28, 26, 23, 255)
EDGE = (74, 66, 54, 255)
GOLD = (201, 164, 92, 255)
INK = (236, 230, 218, 255)


def blade(d, angle):
    c = N / 2
    ux, uy = math.cos(angle), math.sin(angle)      # along the blade, tip direction
    px, py = -uy, ux                               # across it
    def pt(a, b):
        return (c + ux * a * S + px * b * S, c + uy * a * S + py * b * S)
    d.polygon([pt(-64, -7), pt(70, -7), pt(96, 0), pt(70, 7), pt(-64, 7)], fill=INK)   # blade
    d.line([pt(-56, 0), pt(66, 0)], fill=(180, 172, 158, 255), width=2 * S)            # fuller
    d.polygon([pt(-70, -24), pt(-62, -24), pt(-62, 24), pt(-70, 24)], fill=GOLD)        # guard
    d.polygon([pt(-98, -5), pt(-70, -5), pt(-70, 5), pt(-98, 5)], fill=GOLD)            # grip
    d.ellipse([pt(-106, 0)[0] - 9 * S, pt(-106, 0)[1] - 9 * S, pt(-106, 0)[0] + 9 * S, pt(-106, 0)[1] + 9 * S], fill=GOLD)


im = Image.new('RGBA', (N, N), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
d.rounded_rectangle([4 * S, 4 * S, N - 4 * S, N - 4 * S], radius=28 * S, fill=CARD, outline=EDGE, width=3 * S)
blade(d, math.radians(-45))     # tip up-right
blade(d, math.radians(-135))    # tip up-left
im = im.resize((256, 256), Image.LANCZOS)
im.save(OUT, optimize=True)
print(OUT, os.path.getsize(OUT), 'bytes')
