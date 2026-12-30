#!/usr/bin/env python3
# SPDX-License-Identifier: EUPL-1.2
"""Refait cartes.txt : cartes.py cartes.txt. Les figures sont dessinées ici, point par point ;
le bas de la carte est le haut tourné d'un demi-tour. Le jeu se construit sans ce programme : cartes.txt est fourni."""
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
G, M, D = 13, 20, 27
C = 43.5
PLACES = {"2": [(M, 13)], "3": [(M, 13), (M, C)], "4": [(G, 13), (D, 13)], "5": [(G, 13), (D, 13), (M, C)], "6": [(G, 13), (D, 13), (G, C), (D, C)],
          "7": [(G, 13), (D, 13), (G, C), (D, C), (M, 28, 1)], "8": [(G, 13), (D, 13), (G, C), (D, C), (M, 28)],
          "9": [(G, 13), (D, 13), (G, 33), (D, 33), (M, C)], "T": [(G, 13), (D, 13), (G, 33), (D, 33), (M, 23)]}
# par signe : a et b, les habits ; h, les cheveux ; c, les reflets des cheveux du valet
HABITS = [{"a": "B", "b": "R", "h": "#", "c": "B"}, {"a": "R", "b": "B", "h": "#", "c": "B"},
          {"a": "R", "b": "C", "h": "J", "c": "#"}, {"a": "B", "b": "C", "h": "R", "c": "#"}]
