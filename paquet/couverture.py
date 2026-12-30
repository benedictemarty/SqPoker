# SPDX-License-Identifier: EUPL-1.2
# Images de 320 x 240 pour le catalogue : une illustration 4:3, sombre en haut, et son titre.
# couverture.py SORTIE.png TITRE SOUS-TITRE ILLUSTRATION LOGO X Y : coin haut gauche du logo, large de 96 points
import sys
from PIL import Image, ImageDraw, ImageFont
sortie, titre, sous_titre, source, marque, x, y = sys.argv[1:]
o = Image.open(source).convert('RGB').resize((320, 240), Image.LANCZOS)
voile = Image.new('L', (1, 240))
for i in range(240): voile.putpixel((0, i), max(0, 190 - max(0, i - 40) * 6))
o.paste((0, 0, 30), (0, 0), voile.resize((320, 240)))
d = ImageDraw.Draw(o)
gras = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
d.text((160, 24), titre, font=ImageFont.truetype(gras, 36), fill=(255, 220, 40), anchor='mm', stroke_width=2, stroke_fill=(160, 0, 90))
d.text((160, 53), sous_titre, font=ImageFont.truetype(gras, 13), fill=(120, 230, 255), anchor='mm', stroke_width=1, stroke_fill=(0, 0, 40))
m = Image.open(marque)
m = m.resize((96, 96 * m.height // m.width), Image.LANCZOS)
o.paste(m, (int(x), int(y)), m)
o.save(sortie)
