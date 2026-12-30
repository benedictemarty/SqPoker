# SPDX-License-Identifier: EUPL-1.2
# Image de 320 x 240 pour le catalogue : le haut de l'écran de titre et le logo du Squale. couverture.py TITRE.ppm LOGO.png SORTIE.png
import sys
from PIL import Image
t = Image.open(sys.argv[1]).convert('RGB').crop((0, 8, 256, 156))
o = Image.new('RGB', (320, 240), t.getpixel((1, 1)))
o.paste(t.resize((256 * 5, 148 * 5), Image.NEAREST).resize((320, 185), Image.LANCZOS), (0, 0))
m = Image.open(sys.argv[2]).convert('RGBA')
m = m.resize((40 * m.width // m.height, 40), Image.LANCZOS)
o.paste(m, ((320 - m.width) // 2, 192), m)
o.save(sys.argv[3])
