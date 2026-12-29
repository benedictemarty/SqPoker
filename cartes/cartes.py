#!/usr/bin/env python3
# SPDX-License-Identifier: EUPL-1.2
"""Refait cartes.txt : cartes.py cartes.txt. Les figures sont dessinées ici, point par point, par moitié : la droite est le miroir de la gauche,
et le bas de la carte le haut tourné d'un demi-tour. Le jeu se construit sans ce programme : cartes.txt est fourni."""
import sys

W, H = 48, 88
RANGS = "A23456789TVDR"
LETTRES = {"A": "01110 10001 10001 11111 10001 10001 10001", "2": "01110 10001 00001 00110 01000 10000 11111",
           "3": "11110 00001 00001 01110 00001 00001 11110", "4": "00010 00110 01010 10010 11111 00010 00010",
           "5": "11111 10000 11110 00001 00001 10001 01110", "6": "01110 10000 10000 11110 10001 10001 01110",
           "7": "11111 00001 00010 00100 01000 01000 01000", "8": "01110 10001 10001 01110 10001 10001 01110",
           "9": "01110 10001 10001 01111 00001 00001 01110", "T": "100111 101101 101101 101101 101101 101101 100111",
           "V": "10001 10001 10001 10001 01010 01010 00100", "D": "11110 10001 10001 10001 10001 10001 11110",
           "R": "11110 10001 10001 11110 10100 10010 10001"}
PETITS = ["0001000 0011100 0111110 1111111 1111111 0101010 0011100", "0110110 1111111 1111111 1111111 0111110 0011100 0001000",
          "0001000 0011100 0111110 1111111 0111110 0011100 0001000", "0011100 0011100 1101011 1111111 1101011 0001000 0011100"]
SIGNES = ["00011000 00111100 00111100 01111110 11111111 11111111 11111111 01011010 00011000 00111100",
          "01100110 11111111 11111111 11111111 11111111 01111110 01111110 00111100 00111100 00011000",
          "00011000 00111100 00111100 01111110 01111110 11111111 01111110 01111110 00111100 00111100 00011000",
          "0001111000 0011111100 0011111100 0001111000 0110110110 1111111111 1111111111 0110110110 0000110000 0001111000"]
# colonnes, hauteur du milieu, à l'endroit ; l'autre moitié est tournée
G, M, D = 11, 20, 29
C = 43.5
PLACES = {"2": [(M, 13)], "3": [(M, 13), (M, C)], "4": [(G, 13), (D, 13)], "5": [(G, 13), (D, 13), (M, C)], "6": [(G, 13), (D, 13), (G, C), (D, C)],
          "7": [(G, 13), (D, 13), (G, C), (D, C), (M, 28, 1)], "8": [(G, 13), (D, 13), (G, C), (D, C), (M, 28)],
          "9": [(G, 13), (D, 13), (G, 33), (D, 33), (M, C)], "T": [(G, 13), (D, 13), (G, 33), (D, 33), (M, 23)]}
