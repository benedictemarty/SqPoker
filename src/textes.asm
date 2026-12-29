; SPDX-License-Identifier: EUPL-1.2
; Textes du poker, français et anglais. Sans accents : l'EF9365 n'en a pas. 42 caractères par ligne au plus.
tpoker  FCC "POKER",0
tsquale FCC "SQUALE",0
tblanc  FCC " ",0
tplus   FCC "  +",0
tsur5   FCC "/5",0
t20     FCC " 20",0
t0      FCC " 0",0
t1      FCC "1",0
t2      FCC "2",0
; ce que rapporte chaque combinaison, quatre octets chacune
payes   FCC "  0",0
        FCC "  1",0
        FCC "  2",0
        FCC "  3",0
        FCC "  5",0
        FCC "  7",0
        FCC " 10",0
        FCC " 40",0
        FCC "100",0
        FCC "500",0

; textes courts : numéros, puis adresses, français et anglais
T_CREDIT EQU 0
T_ENJEU  EQU 1
T_MISER  EQU 2
T_ECART  EQU 3
T_SUITE  EQU 4
T_FIN    EQU 5
T_GARDE  EQU 6
T_CHANGE EQU 7
T_QUIT   EQU 8
T_CHOIX  EQU 9
T_DEVINE EQU 10
T_GAIN   EQU 11
T_BRAVO  EQU 12
T_PERDU  EQU 13
T_AIDE   EQU 14
T_PIED   EQU 15
T_PIEDF  EQU 16
textes
        FDB f0,e0
        FDB f1,e1
        FDB f2,e2
        FDB f3,e3
        FDB f4,e4
        FDB f5,e5
        FDB f6,e6
        FDB f7,e7
        FDB f8,e8
        FDB f9,e9
        FDB f10,e10
        FDB f11,e11
        FDB f12,e12
        FDB f13,e13
        FDB f14,e14
        FDB f15,e15
        FDB f16,e16
noms
        FDB nf0,ne0
        FDB nf1,ne1
        FDB nf2,ne2
        FDB nf3,ne3
        FDB nf4,ne4
        FDB nf5,ne5
        FDB nf6,ne6
        FDB nf7,ne7
        FDB nf8,ne8
        FDB nf9,ne9
f0      FCC "CREDIT",0
e0      FCC "CREDIT",0
f1      FCC "ENJEU",0
e1      FCC "BET",0
f2      FCC "M MISER  C ANNULER  D DONNER",0
e2      FCC "M BET  C CANCEL  D DEAL",0
f3      FCC "1-5 GARDER/CHANGER   D TIRER",0
e3      FCC "1-5 HOLD/DISCARD   D DRAW",0
f4      FCC "ESPACE : MANCHE SUIVANTE",0
e4      FCC "SPACE : NEXT HAND",0
f5      FCC "VOUS ETES LESSIVE.",0
e5      FCC "YOU ARE BROKE.",0
f6      FCC "GARDE",0
e6      FCC "HOLD",0
f7      FCC "CHANGE",0
e7      FCC "DRAW",0
f8      FCC "Q QUITTER",0
e8      FCC "Q QUIT",0
f9      FCC "Q : ENCAISSER   D : DOUBLER",0
e9      FCC "Q : COLLECT   D : DOUBLE",0
f10     FCC "R : ROUGE   N : NOIR",0
e10     FCC "R : RED   B : BLACK",0
f11     FCC "GAIN",0
e11     FCC "WIN",0
f12     FCC "GAGNE ! GAIN DOUBLE",0
e12     FCC "RIGHT! WIN DOUBLED",0
f13     FCC "PERDU...",0
e13     FCC "LOST...",0
f14     FCC "H : AIDE",0
e14     FCC "H : HELP",0
f15     FCC "ESPACE SUITE   P PRECEDENT   Q RETOUR",0
e15     FCC "SPACE NEXT   P PREVIOUS   Q BACK",0
f16     FCC "ESPACE : RETOUR",0
e16     FCC "SPACE : BACK",0
nf0     FCC "RIEN",0
ne0     FCC "NOTHING",0
nf1     FCC "PAIRE HABILLEE",0
ne1     FCC "JACKS OR BETTER",0
nf2     FCC "DOUBLE PAIRE",0
ne2     FCC "TWO PAIR",0
nf3     FCC "BRELAN",0
ne3     FCC "THREE OF A KIND",0
nf4     FCC "SUITE",0
ne4     FCC "STRAIGHT",0
nf5     FCC "COULEUR",0
ne5     FCC "FLUSH",0
nf6     FCC "FULL",0
ne6     FCC "FULL HOUSE",0
nf7     FCC "CARRE",0
ne7     FCC "FOUR OF A KIND",0
nf8     FCC "QUINTE FLUSH",0
ne8     FCC "STRAIGHT FLUSH",0
nf9     FCC "FLUSH ROYALE",0
ne9     FCC "ROYAL FLUSH",0

