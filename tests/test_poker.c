/* SPDX-License-Identifier: EUPL-1.2 */
/* Poker : test_poker CARTOUCHE SYMBOLES CARTES.txt [TOUT|DOSSIER]. Le moteur est comparé à un modèle en C, les cartes à leur dessin, puis on joue au clavier.
 * TOUT : les 2 598 960 mains au lieu d'une sur 41. DOSSIER : y range des captures des écrans. */
#include "check.h"
#include "squale.h"
#include <stdlib.h>
#include <string.h>

enum { DOS = 52, MISE = 0, ECART, GAGNE, DOUBLE, ABATTU, LESSIVE, TABLE = 13, PIEGE = 0x0300 };
static squale_t *m;
static struct { char nom[32]; unsigned v; } s[2048];
static int ns;
static char dessin[53][88][49];
static const char *dossier;

static unsigned S(const char *n)
{
    for (int i = 0; i < ns; i++) if (!strcmp(s[i].nom, n)) return s[i].v;
    printf("symbole absent : %s\n", n);
    exit(1);
}
static int o(const char *n) { return m->ram[S(n)]; }
static int o2(const char *n) { unsigned a = S(n); return m->ram[a] << 8 | m->ram[a + 1]; }
static void met(const char *n, int v) { m->ram[S(n)] = (uint8_t)v; }
static void met2(const char *n, int v) { unsigned a = S(n); m->ram[a] = (uint8_t)(v >> 8); m->ram[a + 1] = (uint8_t)v; }
static int point(int x, int y) { return m->gdp.vram[(255 - y) << 8 | x]; }
static void images(int n) { while (n--) { squale_frame(m); m->audio_len = 0; } }
static void capture(const char *n) { char p[300]; if (dossier) { images(2); snprintf(p, sizeof p, "%s/%s.ppm", dossier, n); CHECK(squale_screenshot(m, p)); } }

/* attend que le jeu attende une touche : dans « trame », appelé par « lire » ; rend le nombre d'images */
static int calme(void)
{
    int n = 0;
    for (; n < 600; n++) {
        unsigned pc = m->cpu.pc, r = (unsigned)(m->ram[m->cpu.s % 0xF000] << 8 | m->ram[(m->cpu.s + 1) % 0xF000]);
        if (pc >= S("trame") && pc < S("tic") && r > S("lire") && r < S("touche")) break;
        images(1);
    }
    CHECK(n < 600);
    return n;
}
static int touche(int c)
{
    int r = 4, b = 4;
    bool maj;
    if (c == 27) r = 2, b = 1;
    else if (c != ' ') CHECK(key_lookup((char)(c >= 'A' && c <= 'Z' ? c + 32 : c), &r, &b, &maj));
    key_set(m, r, b, true); images(3);
    key_set(m, r, b, false); images(3);
    return calme() + 6;
}
/* appelle un sous-programme ; rend A */
static int appelle(const char *n, int a, int b, long *t)
{
    long c = 0;
    m->cpu.s = 0xBE00;
    m->ram[0xBE00] = PIEGE >> 8; m->ram[0xBE01] = PIEGE & 255;
    m->cpu.pc = (uint16_t)S(n); m->cpu.a = (uint8_t)a; m->cpu.b = (uint8_t)b; m->cpu.dp = 0; m->cpu.cc |= 0x50;
    while (m->cpu.pc != PIEGE && c < 5000000) c += squale_step(m);
    m->audio_len = 0;
    CHECK(m->cpu.pc == PIEGE);
    if (t) *t = c;
    return m->cpu.a;
}