# par couleur : habit, doublure, cheveux
HABITS = ["BR#", "RBJ", "RCJ", "BCR"]
CEINTURE = """
#JJJJJJJJJJJJJJJJJJJ
####################
#JRJJRJJRJJRJJRJJRJJ
"""
ROI = """
...........#....#..#
..........#J#..#J##J
..........#JJ##JJ#JJ
..........#JJJJJJJJJ
..........#JRJJBJJRJ
..........#JJJJJJJJJ
..........##########
..........#hh.......
.........#hh........
.........#hh..####..
.........#hh........
.........#hh..#B#...
.........#hh........
.........#hh.......#
.........#hh....####
.........#hhh.#####.
.........#hhhh...RRR
.........#hhhhhh....
..........#hhhhhhhhh
..........##hhhhhhhh
........####hhhhhhhh
......##aa###hhhhhhh
.....#aaaaJ###hhhhhh
....#aaaaaJJ.###hhhh
...#aaaaaaaJ..#.####
..#aaaaaaaaJJ..#...#
.#aaaaaaaaaaJ#..#.#b
.#aaaaaaaaaaJ..#..#b
#aaa#aaaaaaaJJ...#bb
#aaa#aaaaaaaaJ#..#bb
#aaa#aaaaaaaaJ...#bJ
#aaa#aaaaaaaaJJ..#bb
#aaa#aaaaaaaaaJ#.#bb
#aaa#aaaaaaaaaJ..#bJ
#JJJ#aaaaaaaaaJ..#bb
#JJJ#aaaaaaaaaJ#.#bb
#...#aaaaaaaaaJ..#bJ
#####aaaaaaaaaJ..#bb
""" + CEINTURE
DAME = """
..............#..#..
.............#J##J##
............#JJJJJJJ
............#JRJJBJJ
...........#########
..........#hhhhhhhhh
.........#hhhhhhhh..
.........#hhhhhh....
........#hhhhh......
........#hhhh..###..
........#hhh........
........#hhh..#B#...
........#hhh..###...
........#hhh........
........#hhh.......#
........#hhhh.......
........#hhhh....RRR
........#hhhh.....RR
........#hhhhh......
.......#hhhhh##.....
.......#hhhh#.######
.......#hhhh#.......
......##hhh##J......
.....#aa###aaJJJ....
....#aaaaaaaaa#JJJJJ
...#aaaaaaaaaaa#..JR
..#aaaaaaaaaaaab#..J
..#aaa#aaaaaaabbb#..
.#aaaa#aaaaaaabbbb##
.#aaa#aaaaaaaJbbbbbb
#aaaa#aaaaaaaJbbJbbb
#aaa#aaaaaaaaJbbbbbJ
#aaa#aaaaaaaaJbbbbbb
#aaa#aaaaaaaaJbbJbbb
#JJJ#aaaaaaaaJbbbbbJ
#JJJ#aaaaaaaaJbbbbbb
#...#aaaaaaaaJbbJbbb
#####aaaaaaaaJbbbbbJ
""" + CEINTURE
VALET = """
....................
............########
..........##aaaaaaaa
.........#aaaaaaaaaa
.........#aaaJaaaJaa
.........#aaaaaaaaaa
..........##########
.........#hhhhhhhhhh
.........#hhhhhhhhhh
........#hhhh.hh.hh.
........#hhh..###...
........#hhh........
........#hhh..#B#...
........#hhh........
........#hhh.......#
........#hhh........
........#hhhh....RRR
........#hhhhh......
........#hhhh##.....
.........####.######
.............#......
.........####JJJJJJJ
.......##aaa#JJJJJJJ
.....##aaaaaa#######
....#aaaaaabbb#aaaaa
...#aaaaaaabbbaaaaa#
..#aaaaaaaabbbaaaaaJ
..#aaa#aaaabbbaaaaa#
.#aaaa#aaaabbbaaaaaa
.#aaa#aaaaabbbaaaaa#
#aaaa#aaaaabbbaaaaaJ
#aaa#aaaaaabbbaaaaa#
#aaa#aaaaaabbbaaaaaa
#aaa#aaaaaabbbaaaaa#
#JJJ#aaaaaabbbaaaaaJ
#JJJ#aaaaaabbbaaaaa#
#...#aaaaaabbbaaaaaa
#####aaaaaabbbaaaaa#
""" + CEINTURE
# ce que tient la figure, à droite de la tête ; 8 colonnes depuis x = 38
EPEE = "...#.... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ..#C#... ####### #JJJJJ# ####### ..#J#... ..#J#..."
FLEUR = "..##.... .#RR###. #RRR#RR# #RRRRRR# .##JJ##. #RRJJRR# #RRRRRR# .##RR##. ...##... ...V.... ...V.VV. ...VVV.. ...V.... .V.V.... .VVV.... ...V.... ...V.... ...V.... ...V.... ...V.... ...V.... ...V...."
LANCE = "...#.... ..#C#... ..#C#... .#CCC#.. .#CCC#.. #CCCCC#. #CCCCC#. .#CCC#.. ..#C#... ..###... ..#J#... ..#J#... ..#J#... ..#J#... ..#J#... ..#J#... ..#J#... ..#J#... ..#J#... ..#J#... ..#J#... ..#J#... ..#J#..."
OBJETS = {"R": EPEE, "D": FLEUR, "V": LANCE}


def pose(t, dessin, x0, y0, c, deux=True, seul=False):
    """Un dessin de 0 et de 1 et, sauf avis contraire, le même tête en bas à l'opposé."""
    for y, l in enumerate(dessin.split()):
        for x, b in enumerate(l):
            if b == "1":
                if not seul:
                    t[y0 + y][x0 + x] = c
                if deux:
                    t[H - 1 - y0 - y][W - 1 - x0 - x] = c