; présentation : y, couleur, texte ; 0 termine
ptitre  FDB titre_f,titre_e
titre_f
        FCB 88,BLANC
        FCC "Base sur le video-poker",0
        FCB 77,BLANC
        FCC "de la societe ASN (Oric 1)",0
        FCB 62,BLANC
        FCC "Programmation Benedicte MARTY",0
        FCB 42,JAUNE
        FCC "F : FRANCAIS    E : ENGLISH",0
        FCB 30,JAUNE
        FCC "H : AIDE    ECHAP : QUITTER",0
        FCB 12,JAUNE
        FCC "ESPACE : JOUER",0
        FCB 0
titre_e
        FCB 88,BLANC
        FCC "Based on the ASN video poker",0
        FCB 77,BLANC
        FCC "(Oric 1)",0
        FCB 62,BLANC
        FCC "Programming Benedicte MARTY",0
        FCB 42,JAUNE
        FCC "F : FRANCAIS    E : ENGLISH",0
        FCB 30,JAUNE
        FCC "H : HELP    ESC : QUIT",0
        FCB 12,JAUNE
        FCC "SPACE : PLAY",0
        FCB 0

; aide : titre, lignes ; $FF termine
paide
        FDB hf0,he0
        FDB hf1,he1
        FDB hf2,he2
        FDB hf3,he3
        FDB hf4,he4
hf0
        FCC "COMMENT JOUER",0
        FCC "Vous jouez seul contre la machine, avec",0
        FCC "20 credits. Une manche a trois temps :",0
        FCB 0
        FCC "1. la mise : M ajoute 1 credit a l'enjeu",0
        FCC "(10 maxi), C annule, D donne les cartes.",0
        FCC "Sans mise, D reprend la precedente.",0
        FCC "2. l'ecart : changez de 0 a 5 cartes.",0
        FCC "3. l'abattage : la main est payee selon la",0
        FCC "table des gains, puis quitte ou double.",0
        FCB 0
        FCC "La partie s'arrete au credit zero.",0
        FCB $FF
he0
        FCC "HOW TO PLAY",0
        FCC "You play alone against the machine, with",0
        FCC "20 credits. A hand has three steps:",0
        FCB 0
        FCC "1. the bet: M adds 1 credit to the bet",0
        FCC "(10 max), C cancels, D deals the cards.",0
        FCC "With no bet, D repeats the previous one.",0
        FCC "2. the draw: change 0 to 5 cards.",0
        FCC "3. the showdown: the hand is paid from the",0
        FCC "payout table, then double or nothing.",0
        FCB 0
        FCC "The game ends when credit reaches zero.",0
        FCB $FF
hf1
        FCC "L'ECART",0
        FCC "Apres la donne, chaque carte porte GARDE.",0
        FCC "Les touches 1 a 5 basculent entre GARDE",0
        FCC "(conservee) et CHANGE (remplacee).",0
        FCC "D tire les cartes et compte la main.",0
        FCB $FF