/* ---------- modèle, d'après le moteur de Poker pour Neo6502 ---------- */
static struct { unsigned x, credit, gain; int enjeu, prec, etat, result, cartd, perdu, suiv, main[5], garde[5], p[52]; } g;
static unsigned alea(void) { unsigned x = g.x; x ^= x << 7 & 0xFFFF; x ^= x >> 9; x ^= x << 8 & 0xFFFF; return g.x = x; }
static void melange(void)
{
    for (int i = 0; i < 52; i++) g.p[i] = i;
    for (int i = 51; i > 0; i--) { int j = (int)(alea() % (unsigned)(i + 1)), t = g.p[i]; g.p[i] = g.p[j]; g.p[j] = t; }
    g.suiv = 0;
}
static int evalue(const int *h)
{
    int n[14] = {0}, c = 1, d = 0, q = 0, t = 0, p = 0, hp = 0, suite = 0;
    for (int i = 0; i < 5; i++) { n[h[i] % 13]++; c &= h[i] / 13 == h[0] / 13; }
    n[13] = n[0];
    for (int r = 0; r < 13; r++) { q |= n[r] == 4; t |= n[r] == 3; if (n[r] == 2) { p++; hp |= r == 0 || r >= 10; } }
    for (int r = 0; r < 10; r++) { int k = 0; while (k < 5 && n[r + k] == 1) k++; if (k == 5) { suite = 1; d = r; } }
    return q ? 7 : t && p ? 6 : suite && c ? (d == 9 ? 9 : 8) : c ? 5 : suite ? 4 : t ? 3 : p == 2 ? 2 : p && hp ? 1 : 0;
}
static const unsigned gains[10] = {0, 1, 2, 3, 5, 7, 10, 40, 100, 500};
static void debute(unsigned x) { memset(&g, 0, sizeof g); g.x = x ? x : 0xACE1; g.credit = 20; g.prec = 1; g.cartd = DOS; for (int i = 0; i < 5; i++) g.main[i] = DOS; }
static void joue(int c)
{
    switch (g.etat) {
    case MISE:
        if (c == 'M' && g.credit && g.enjeu < 10) g.credit--, g.enjeu++;
        if (c == 'C') g.credit += (unsigned)g.enjeu, g.enjeu = 0;
        if (c == 'D') {
            if (!g.enjeu) { g.enjeu = (unsigned)g.prec > g.credit ? (int)g.credit : g.prec; g.credit -= (unsigned)g.enjeu; }
            if (!g.enjeu) return;
            g.prec = g.enjeu;
            melange();
            for (int i = 0; i < 5; i++) g.main[i] = g.p[g.suiv++], g.garde[i] = 1;
            g.etat = ECART;
        }
        break;
    case ECART:
        if (c >= '1' && c <= '5') g.garde[c - '1'] ^= 1;
        if (c == 'D') {
            for (int i = 0; i < 5; i++) if (!g.garde[i]) g.main[i] = g.p[g.suiv++];
            g.result = evalue(g.main);
            g.gain = gains[g.result] * (unsigned)g.enjeu;
            g.cartd = DOS; g.perdu = 0;
            g.etat = g.gain ? GAGNE : ABATTU;
        }
        break;
    case GAGNE:
        if (c == 'Q') { g.credit += g.gain; if (g.credit > 65535) g.credit = 65535; g.etat = ABATTU; }
        if (c == 'D' && g.gain <= 30000 && g.suiv < 52) g.cartd = DOS, g.etat = DOUBLE;
        break;
    case DOUBLE:
        if (c == 'R' || c == 'N' || c == 'B') {
            g.cartd = g.p[g.suiv++];
            int rouge = g.cartd / 13 == 1 || g.cartd / 13 == 2;
            if (rouge == (c == 'R')) g.gain *= 2, g.etat = GAGNE;
            else g.gain = 0, g.perdu = 1, g.etat = ABATTU;
        }
        break;
    case ABATTU:
        if (c == ' ') {
            g.enjeu = 0; g.gain = 0; g.perdu = 0; g.cartd = DOS;
            g.etat = g.credit ? MISE : LESSIVE;
            for (int i = 0; i < 5; i++) g.main[i] = DOS;
        }
        break;
    }
}
static bool pareil(void)
{
    bool ok = o2("credit") == (int)g.credit && o2("gain") == (int)g.gain && o("enjeu") == g.enjeu && o("etat") == g.etat && o("cartd") == g.cartd && !o("perdu") == !g.perdu && o2("hasard") == (int)g.x;
    for (int i = 0; i < 5; i++) ok &= m->ram[S("main") + (unsigned)i] == g.main[i] && (g.etat != ECART || m->ram[S("garde") + (unsigned)i] == g.garde[i]);
    return ok;
}