def grand(signe):
    """Le signe de l'as : 24 points de large, calculé."""
    def disque(x, y, cx, cy, r):
        return (x - cx) ** 2 + (y - cy) ** 2 <= r * r

    def coeur(x, y):                       # x, y de -12 à 12
        return disque(x, y, -5.6, -5, 6.3) or disque(x, y, 5.6, -5, 6.3) or (y >= -5 and abs(x) <= 11.6 * (1 - (y + 2.5) / 15) and y > -3)

    def pied(x, y):
        return 4 < y <= 12.5 and abs(x) <= 1.2 + max(0, y - 7) * .8

    def dedans(x, y):
        if signe == 0:
            return coeur(x, -y - 1) or pied(x, y)
        if signe == 1:
            return coeur(x, y)
        if signe == 2:
            return abs(x) / 9.5 + abs(y) / 12.5 <= 1
        return disque(x, y, 0, -6.2, 5.7) or disque(x, y, -6.2, 2.4, 5.7) or disque(x, y, 6.2, 2.4, 5.7) or disque(x, y, 0, 0, 3) or pied(x, y)
    return " ".join("".join("1" if dedans(x - 11.5, (y - 15.5) * .82) else "0" for x in range(24)) for y in range(32))


def cadre(t):
    """Liseré noir, coins arrondis : la table se voit au travers."""
    for x in range(W):
        t[0][x] = t[H - 1][x] = "#"
    for y in range(H):
        t[y][0] = t[y][W - 1] = "#"
    for x, y, c in ((0, 0, "x"), (1, 0, "x"), (0, 1, "x"), (1, 1, "#")):
        for u, v in ((x, y), (W - 1 - x, y), (x, H - 1 - y), (W - 1 - x, H - 1 - y)):
            t[v][u] = c


def figure(t, rang, signe):
    a, b, h = HABITS[signe]
    lignes = {"R": ROI, "D": DAME, "V": VALET}[rang].split()
    assert len(lignes) == 41 and all(len(l) == 20 for l in lignes), (rang, len(lignes), [l for l in lignes if len(l) != 20])
    demi = [["."] * W for _ in range(H // 2)]
    for y, l in enumerate(OBJETS[rang].split()):
        for x, c in enumerate(l):
            if c != "." and 38 + x < W - 1:
                demi[4 + y][38 + x] = c
    for y, l in enumerate(lignes):
        l = l.replace("a", a).replace("b", b).replace("h", h)
        plein = l + l[::-1]
        bord = [x for x, c in enumerate(plein) if c != "."]
        for x, c in enumerate(plein):      # le blanc entre les bords cache ce qui est derrière
            if bord and bord[0] <= x <= bord[-1]:
                demi[3 + y][4 + x] = c
    for y in range(H // 2):
        for x in range(W):
            t[y][x] = demi[y][x]
            t[H - 1 - y][W - 1 - x] = demi[y][x]


def carte(rang, signe):
    t = [["."] * W for _ in range(H)]
    c = "R" if signe in (1, 2) else "#"
    if rang in "VDR":
        figure(t, rang, signe)
    elif rang == "A":
        pose(t, grand(signe), 12, 28, c, deux=False)
    else:
        d = SIGNES[signe]
        h = len(d.split())
        large = len(d.split()[0]) > 8       # le trèfle, deux points de plus
        for p in PLACES[rang]:
            y0 = int(p[1] - h / 2 + 1)
            pose(t, d, p[0] - large, y0, c, deux=p[1] != C and len(p) == 2)
    pose(t, LETTRES[rang], 2, 3, c)
    pose(t, PETITS[signe], 2, 12, c)
    cadre(t)
    return t


def dos():
    t = [["."] * W for _ in range(H)]
    for y in range(3, H - 3):
        for x in range(3, W - 3):
            if x in (3, W - 4) or y in (3, H - 4):
                t[y][x] = "C"
            else:                          # losanges, les mêmes tête en bas
                u, v = (x + y - 67) % 14, (x - y + 20) % 14
                t[y][x] = "C" if 0 in (u, v) else "." if u == v == 7 else "B"
    cadre(t)
    return t


with open(sys.argv[1], "w") as f:
    f.write(f"; Cartes du poker, {W} x {H} points, dessinées pour le Squale par cartes.py.\n"
            "; . blanc, # noir, R rouge, B bleu, J jaune, C cyan, V vert, x la table. Ordre : pique, coeur, carreau, trèfle, de l'as au roi ; puis le dos.\n")
    for s in range(4):
        for r in RANGS:
            f.write(f"carte {r}{'PCKT'[s]}\n" + "".join("".join(l) + "\n" for l in carte(r, s)))
    f.write("carte dos\n" + "".join("".join(l) + "\n" for l in dos()))