he1
        FCC "THE DRAW",0
        FCC "After the deal, every card is marked HOLD.",0
        FCC "Keys 1 to 5 toggle between HOLD (kept)",0
        FCC "and DRAW (replaced).",0
        FCC "D draws the cards and pays the hand.",0
        FCB $FF
hf2
        FCC "QUITTE OU DOUBLE",0
        FCC "Apres un gain, Q encaisse, D propose le",0
        FCC "pari : devinez la couleur de la carte",0
        FCC "suivante, R (rouge) ou N (noir). Juste :",0
        FCC "le gain double, et on peut recommencer.",0
        FCC "Faux : le gain est perdu.",0
        FCB $FF
he2
        FCC "DOUBLE OR NOTHING",0
        FCC "After a win, Q collects, D offers the bet:",0
        FCC "guess the colour of the next card,",0
        FCC "R (red) or B (black). Right: the win",0
        FCC "doubles, and you may go again.",0
        FCC "Wrong: the win is lost.",0
        FCB $FF
hf3
        FCC "LES GAINS",0
        FCC "Le gain : multiplicateur x enjeu.",0
        FCB 0
        FCC "PAIRE HABILLEE  paire V, D, R ou A      1",0
        FCC "DOUBLE PAIRE    deux paires             2",0
        FCC "BRELAN          trois de meme valeur    3",0
        FCC "SUITE           cinq qui se suivent     5",0
        FCC "COULEUR         cinq de meme couleur    7",0
        FCC "FULL            brelan et paire        10",0
        FCC "CARRE           quatre de meme valeur  40",0
        FCC "QUINTE FLUSH    suite, meme couleur   100",0
        FCC "FLUSH ROYALE    10 V D R A, couleur   500",0
        FCB $FF
he3
        FCC "THE PAYOUTS",0
        FCC "The win: multiplier x bet.",0
        FCB 0
        FCC "JACKS OR BETTER pair of J, Q, K or A    1",0
        FCC "TWO PAIR        two pairs               2",0
        FCC "THREE OF A KIND three of the same rank  3",0
        FCC "STRAIGHT        five in sequence        5",0
        FCC "FLUSH           five of the same suit   7",0
        FCC "FULL HOUSE      three and a pair       10",0
        FCC "FOUR OF A KIND  four of the same rank  40",0
        FCC "STRAIGHT FLUSH  straight in one suit  100",0
        FCC "ROYAL FLUSH     10 J Q K A, one suit  500",0
        FCB $FF
hf4
        FCC "CREDITS",0
        FCC "JEU",0
        FCC "  Programmation Benedicte MARTY, 2026,",0
        FCC "  d'apres le video-poker d'ASN Diffusion",0
        FCC "  pour Oric 1 (1983). Licence EUPL-1.2.",0
        FCB 0
        FCC "MACHINE",0
        FCC "  Apollo 7 Squale : 6809, EF9365,",0
        FCC "  256 x 256 points, 16 couleurs.",0
        FCB 0
        FCC "CARTES",0
        FCC "  Dessinees point par point",0
        FCC "  pour le Squale.",0
        FCB 0
        FCC "D'apres Poker pour Neo6502.",0
        FCB $FF
he4
        FCC "CREDITS",0
        FCC "GAME",0
        FCC "  Programming Benedicte MARTY, 2026,",0
        FCC "  after the ASN Diffusion video poker",0
        FCC "  for the Oric 1 (1983). EUPL-1.2 licence.",0
        FCB 0
        FCC "MACHINE",0
        FCC "  Apollo 7 Squale: 6809, EF9365,",0
        FCC "  256 x 256 dots, 16 colours.",0
        FCB 0
        FCC "CARDS",0
        FCC "  Drawn dot by dot",0
        FCC "  for the Squale.",0
        FCB 0
        FCC "Based on Poker for the Neo6502.",0
        FCB $FF