/* ---------- écran ---------- */
/* points faux de la carte c, coin haut gauche en x, y */
static int fausse(int c, int x, int y)
{
    static const char l[] = ".#RBJCVx";
    static const int k[] = {0, 7, 3, 6, 1, 4, 5, TABLE};
    int n = 0;
    for (int j = 0; j < 88; j++) for (int i = 0; i < 48; i++) n += point(x + i, y - j) != k[strchr(l, dessin[c][j][i]) - l];
    return n;
}
/* les cinq cartes attendues sont à l'écran, et rien ne déborde entre elles */
static int cartes_fausses(void)
{
    int n = 0;
    bool pari = g.etat == DOUBLE || (g.cartd != DOS && g.etat != MISE) || g.perdu;
    for (int i = 0; i < 5; i++) {
        n += fausse(pari ? i == 2 ? g.cartd : DOS : g.main[i], 2 + 51 * i, 158);
        for (int y = 71; y <= 158; y++) for (int x = 50; x < 53; x++) n += point(x + 51 * i, y) != TABLE;
    }
    return n;
}
static int compte(int x0, int x1, int y0, int y1, int c) { int n = 0; for (int y = y0; y <= y1; y++) for (int x = x0; x <= x1; x++) n += point(x, y) == c; return n; }

static void demarre(const char *cart)
{
    squale_reset(m);
    CHECK(squale_load_cart(m, cart));
    images(100);
    calme();
}
static void lit_cartes(const char *nom)
{
    char l[200];
    int n = -1, y = 0;
    FILE *f = fopen(nom, "r");
    if (!f) { perror(nom); exit(1); }
    while (fgets(l, sizeof l, f)) {
        if (*l == ';') continue;
        if (!strncmp(l, "carte", 5)) { n++; y = 0; continue; }
        if (n >= 0 && n < 53 && y < 88) { memcpy(dessin[n][y], l, 48); y++; }
    }
    fclose(f);
    CHECK_EQ(n, 52); CHECK_EQ(y, 88);
}

/* une carte se lit : autant de signes que son rang, et la même tête en bas */
static int tache(char v[88][48], int x, int y) { if (x < 10 || x > 37 || y < 1 || y > 86 || !v[y][x]) return 0; v[y][x] = 0; int n = 1; for (int j = -1; j < 2; j++) for (int i = -1; i < 2; i++) n += tache(v, x + i, y + j); return n; }
static void lisibles(void)
{
    for (int c = 0; c <= DOS; c++) {
        int r = c % 13, k = 0, faux = 0;
        for (int y = 0; y < 88; y++) for (int x = 0; x < 48; x++) faux += dessin[c][y][x] != dessin[c][87 - y][47 - x];
        if (c == DOS || r > 9) CHECK_EQ(faux, 0);
        if (c == DOS || r > 9) continue;
        char v[88][48];
        for (int y = 0; y < 88; y++) for (int x = 0; x < 48; x++) v[y][x] = dessin[c][y][x] != '.';
        for (int y = 1; y < 87; y++) for (int x = 10; x < 38; x++) k += tache(v, x, y) > 0;
        CHECK_EQ(k, r + 1);
    }
    for (int r = 0; r < 13; r++) CHECK(memcmp(dessin[r], dessin[39 + r], sizeof dessin[r]) && memcmp(dessin[13 + r], dessin[26 + r], sizeof dessin[r]));
}
static void moteur(bool tout)
{
    for (int k = 0; k < 40; k++) {                          /* hasard et mélange */
        debute((unsigned)(k * 1637 & 0xFFFF));
        appelle("nouveau", k * 1637 >> 8 & 255, k * 1637 & 255, NULL);
        CHECK(pareil());
        appelle("melange", 0, 0, NULL); melange();
        for (int i = 0; i < 52; i++) CHECK_EQ(m->ram[S("paquet") + (unsigned)i], g.p[i]);
        CHECK_EQ(o2("hasard"), g.x);
    }
    int h[5], n = 0, faux = 0, vus[10] = {0};
    long pire = 0, t;
    for (h[0] = 0; h[0] < 52; h[0]++) for (h[1] = h[0] + 1; h[1] < 52; h[1]++) for (h[2] = h[1] + 1; h[2] < 52; h[2]++)
        for (h[3] = h[2] + 1; h[3] < 52; h[3]++) for (h[4] = h[3] + 1; h[4] < 52; h[4]++) {
            int e = evalue(h);
            if (!tout && n++ % 41 && e < 8) continue;
            for (int i = 0; i < 5; i++) m->ram[S("main") + (unsigned)((i * 2 + n) % 5)] = (uint8_t)h[i];   /* dans le désordre */
            faux += appelle("evalue", 0, 0, &t) != e;
            vus[e]++;
            if (t > pire) pire = t;
        }
    CHECK_EQ(faux, 0);
    CHECK_EQ(vus[9], 4); CHECK_EQ(vus[8], 36);
    if (tout) { static const int c[10] = {2062860, 337920, 123552, 54912, 10200, 5108, 3744, 624, 36, 4}; for (int i = 0; i < 10; i++) CHECK_EQ(vus[i], c[i]); }
    for (int i = 0; i < 10; i++) CHECK(vus[i]);
    CHECK(pire < 3000);
}
static void toutes_cartes(void)
{
    long pire = 0, t;
    for (int c = 0; c <= DOS; c++) {
        appelle("vide", 0, 0, NULL);
        met("px", 100); met("py", 200);
        appelle("carte", c, 0, &t);
        while (!ef_ready(&m->gdp)) squale_step(m);
        CHECK_EQ(fausse(c, 100, 200), 0);
        CHECK_EQ(compte(0, 255, 0, 255, TABLE) - compte(100, 147, 113, 200, TABLE), 65536 - 48 * 88);
        if (t > pire) pire = t;
    }
    CHECK(pire < 12 * FRAME_CYCLES);
    if (dossier) printf("  carte la plus longue : %ld cycles\n", pire);
}