# moitié haute, sans le filet, l'index ni la ceinture : 38 points sur 36, depuis x = 5, y = 5
VALET = """
...............#######...###..........
.............##BBBBBBB###RRR#.........
...........##BBBBBBBBB#RRR##R#........
..........#BBBBBBBBBBB#RR#..##....#...
.........#BBBBBB#BBBB#RR#B#......#C#..
.........#BBBBB#BBBBB#R#BBB#.....#C#..
.........#BBB#############B#.....#C#.#
..........###JJJJJJJJJJJJ###...#.#C##C
...........#h############h#....C##C#CC
..........#hh#..........#hh#...CCCCCCC
..........#h#............#h#...C##C#CC
..........##..###....###..##...#.#C##C
.........#h#.#...#..#...#.#h#....#J#.#
.........#h#..###....###..#h#....#J#..
.........#h#...#......#...#h#....#J#..
.........#h#..............#h#....#J#..
........##hh#.....##.....#hh##...#J#..
........#c###............###c#...#J#..
........###c##...RRRR...##c###...#J#..
.........#c#h#....RR....#h#c#....#J#..
.........##h####......####h##....#J#..
...........#..#J#....#J#..#......#J#..
..........#...#JJ####JJ#...#.....#J#..
.......####....#JJJJJJ#....####..#J#..
.....##Jb##.....#JJJJ#.....##bJ######.
....#JbJJb##.....#JJ#.....##bJJb#....#
....#bJJbJ#J##...#bb#...##J#JbJJ###..#
...#JJbbJJ#JJJ##.#bb#.##JJJ#JJbb#....#
...#JbJJJb#JaJJJ##JJ##JJJaJ#bJJJ###..#
...#bJJbbJ#JJaJJ#bJJb#JJaJJ#JbbJ#....#
...##bbJJ##JaJJJ#bJJb#JJJaJ##JJbb####.
..#aa####.#JaaaJ#bJJb#JaaaJ#.#####J#..
..#aaaa#..#JJJaJ#bJJb#JaJJJ#..#aa#J#..
.#aaaa#...#JJaJJ#bJJb#JJaJJ#...#a#J##.
.#aaaa#..#JJaJaJ#bJJb#JaJaJJ#..#a#J##.
.#aaa#...#JJJaJJ#bJJb#JJaJJJ#...##J##.
"""
DAME = """
..........#.......##.......#..........
..........##.....#JJ#.....##..........
..........#J#...#JJJJ#...#J#..........
..........#JJ#.#JJRRJJ#.#JJ#..........
..........#JJJ#JJRRRRJJ#JJJ#..........
..........#JRJJBJJRRJJ#JJRJ#..........
..........#JJJJJJJJJJJJJJJJ#.....###..
..........##################....#RRR#.
.........#J#hhhhh#..#hhhhh#J#..#RRRRR#
.........#J#hhhh#....#hhhh#J#..#RRJRR#
........#J#hhh##......##hhh#J#.#RRRRR#
........#J#hh#..........#hh#J#..#RRR#.
.......#JJ#h#.###....###.#h#JJ#..###..
.......#JJ#h#....#..#....#h#JJ#...V...
.......#JJ#h#.###....###.#h#JJ#.V.V.V.
.......#JJ#h#..#......#..#h#JJ#.VVVVV.
......#JJJ#h#............#h#JJJ#..V...
......#JJJ#h#.....##.....#h#JJJ#..V...
......#JJJ#hh#..........#hh#JJJ#..V...
......#JJ#hhh#...RRRR...#hhh#JJ#..V...
.....#JJJ#hhhh#...RR...#hhhh#JJJ#.V...
.....#JJJ#hh##h#......#h##hh#JJJ#.V...
.....#JJ#h##..#.######.#..##h#JJ#.V...
.....#JJ##.....J......J.....##JJ#.V...
....#####.......J....J.......###h####.
...#bbbb##.......J..J.......##bb#....#
..#bbbbbb##.......JJ.......##bbb###..#
..#bbbbbb#a##............##a#bbb#....#
..#bbbbbb#JJa############aJJ#bbb###..#
..#bbbbb##aaJaaaaaaaaaaaaJaa##bb#....#
..##bbb#b#aaaaJJaJaaJaJJaaaa#b#bb####.
..#b###b##aaaaaaJaJJaJaaaaaa##b###b#..
.#bbbbb#.##aaaaaaJaaJaaaaaa##.#bbbbb#.
.#bbbb#..#b#aaaaaaJJaaaaaa#b#..#bbbb#.
.#bbbb#..#b#aaaaaJaaJaaaaa#b#..#bbbb#.
#bbbb#..#bb#aaaaaJaaJaaaaa#bb#..#bbbb#
"""
ROI = """
.........##......#JJ#......##.........
.........#J#....#JRRJ#....#J#.....#...
.........#JJ#..#JJRRJJ#..#JJ#....#C#..
.........#JRJ##JJJJJJJJ##JRJ#....#C#..
.........#JJJJJJJJJJJJJJJJJJ#....#C#..
.........#JRRJJBBJJJJBBJJRRJ#....#C#..
.........#JJJJJJJJJJJJJJJJJJ#....#C#..
.........####################....#C#..
..........##..............##.....#C#..
.........#h#.####....####.#h#....#C#..
.........#h#.....#..#.....#h#....#C#..
........#hh#..###....###..#hh#...#C#..
........#h#....#......#....#h#...#C#..
........#h#................#h#...#C#..
........#hh#......##......#hh#...#C#..
........#hh#....##hh##....#hh#...#C#..
.......#hhhh#.##h####h##.#hhhh#..#C#..
.......#hhhhh#hh#....#hh#hhhhh#..#C#..
.......#hhhhhhh#.####.#hhhhhhh#..#C#..
........#h##hhhh#hhhh#hhhh##h#...#C#..
........##.R#hhhhhhhhhhhh#R.##...#C#..
.......#...RJ#hhhhhhhhhh#JR...########
.....###..#aJJ#hhhhhhhh#JJa#..##JJJJJ#
...##a#....#aJJ##hhhh##JJa#....#######
..#aaa#.#...#aJJJ####JJJa#...#.##....#
.#aaaa#......#aaJJJJJJaa#......#.##..#
.#aaaa#..#...#aaaaaaaaaa#...#..##....#
.#aaaa#......#aa#JJJJ#aa#......#.##..#
#aaaaa#.#....#aa#JaaJ#aa#....#.##....#
#aaaa#....#..#aa#JJJJ#aa#..#.....#####
#aaaa#.......#aa#JaaJ#aa#........#J#aa
#bbbb#..#....#aa#JJJJ#aa#....#..##J#bb
#bbbb#.....#.#aa#JaaJ#aa#.#.....#JJJ#b
#bbbb#.......#aa#JJJJ#aa#.......####b#
#bbb#..#.....#aa#JaaJ#aa#.....#..#bbb#
#bbb#.....#..#aa#JJJJ#aa#..#.....#bbb#
"""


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
    lignes = {"R": ROI, "D": DAME, "V": VALET}[rang].split()
    assert len(lignes) == 36 and all(len(l) == 38 for l in lignes), rang
    demi = [["."] * W for _ in range(H // 2)]
    for x in range(11, 44):                # le filet laisse la place de l'index
        demi[4][x] = "#"
    for y in range(4, 44):
        demi[y][43] = "#"
        if y > 23:
            demi[y][4] = "#"
    for y, l in enumerate(lignes):
        for x, c in enumerate(l):
            demi[5 + y][5 + x] = HABITS[signe].get(c, c)
    for x in range(5, 43):
        demi[41][x], demi[42][x], demi[43][x] = "#JR"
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
    pose(t, LETTRES[rang], 3, 4, c)
    pose(t, PETITS[signe], 2, 13, c)
    cadre(t)
    return t


def dos():
    t = [["."] * W for _ in range(H)]
    for y in range(3, H - 3):
        for x in range(3, W - 3):
            if x in (3, W - 4) or y in (3, H - 4):
                t[y][x] = "C"
            else:                          # losanges, les mêmes tête en bas
                u, v = (x + y - 67) % 20, (x - y + 20) % 20
                t[y][x] = "C" if 0 in (u, v) else "." if abs(u - 10) + abs(v - 10) < 5 else "B"
    cadre(t)
    return t


with open(sys.argv[1], "w") as f:
    f.write(f"; Cartes du poker, {W} x {H} points, dessinées pour le Squale par cartes.py.\n"
            "; . blanc, # noir, R rouge, B bleu, J jaune, C cyan, V vert, x la table. Ordre : pique, coeur, carreau, trèfle, de l'as au roi ; puis le dos.\n")
    for s in range(4):
        for r in RANGS:
            f.write(f"carte {r}{'PCKT'[s]}\n" + "".join("".join(l) + "\n" for l in carte(r, s)))
    f.write("carte dos\n" + "".join("".join(l) + "\n" for l in dos()))
