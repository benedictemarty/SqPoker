/* SPDX-License-Identifier: EUPL-1.2 */
/* cartes SORTIE.bin SORTIE.inc CARTES.txt : range les 53 cartes du poker pour l'EF9365.
 * Entrée : « carte NOM », puis 88 lignes de 48 points ; « ; » en tête : commentaire. Sortie : 53 adresses, puis chaque carte ligne par ligne depuis le haut,
 * un octet par trait : couleur dans les trois bits forts, longueur dans les cinq faibles ; 0 finit la ligne. Le blanc (couleur 0) ne se trace pas.
 * Le liseré noir et les coins, les mêmes partout, sont vérifiés mais pas rangés : le jeu les trace lui-même.
 * Le .inc donne CARTES, l'adresse, et CARTEF, la fin. */
#include <stdio.h>
#include <string.h>

enum { L = 48, H = 88, N = 53, ADR = 0x4000, FIN = 0xBE00, LONG = 31 };
static const char couleurs[] = ".#RBJCVx";              /* x : la table, dans les coins seulement */
static unsigned char z[FIN - ADR + 2 * L];

int main(int argc, char **argv)
{
    char s[200];
    int n = 0, y = H, o = 2 * N, no = 0;
    if (argc != 4) return 2;
    FILE *f = fopen(argv[3], "r");
    if (!f) { perror(argv[3]); return 1; }
    while (fgets(s, sizeof s, f)) {
        no++;
        s[strcspn(s, "\r\n")] = 0;
        if (*s == ';' || !*s) continue;
        if (!strncmp(s, "carte ", 6)) {
            if (y != H || n == N) { fprintf(stderr, "%s:%d : carte précédente incomplète, ou plus de %d cartes\n", argv[3], no, N); return 1; }
            z[2 * n] = (unsigned char)((ADR + o) >> 8);
            z[2 * n + 1] = (unsigned char)(ADR + o);
            n++;
            y = 0;
            continue;
        }
        if (y == H || strlen(s) != L || strspn(s, couleurs) != L) { fprintf(stderr, "%s:%d : il faut %d lignes de %d points parmi %s\n", argv[3], no, H, L, couleurs); return 1; }
        for (int x = 0; x < L; x++) {
            int h = y < H - 1 - y ? y : H - 1 - y, g = x < L - 1 - x ? x : L - 1 - x;
            char bord = g + h < 2 && (!g || !h) ? 'x' : !g || !h ? '#' : 0;
            if (bord ? s[x] != bord : s[x] == 'x') { fprintf(stderr, "%s:%d : liseré ou coin incorrect, point %d\n", argv[3], no, x + 1); return 1; }
            if (bord) s[x] = '.';
        }
        int fin = L;
        while (fin && s[fin - 1] == '.') fin--;
        for (int x = 0, l; x < fin; x += l) {
            for (l = 1; x + l < fin && l < LONG && s[x + l] == s[x]; l++) { }
            z[o++] = (unsigned char)((strchr(couleurs, s[x]) - couleurs) << 5 | l);
        }
        z[o++] = 0;
        y++;
        if (o > FIN - ADR) { fprintf(stderr, "%s : trop gros, %d octets\n", argv[3], o); return 1; }
    }
    fclose(f);
    if (n != N || y != H) { fprintf(stderr, "%s : %d cartes au lieu de %d, ou la dernière incomplète\n", argv[3], n, N); return 1; }
    f = fopen(argv[1], "wb");
    if (!f || fwrite(z, 1, (size_t)o, f) != (size_t)o || fclose(f)) { perror(argv[1]); return 1; }
    f = fopen(argv[2], "w");
    if (!f) { perror(argv[2]); return 1; }
    fprintf(f, "CARTES  EQU $%04X\nCARTEF  EQU $%04X\n", ADR, ADR + o);
    return fclose(f) != 0;
}