/* une partie au clavier, au hasard, comparée au modèle ; rend le nombre de touches */
static int partie(unsigned graine, int n, bool ecran)
{
    static const char t[] = "MMCDDDDD12345QQRRNB H";
    int k = 0, pire = 0;
    for (; k < n && g.etat != LESSIVE; k++) {
        graine = graine * 1103515245u + 12345u;
        int c = t[(graine >> 16) % (sizeof t - 1)];
        if (c == 'H' || (c == 'Q' && g.etat == MISE)) continue;             /* aide et sortie essayées ailleurs */
        int d = touche(c);
        joue(c);
        if (g.etat == GAGNE && c == 'D' && g.cartd == DOS) d = 0;            /* la ligne gagnante clignote trois secondes */
        if (d > pire) pire = d;
        CHECK(pareil());
        if (ecran) CHECK_EQ(cartes_fausses(), 0);
        if (failures) { printf("  touche %d, %c, état %d\n", k, c, g.etat); return k; }
    }
    CHECK(pire < 75);
    if (dossier) printf("  %d touches, au plus %d images pour une touche\n", k, pire);
    return k;
}

/* ---------- cassette, disquette qui démarre seule, commande de SQDOS : test_poker SUPPORTS JEU SYMBOLES CARTES.bin CASSETTE DISQUETTE DISQUETTE_SQDOS ---------- */
static uint8_t jeu[0x3000], donnees[0x8000];
static size_t lit(const char *nom, uint8_t *p, size_t n) { FILE *f = fopen(nom, "rb"); if (!f) { perror(nom); exit(1); } n = fread(p, 1, n, f); fclose(f); return n; }
static void symboles(const char *nom)
{
    FILE *f = fopen(nom, "r");
    if (!f) { perror(nom); exit(1); }
    while (ns < 2048 && fscanf(f, "%31s %x", s[ns].nom, &s[ns].v) == 2) ns++;
    fclose(f);
}
static void support(const char *nom, const char *rom, const char *bande, const char *disque, bool dos, const char *texte, size_t nj, size_t nd)
{
    int avant = failures, i = 0;
    m = calloc(1, sizeof *m);
    if (!m) exit(1);
    squale_init(m);
    if (rom) CHECK(squale_load_rom(m, rom)); else squale_open_rom(m);
    if (bande) CHECK(squale_load_tape(m, bande));
    if (disque) CHECK(squale_load_disk(m, 0, disque));
    squale_reset(m);
    images(1000);
    if (dos) { CHECK(squale_type(m, "\n")); for (int k = 0; k < 400; k++) { type_tick(m); images(1); } }
    if (texte) CHECK(squale_type(m, texte));
    for (; i < 20000 && (memcmp(m->ram + 0xC100, jeu, nj) || memcmp(m->ram + 0x4000, donnees, nd)); i++) { type_tick(m); images(1); }
    CHECK(i < 20000);
    images(100); calme();
    CHECK_EQ(fausse(9, 184, 190), 6);
    touche(' '); CHECK_EQ(o2("credit"), 20);
    touche('M'); touche('D'); CHECK_EQ(o("etat"), ECART); CHECK_EQ(o2("credit"), 19);
    for (int k = 0; k < 5; k++) CHECK_EQ(fausse(m->ram[S("main") + (unsigned)k], 2 + 51 * k, 158), 0);
    if (failures > avant) printf("  %s, moniteur %s : %d images, PC %04X\n", nom, rom ? "d'origine" : "libre", i, m->cpu.pc);
    squale_free(m);
    free(m);
}
static int supports(char **a)
{
    size_t nj = lit(a[0], jeu, sizeof jeu), nd = lit(a[2], donnees, sizeof donnees);
    symboles(a[1]);
    CHECK(nj > 4000 && nd > 20000);
    const char *origine = PHOSQUALE "/roms/sqmon_2r1.bin";             /* SQDOS ne démarre pas encore avec lui */
    FILE *f = fopen(origine, "rb");
    if (f) fclose(f);
    for (int k = 0; k < (f ? 2 : 1); k++) {
        const char *rom = k ? origine : NULL;
        support("cassette", rom, a[3], NULL, false, "e", nj, nd);
        support("disquette", rom, NULL, a[4], false, NULL, nj, nd);
        if (!rom) support("SQDOS", rom, NULL, a[5], true, "POKER\n", nj, nd);
    }
    return done("Poker en cassette et en disquette");
}

int main(int argc, char **argv)
{
    if (argc < 4) return 2;
    if (!strcmp(argv[1], "SUPPORTS")) { lit_cartes("cartes/cartes.txt"); return argc == 8 ? supports(argv + 2) : 2; }
    bool tout = argc > 4 && !strcmp(argv[4], "TOUT");
    if (argc > 4 && !tout) dossier = argv[4];
    symboles(argv[2]);
    lit_cartes(argv[3]);
    m = calloc(1, sizeof *m);
    if (!m) return 1;
    squale_init(m);
    squale_open_rom(m);

    /* présentation : l'éventail, les deux langues, l'aide */
    demarre(argv[1]);
    capture("titre");
    static const int ev[5] = {0, 25, 37, 49, 9};
    CHECK_EQ(fausse(ev[4], 184, 190), 6);                   /* posée sur sa voisine : pas de coins verts à gauche */
    for (int i = 0; i < 5; i++) for (int y = 105; y < 189; y++) CHECK_EQ(point(24 + 40 * i, y), 7);   /* un bord noir entre les cartes */
    for (int i = 0; i < 4; i++) { int n = 0; for (int y = 105; y < 189; y++) for (int x = 2; x < 38; x++) n += point(24 + 40 * i + x, y) == TABLE; CHECK_EQ(n, 0); }
    CHECK(compte(0, 255, 203, 255, 1) > 800);
    int fr = compte(0, 255, 0, 100, 0);
    touche('E'); capture("titre_en"); CHECK_EQ(o("langue"), 2); CHECK(compte(0, 255, 0, 100, 0) != fr);
    touche('F'); CHECK_EQ(o("langue"), 0); CHECK_EQ(compte(0, 255, 0, 100, 0), fr);
    for (int l = 0; l < 2; l++) {
        touche(l ? 'E' : 'F'); touche('H');
        for (int p = 0; p < 5; p++) {
            char n[20];
            snprintf(n, sizeof n, "aide%d%s", p + 1, l ? "_en" : "");
            capture(n);
            CHECK_EQ(o("page"), p);
            CHECK(compte(0, 255, 236, 252, 1) > 100);
            CHECK_EQ(compte(0, 3, 0, 255, TABLE), 1024);     /* rien ne déborde */
            CHECK_EQ(compte(255, 255, 0, 255, TABLE), 256);
            if (p == 1) CHECK_EQ(fausse(38, 22, 160) + fausse(9, 144, 160), 0);
            if (p == 2) CHECK_EQ(fausse(DOS, 60, 152) + fausse(33, 148, 152), 0);
            touche(' ');
        }
        CHECK(compte(0, 255, 203, 255, 1) > 800);           /* de retour à la présentation */
    }
    touche('F'); touche('H'); touche(' '); touche('P'); CHECK_EQ(o("page"), 0); touche('Q');

    /* une partie : la graine vient du temps passé, on en impose une */
    touche(' ');
    capture("mise");
    CHECK_EQ(o("etat"), MISE); CHECK_EQ(o2("credit"), 20);
    CHECK(o2("graine") != 0);
    debute(42); met2("hasard", 42);
    CHECK(pareil()); CHECK_EQ(cartes_fausses(), 0);
    touche('H'); touche('Q'); CHECK_EQ(cartes_fausses(), 0); CHECK(pareil());
    for (const char *t = "MMMCMMD25"; *t; t++) { touche(*t); joue(*t); CHECK(pareil()); }
    capture("ecart"); CHECK_EQ(cartes_fausses(), 0);
    CHECK(compte(53, 100, 58, 66, 3) > 40); CHECK_EQ(compte(2, 49, 58, 66, 3), 0);
    touche('D'); joue('D'); CHECK(pareil()); capture("abattu");
    int k = 0;
    for (unsigned x = 1; x < 12 && k < 500; x++) {
        if (g.etat == LESSIVE || x > 1) { demarre(argv[1]); touche(' '); debute(x * 977); met2("hasard", (int)(x * 977)); }
        k += partie(x, 120, true);
        if (failures) break;
    }

    /* carré d'as servi : fanfare, ligne qui clignote, une touche l'arrête et compte ; quitte ou double gagné puis perdu */
    demarre(argv[1]); touche(' '); debute(7); met2("hasard", 7);
    touche('M'); joue('M'); touche('D'); joue('D');
    for (int i = 0; i < 5; i++) { static const int h[5] = {0, 13, 26, 39, 12}; g.main[i] = h[i]; m->ram[S("main") + (unsigned)i] = (uint8_t)h[i]; }
    g.p[5] = m->ram[S("paquet") + 5] = 14; g.p[6] = m->ram[S("paquet") + 6] = 40; g.p[7] = m->ram[S("paquet") + 7] = 1;
    key_set(m, 6, 3, true); images(3); key_set(m, 6, 3, false); joue('D');
    int allume = 0, eteint = 0;
    for (int i = 0; i < 90; i++) { images(1); int n = compte(128, 255, 192, 200, 1); if (n > 700) { if (!allume) capture("gagne"); allume++; } else eteint++; }
    CHECK(allume > 20); CHECK(eteint > 10);
    CHECK_EQ(o2("gain"), 40); CHECK(pareil());
    touche('D'); joue('D'); CHECK(pareil()); CHECK_EQ(cartes_fausses(), 0); capture("double");
    CHECK(compte(128, 255, 192, 200, 1) < 100);             /* la ligne est éteinte */
    touche('R'); joue('R'); CHECK(pareil()); CHECK_EQ(o2("gain"), 80); CHECK_EQ(cartes_fausses(), 0); capture("bravo");
    touche('D'); joue('D'); touche('N'); joue('N'); CHECK(pareil()); CHECK_EQ(o2("gain"), 160);
    touche('D'); joue('D'); touche('R'); joue('R'); CHECK(pareil()); CHECK_EQ(o("etat"), ABATTU); capture("perdu");
    CHECK_EQ(cartes_fausses(), 0);
    touche(' '); joue(' '); CHECK(pareil());
    /* une touche frappée pendant que les cartes se retournent n'est pas perdue */
    debute(99); met2("hasard", 99); met("etat", MISE); met2("credit", 20); met("mise_p", 1); met("enjeu", 0); met2("gain", 0);
    key_set(m, 6, 3, true); images(4); key_set(m, 6, 3, false); images(8);
    CHECK_EQ(o("etat"), ECART);
    key_set(m, 3, 2, true); images(4); key_set(m, 3, 2, false); calme();
    joue('D'); joue('2'); CHECK(pareil()); CHECK_EQ(m->ram[S("garde") + 1], 0);
    /* bornes : plus de pari au-delà de 30 000, ni paquet fini ; crédit plafonné ; dernier crédit perdu */
    met("etat", GAGNE); met2("gain", 30001); touche('D'); CHECK_EQ(o("etat"), GAGNE);
    met2("gain", 30000); met("suiv", 52); touche('D'); CHECK_EQ(o("etat"), GAGNE);
    met("suiv", 51); touche('D'); CHECK_EQ(o("etat"), DOUBLE);
    met("etat", GAGNE); met2("gain", 60000); met2("credit", 60000); touche('Q'); CHECK_EQ(o2("credit"), 65535); capture("riche");
    met2("credit", 0); touche(' '); CHECK_EQ(o("etat"), LESSIVE); capture("lessive");
    touche('D'); CHECK_EQ(o("etat"), LESSIVE);
    touche('Q'); CHECK(compte(0, 255, 203, 255, 1) > 800);
    /* Échap rend la main au moniteur, sans laisser la touche */
    key_set(m, 2, 1, true); images(30); CHECK(m->cpu.pc < 0xF000);
    key_set(m, 2, 1, false); images(60); CHECK(m->cpu.pc >= 0xF000 || m->cpu.pc < 0xC100);

    lisibles();
    toutes_cartes();
    moteur(tout);
    squale_free(m);
    free(m);
    return done("Poker sur cartouche");
}
