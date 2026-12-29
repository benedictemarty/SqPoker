; SPDX-License-Identifier: EUPL-1.2
; Poker pour le Squale : vidéo-poker à un joueur, d'après Poker pour Neo6502 de Bénédicte Marty, lui-même d'après celui d'ASN Diffusion pour Oric 1 (1983).
; Même moteur que l'original : même hasard à graine égale, même mélange, mêmes gains. Cartes redessinées pour le Squale, voir cartes.txt.

        INCLUDE "../build/cartes.inc"
EF      EQU $F000               ; EF9365 : état et commande
CTRL1   EQU $F001
CTRL2   EQU $F002
CSIZE   EQU $F003
DELTAX  EQU $F005
DELTAY  EQU $F007
XH      EQU $F008
XL      EQU $F009
YH      EQU $F00A
YL      EQU $F00B
REG1    EQU $F010
CLAVA   EQU $F044               ; clavier : lignes
CLAVAC  EQU $F045
CLAVB   EQU $F046               ; rangées
CLAVBC  EQU $F047
CARTE   EQU $F048               ; cartouche : octet suivant
CARTEC  EQU $F049
AYREG   EQU $F060
AYVAL   EQU $F061
MONIT   EQU $F100

; couleurs pour REG1, voyant Lock éteint
BLANC   EQU $40
JAUNE   EQU $41
ROUGE   EQU $43
CYAN    EQU $44
VERT    EQU $45
BLEU    EQU $46
NOIR    EQU $47
TABLE   EQU $4D                 ; vert sombre

; états d'une manche
MISE    EQU 0
ECART   EQU 1
GAGNE   EQU 2                   ; gain en attente
DOUBLE  EQU 3
ABATTU  EQU 4
LESSIVE EQU 5

DOS     EQU 52
HAUTC   EQU 158                 ; haut des cartes en main
YETIQ   EQU 58
Y1      EQU 42                  ; les trois lignes du bas
Y2      EQU 26
Y3      EQU 12

; ---------- variables, page 0 ----------
        ORG $0000
credit  RMB 2
gain    RMB 2
enjeu   RMB 1
mise_p  RMB 1                   ; mise de la manche précédente
result  RMB 1                   ; combinaison, 0 à 9
cartd   RMB 1                   ; carte du quitte ou double
perdu   RMB 1                   ; le dernier pari a fait perdre le gain
etat    RMB 1
main    RMB 5
garde   RMB 5
suiv    RMB 1                   ; prochaine carte du paquet
hasard  RMB 2
paquet  RMB 52
fin_m                           ; fin du moteur
compte  RMB 13                  ; cartes de chaque valeur, 2 à l'as
paires  RMB 1
brelan  RMB 1
haute   RMB 1                   ; valeur de la dernière paire
petite  RMB 1
grande  RMB 1
melee   RMB 1                   ; non nul : plusieurs couleurs
tmp     RMB 4
langue  RMB 1                   ; 0 français, 2 anglais
vues    RMB 5                   ; cartes à l'écran
cible   RMB 5                   ; cartes à montrer
change  RMB 5
coul    RMB 1
px      RMB 1                   ; coin haut gauche
py      RMB 1
xc      RMB 1
lignes  RMB 1
larg    RMB 1                   ; rectangle : largeur - 1
rang    RMB 1
pas     RMB 1
page    RMB 1
tprec   RMB 1                   ; touche tenue
attend  RMB 1                   ; touche déjà lue, pas encore servie
graine  RMB 2
retour  RMB 1                   ; bit de retour de trame, pour garder le rythme pendant les tracés
sadr    RMB 2                   ; son en cours
sduree  RMB 1
chif    RMB 6
eventail RMB 1                  ; non nul : carte posée sur sa voisine de gauche
fin_p0

; ---------- chargement : le moniteur n'a lu que 256 octets ----------
        ORG $C100
        ORCC #$50
        LDA #0
        TFR A,DP
        LDS #$BF00
        CLR CARTEC
        CLR CARTE
        LDA #$2C                ; une impulsion par lecture
        STA CARTEC
        LDA #$3C                ; compteur de la cartouche à zéro
        STA CLAVBC
        LDA #$34
        STA CLAVBC
        LDX #$C100
.copie  LDA CARTE
        STA ,X+
        CMPX #fin
        BNE .copie
        LDX #CARTES             ; les cartes suivent le programme dans la cartouche
.image  LDA CARTE
        STA ,X+
        CMPX #CARTEF
        BNE .image
        JMP debut
        SETDP 0

; entrée directe pour la cassette et la disquette
debut   ORCC #$50
        CLRA
        TFR A,DP
        LDS #$BF00
        LDX #0
.zero   CLR ,X+
        CMPX #fin_p0
        BNE .zero
        CLR CLAVAC              ; port A en sortie, port B en entrée
        LDA #$FF
        STA CLAVA
        STA tprec
        LDA #4
        STA CLAVAC
        LDA #$30
        STA CLAVBC
        CLR CLAVB
        LDA #$34
        STA CLAVBC
        JSR silence
        JSR attente
        LDA #3                  ; plume baissée, pas d'écran cyclique
        STA CTRL1
        CLR CTRL2
        CLR XH
        CLR YH
        CLR DELTAY

; ---------- présentation ----------
titre   LDS #$BF00
        JSR vide
        LDX #tpoker             ; le titre et son ombre
        LDD #41*256+203
        JSR place
        LDD #$64*256+NOIR
        JSR ecrisg
        LDX #tpoker
        LDD #38*256+206
        JSR place
        LDD #$64*256+JAUNE
        JSR ecrisg
        CLR rang
        LDA #24
        STA px
.carte  LDA #190
        STA py
        LDX #evente
        LDB rang
        STB eventail
        LDA B,X
        JSR carte
        LDA px
        ADDA #40
        STA px
        INC rang
        LDA rang
        CMPA #5
        BNE .carte
        CLR eventail
.textes LDD #0*256+100          ; de 0 à 99
        STD px
        LDD #255*256+100
        JSR rect
        LDX #ptitre
        LDB langue
        LDX B,X
.l      LDB ,X+                 ; y, couleur, texte ; 0 termine
        BEQ .lit
        LDA ,X+
        STA coul
        JSR centre
        BRA .l
.lit    JSR lire
        CMPA #'F
        BEQ .fr
        CMPA #'E
        BEQ .en
        CMPA #'H
        BEQ .aide
        CMPA #27
        LBEQ sortie
        CMPA #32
        BEQ partie
        CMPA #13
        BEQ partie
        BRA .lit
.fr     CLR langue
        BRA .textes
.en     LDA #2
        STA langue
        BRA .textes
.aide   JSR aide
        LBRA titre

; ---------- partie ----------
partie  LDD graine              ; l'instant où l'on commence fait le hasard
        JSR nouveau
        JSR dostous
        JSR dessine
boucle  JSR bas
        JSR lire
        TFR A,B
        LDA etat
        ASLA
        LDX #aiguille
        JSR [A,X]
        BRA boucle
aiguille FDB j_mise,j_ecart,j_gagne,j_double,j_abattu,j_fin

j_mise  CMPB #'Q
        LBEQ titre
        CMPB #'H
        BEQ .aide
        CMPB #'M
        BEQ .plus
        CMPB #'C
        LBEQ annule
        CMPB #'D
        BNE .r
        JSR donne
        BEQ .r
        LDX #s_donne
        JSR joue
        JSR bas
        JMP montre
.plus   JSR mise
        BEQ .non
        LDX #s_piece
        JMP joue
.non    LDX #s_refus
        JMP joue
.aide   JSR aide
        JMP dessine
.r      RTS

j_ecart CMPB #'D
        BEQ .tire
        SUBB #'1
        CMPB #5
        BHS .r
        PSHS B
        JSR bascule
        LDX #s_garde
        JSR joue
        PULS B
        JMP etiq
.r      RTS
.tire   JSR tire
        JSR bas
        JSR montre
        LDX #s_rien
        LDD gain
        BEQ .son
        LDX #s_gagne
        LDA result
        CMPA #7
        BLO .son
        LDX #s_fanfare
.son    JSR joue
        LDD gain
        BEQ .r
        JMP clignote

j_gagne CMPB #'Q
        BEQ .prend
        CMPB #'D
        BNE .r
        JSR quitte
        LDX #s_refus
        TSTA
        LBEQ joue
        LDX #s_double
        JSR joue
        JSR bas
        JMP montred
.prend  JSR encaisse
        LDX #s_piece
        JMP joue
.r      RTS

j_double CMPB #'R
        BEQ .rouge
        CMPB #'N
        BEQ .noir
        CMPB #'B
        BNE .r
.noir   CLRA
        BRA .pari
.rouge  LDA #1
.pari   JSR devine
        PSHS A
        JSR bas
        JSR montred
        LDX #s_perdu
        PULS A
        TSTA
        LBEQ joue
        LDX #s_bravo
        JMP joue
.r      RTS

j_abattu CMPB #32
        BNE .r
        JSR suivante
        JSR bas
        LDA etat
        CMPA #LESSIVE
        BNE .dos
        LDX #s_perdu
        JSR joue
.dos    JSR maindos
        JMP montre
.r      RTS

j_fin   CMPB #'Q
        LBEQ titre
        RTS

; retour au moniteur
sortie  JSR silence
.lache  JSR trame               ; que le moniteur ne voie pas la touche
        JSR touche
        LDA tprec
        CMPA #$FF
        BNE .lache
        JSR attente
        CLR REG1
        JMP MONIT

; ---------- moteur ----------
; nouvelle partie, graine D
nouveau CMPD #0
        BNE .g
        LDD #$ACE1
.g      STD hasard
        LDD #20
        STD credit
        LDD #0
        STD gain
        STA enjeu
        STA result
        STA perdu
        STA etat
        LDA #1
        STA mise_p
        LDA #DOS
        STA cartd
        LDX #garde
        LDB #5
.z      CLR ,X+
        DECB
        BNE .z
maindos LDX #main
        LDD #DOS*256+5
.d      STA ,X+
        DECB
        BNE .d
        RTS

; un crédit de plus dans l'enjeu ; Z si impossible
mise    LDX credit
        BEQ .non
        LDA enjeu
        CMPA #10
        BHS .non
        LEAX -1,X
        STX credit
        INC enjeu
        LDA #1
        RTS
.non    CLRA
        RTS

annule  CLRA
        LDB enjeu
        ADDD credit
        STD credit
        CLR enjeu
        RTS

; donne cinq cartes ; sans mise, reprend la précédente, bornée au crédit ; Z si impossible
donne   LDA enjeu
        BNE .mise
        CLRA
        LDB mise_p
        CMPD credit
        BLS .b
        LDD credit
.b      TSTB
        BEQ .r
        STB enjeu
        PSHS D
        LDD credit
        SUBD ,S++
        STD credit
.mise   LDA enjeu
        STA mise_p
        JSR melange
        LDX #main
        LDY #garde
        LDB #5
.c      JSR tirec
        STA ,X+
        LDA #1
        STA ,Y+
        DECB
        BNE .c
        STA etat                ; ECART
        TSTA
.r      RTS

; carte B, 0 à 4 : gardée ou changée
bascule LDX #garde
        ABX
        LDA ,X
        EORA #1
        STA ,X
        RTS

; remplace les cartes à changer et compte le gain
tire    LDX #main
        LDY #garde
        LDB #5
.c      TST ,Y+
        BNE .g
        JSR tirec
        STA ,X
.g      LEAX 1,X
        DECB
        BNE .c
        JSR evalue
        STA result
        ASLA
        LDX #gains
        LDX A,X
        LDA enjeu
        STA tmp
        LDD #0
        STX tmp+1
.m      ADDD tmp+1
        DEC tmp
        BNE .m
        STD gain
        LDA #DOS                ; carte du pari absente, rien de perdu
        STA cartd
        CLR perdu
        LDA #ABATTU
        LDX gain
        BEQ .e
        LDA #GAGNE
.e      STA etat
        RTS

encaisse LDD credit
        ADDD gain
        BCC .b
        LDD #$FFFF              ; au plus 65 535
.b      STD credit
        LDA #ABATTU
        STA etat
        RTS

; propose de doubler ; A = 0 si c'est impossible
quitte  LDD gain
        CMPD #30000
        BHI .non
        LDA suiv
        CMPA #52
        BHS .non
        LDA #DOS
        STA cartd
        LDA #DOUBLE
        STA etat
        RTS
.non    CLRA
        RTS

; pari, A = 1 rouge, 0 noir ; A = 1 si gagné
devine  STA tmp+3
        JSR tirec
        STA cartd
        CLRB
        CMPA #13
        BLO .c
        CMPA #39
        BHS .c
        INCB
.c      CMPB tmp+3
        BNE .non
        ASL gain+1
        ROL gain
        LDA #GAGNE
        STA etat
        LDA #1
        RTS
.non    CLRA
        CLRB
        STD gain
        INC perdu
        LDA #ABATTU
        STA etat
        CLRA
        RTS

suivante CLR enjeu
        CLR gain
        CLR gain+1
        CLR perdu
        LDA #DOS
        STA cartd
        CLR etat
        LDX credit
        BNE .r
        LDA #LESSIVE
        STA etat
.r      RTS

; carte suivante du paquet dans A ; garde B, X, Y
tirec   PSHS X
        LDX #paquet
        LDA suiv
        LDA A,X
        INC suiv
        PULS X,PC

; nombre au hasard : x ^= x << 7, x ^= x >> 9, x ^= x << 8
alea    LDD hasard
        LSRA
        RORB
        LDA #0                  ; garde la retenue
        RORA
        EORB hasard
        STB hasard
        EORA hasard+1
        STA hasard+1
        LDA hasard
        LSRA
        EORA hasard+1
        STA hasard+1
        EORA hasard
        STA hasard
        RTS

; paquet neuf, mélangé : de la dernière carte à la deuxième, échange avec une carte de rang au hasard, jusqu'à elle
melange LDX #paquet
        CLRA
.n      STA ,X+
        INCA
        CMPA #52
        BNE .n
        LDA #51
        STA tmp                 ; i
.i      BSR alea
        LDD hasard              ; reste de la division par i + 1
        STD tmp+1
        INC tmp
        CLRA
        LDB #16
.d      ASL tmp+2
        ROL tmp+1
        ROLA
        CMPA tmp
        BLO .p
        SUBA tmp
.p      DECB
        BNE .d
        DEC tmp
        LDX #paquet
        LEAY A,X
        LDB tmp
        ABX
        LDA ,X
        LDB ,Y
        STB ,X
        STA ,Y
        DEC tmp
        BNE .i
        CLR suiv
        RTS

; combinaison des cinq cartes de la main dans A, 0 à 9
evalue  LDX #compte
        LDB #19                 ; compte et les compteurs qui suivent
.z      CLR ,X+
        DECB
        BNE .z
        DEC petite              ; 255
        LDY #main
.c      LDA ,Y+
        CLRB
.s      CMPA #13
        BLO .v
        SUBA #13
        INCB
        BRA .s
.v      CMPY #main+1            ; toutes de la couleur de la première ?
        BNE .m
        STB tmp
.m      CMPB tmp
        BEQ .k
        INC melee
.k      DECA                    ; valeur : 2 vaut 0, l'as 12
        BPL .w
        LDA #12
.w      CMPA petite
        BHS .g
        STA petite
.g      CMPA grande
        BLS .h
        STA grande
.h      LDX #compte
        INC A,X
        CMPY #main+5
        BNE .c
        LDX #compte
        CLRB
.r      LDA ,X+
        CMPA #4
        BEQ .carre
        CMPA #3
        BNE .r2
        INC brelan
.r2     CMPA #2
        BNE .r3
        INC paires
        STB haute
.r3     INCB
        CMPB #13
        BNE .r
        LDA brelan
        BEQ .sans
        LDA #6                  ; full
        TST paires
        BNE .fini
        LDA #3                  ; un brelan n'est ni couleur ni suite
.fini   RTS
.carre  LDA #7
        RTS
.sans   LDA paires
        BEQ .suite
        CMPA #2
        BEQ .fini               ; double paire
        LDB haute
        CMPB #9                 ; valet au moins
        BHS .fini
        CLRA
        RTS
.suite  LDA grande
        SUBA petite
        CMPA #4
        BEQ .oui
        LDA compte+12           ; as, 2, 3, 4, 5
        ANDA compte
        ANDA compte+1
        ANDA compte+2
        ANDA compte+3
        BNE .oui
        TST melee
        BNE .rien
        LDA #5
        RTS
.rien   CLRA
        RTS
.oui    LDA #4
        TST melee
        BNE .fini
        LDA #8
        LDB petite
        CMPB #8                 ; 10, valet, dame, roi, as
        BNE .fini
        INCA
        RTS
gains   FDB 0,1,2,3,5,7,10,40,100,500

; ---------- table de jeu ----------
; toute la table, avec les cartes de « vues »
dessine JSR vide
        LDX #tpoker
        LDD #6*256+228
        JSR place
        LDD #$32*256+JAUNE
        JSR ecrisg
        LDX #tsquale
        LDD #6*256+214
        JSR place
        LDD #$11*256+BLANC
        JSR ecrisg
        LDA #1
        STA rang
.g      CLRB
        JSR gagnee
        INC rang
        LDA rang
        CMPA #10
        BNE .g
        CLR rang
.c      BSR lacarte
        INC rang
        LDA rang
        CMPA #5
        BNE .c
        RTS

; pose la carte « vues » du rang « rang »
lacarte BSR ici
        LDX #vues
        LDA rang
        LDA A,X
        JMP carte
; px, py de la carte « rang »
ici     LDA rang
        LDB #51
        MUL
        ADDB #2
        STB px
        LDA #HAUTC
        STA py
        RTS

; ligne « rang » de la table des gains, allumée si B n'est pas nul
gagnee  PSHS B
        LDA rang
        LDB #9
        MUL
        NEGB
        ADDB #255               ; y du bas du texte : 246, puis de 9 en 9
        STB tmp
        ADDB #8
        STB py
        LDA #127
        STA px
        LDA #9
        STA lignes
        LDB #TABLE
        TST ,S
        BEQ .f
        LDB #JAUNE
.f      LDA #128
        JSR rectc
        LDA #BLANC
        TST ,S
        BEQ .n
        LDA #NOIR
.n      STA coul
        LDA rang
        LDX #noms
        JSR texte
        LDA #131
        LDB tmp
        JSR ecris
        LDA #JAUNE
        TST ,S+
        BEQ .p
        LDA #NOIR
.p      STA coul
        LDX #payes
        LDA rang
        LDB #4
        MUL
        ABX
        LDA #236
        LDB tmp
        JMP ecris

; la ligne gagnante clignote trois secondes ; une touche l'arrête, et compte
clignote LDA attend
        BNE .r
        LDA result
        STA rang
        LDA #12
        STA pas
.p      LDB pas
        ANDB #1
        EORB #1
        BSR gagnee
        LDB #12
.t      PSHS B
        JSR trame
        JSR touche
        PULS B
        BNE .fin
        DECB
        BNE .t
        DEC pas
        BNE .p
.r      RTS
.fin    STA attend
        CLRB
        LBRA gagnee

; étiquette de la carte B
etiq    STB rang
        JSR ici
        LDA #YETIQ+8
        STA py
        LDA #9
        STA lignes
        LDA #BLANC
        STA coul
        CLR tmp                 ; numéro du texte
        LDB #TABLE
        LDA etat
        CMPA #ECART
        BNE .f
        LDA #T_GARDE
        STA tmp
        LDX #garde
        LDA rang
        TST A,X
        BNE .f
        LDA #T_CHANGE           ; sur un bandeau rouge
        STA tmp
        LDB #ROUGE
.f      LDA #47
        JSR rectc
        LDA tmp
        BEQ .r
        JSR tex
        JSR longueur
        LDA #3
        MUL
        NEGB
        ADDB #24
        ADDB px
        TFR B,A
        LDB #YETIQ
        JMP ecris
.r      RTS

; montre la main ; ou, au quitte ou double, des dos et la carte tirée au milieu
montre  LDX #main
        LDU #cible
        LDB #5
.c      LDA ,X+
        STA ,U+
        DECB
        BNE .c
        BRA retourne
montred LDX #cible
        LDD #DOS*256+5
.d      STA ,X+
        DECB
        BNE .d
        LDA cartd
        STA cible+2
; les cartes qui changent se referment ensemble, puis les nouvelles s'ouvrent
retourne LDX #cible
        LDB #5
        CLR tmp
.v      LDA ,X
        CMPA vues-cible,X
        BEQ .m
        STA vues-cible,X
        LDA #1
        STA tmp
        BRA .n
.m      CLRA
.n      STA change-cible,X
        LEAX 1,X
        DECB
        BNE .v
        TST tmp
        BEQ .et
        CLR pas
.f      CLR rang
.g      LDX #change
        LDA rang
        TST A,X
        BEQ .s
        JSR ici                 ; une bande en haut, une en bas
        LDA #HAUTC
        SUBA pas
        BSR bande
        LDA #HAUTC-76
        ADDA pas
        BSR bande
.s      INC rang
        LDA rang
        CMPA #5
        BNE .g
        JSR trame
        LDA pas
        ADDA #11
        STA pas
        CMPA #44
        BNE .f
        CLR rang
.p      LDX #change
        LDA rang
        TST A,X
        BEQ .q
        JSR lacarte
.q      INC rang
        LDA rang
        CMPA #5
        BNE .p
.et     CLRB
.e      PSHS B
        JSR etiq
        PULS B
        INCB
        CMPB #5
        BNE .e
        RTS
bande   STA py
        LDA #11
        STA lignes
        LDD #47*256+TABLE
        JMP rectc

dostous LDX #vues
        LDD #DOS*256+5
.d      STA ,X+
        DECB
        BNE .d
        RTS

; les trois lignes du bas, selon l'état
bas     CLR px
        LDA #54
        STA py
        LDA #55
        STA lignes
        LDD #255*256+TABLE
        JSR rectc
        LDA #JAUNE
        STA coul
        LDA #T_CREDIT
        JSR tex
        LDD #4*256+Y1
        JSR ecris
        JSR blanc1
        LDD credit
        JSR nombre
        LDA #T_ENJEU
        JSR tex
        LDD #100*256+Y1
        JSR ecris
        JSR blanc1
        CLRA
        LDB enjeu
        JSR nombre
        LDA etat
        ASLA
        LDX #bas_t
        JMP [A,X]
bas_t   FDB b_mise,b_ecart,b_gagne,b_double,b_abattu,b_fin
b_mise  LDA #T_MISER
        BSR bas2b
        LDA #T_AIDE
        BSR bas3b
b_quit  LDA #CYAN
        STA coul
        LDA #T_QUIT
        JSR tex
        LDD #198*256+Y1
        JMP ecris
b_ecart LDA #T_ECART
bas2b   LDB #BLANC
bas2    STB coul
        JSR tex
        LDD #4*256+Y2
        JMP ecris
bas3b   LDB #BLANC
        STB coul
        JSR tex
        LDD #4*256+Y3
        JMP ecris
; mauvaise nouvelle A, sur un bandeau rouge
bas2r   PSHS A
        CLR px
        LDA #Y2+8
        STA py
        LDA #9
        STA lignes
        LDD #127*256+ROUGE
        JSR rectc
        PULS A
        BRA bas2b
b_gagne LDA cartd
        CMPA #DOS
        BEQ .main
        LDA #T_BRAVO
        LDB #JAUNE
        BSR bas2
        BRA .g
.main   BSR combi
.g      JSR blanc1
        JSR blanc1
        BSR legain
        LDA #T_CHOIX
        BRA bas3b
b_double LDB #JAUNE
        STB coul
        LDA #4
        LDB #Y2
        JSR place
        BSR legain
        LDA #T_DEVINE
        BRA bas3b
legain  LDA #T_GAIN
        JSR tex
        JSR suite
        JSR blanc1
        LDD gain
        JMP nombre
combi   LDA #JAUNE
        STA coul
        LDA result
        LDX #noms
        JSR texte
        LDD #4*256+Y2
        JMP ecris
b_abattu LDA perdu
        BEQ .c
        LDA #T_PERDU
        BSR bas2r
        BRA .s
.c      BSR combi
        LDX #tplus
        JSR suite
        LDD gain
        JSR nombre
.s      LDA #T_SUITE
        LBRA bas3b
b_fin   LDA #T_FIN
        JSR bas2r
        JMP b_quit

; ---------- aide : cinq pages ----------
aide    CLR page
.page   JSR vide
        LDA page
        ASLA
        ADDA langue
        ADDA page
        ADDA page               ; page * 4 + langue
        LDX #paide
        LDX A,X
        LDD #4*256+236
        JSR place
        LDD #$22*256+JAUNE
        JSR ecrisg
        LDA #BLANC
        STA coul
        LDB #222
.l      LDA ,X
        BMI .ill
        PSHS B
        LDA #4
        JSR ecris
        PULS B
        SUBB #11
        BRA .l
.ill    LDA #CYAN               ; numéro de la page
        STA coul
        LDD #236*256+240
        JSR place
        LDB page
        INCB
        CLRA
        JSR nombre
        LDX #tsur5
        JSR suite
        LDA #BLANC
        STA coul
        LDA page
        ASLA
        LDX #illus
        JSR [A,X]
        LDA #JAUNE
        STA coul
        LDA #T_PIED
        LDB page
        CMPB #4
        BNE .pied
        LDA #T_PIEDF
.pied   JSR tex
        LDB #4
        JSR centre
.lit    JSR lire
        CMPA #'Q
        BEQ .r
        CMPA #27
        BEQ .r
        CMPA #'P
        BEQ .prec
        CMPA #32
        BEQ .suiv
        CMPA #13
        BEQ .suiv
        CMPA #'N
        BNE .lit
.suiv   INC page
        LDA page
        CMPA #5
        LBNE .page
.r      RTS
.prec   LDA page
        BEQ .lit
        DEC page
        LBRA .page
illus   FDB i_mise,i_ecart,i_double,i_gain,i_rien
; les trois lignes du bas comme en jeu, dans un cadre
i_mise  LDD #10*256+100
        LDX #235*256+52
        BSR cadre
        LDA #NOIR
        STA coul
        LDA #T_CREDIT
        JSR tex
        LDD #20*256+80
        JSR ecris
        LDX #t20
        JSR suite
        LDA #T_ENJEU
        JSR tex
        LDD #116*256+80
        JSR ecris
        LDX #t0
        JSR suite
        LDA #T_MISER
        JSR tex
        LDD #20*256+60
        JMP ecris
; cadre blanc bordé de noir : A, B coin haut gauche, X = largeur - 1, hauteur
cadre   STD px
        TFR X,D
        STB lignes
        STB tmp
        LDB #NOIR
        JSR rectc
        INC px
        DEC py
        LDA tmp
        SUBA #2
        STA lignes
        TFR X,D
        SUBA #2
        LDB #BLANC
        JMP rectc
; deux cartes, l'une gardée, l'autre changée
i_ecart LDX #t1
        LDD #78*256+110
        JSR ecris
        LDX #t2
        LDD #200*256+110
        JSR ecris
        LDA #T_GARDE
        JSR tex
        LDD #26*256+YETIQ
        JSR ecris
        LDD #144*256+YETIQ+8
        STD px
        LDA #9
        STA lignes
        LDD #47*256+ROUGE
        JSR rectc
        LDA #T_CHANGE
        JSR tex
        LDD #150*256+YETIQ
        JSR ecris
        LDD #22*256+160
        STD px
        LDA #38                 ; roi de carreau
        JSR carte
        LDA #144
        STA px
        LDA #160
        STA py
        LDA #9                  ; dix de pique
        JMP carte
; un dos, la carte tirée et les invites
i_double LDA #T_CHOIX
        JSR tex
        LDD #40*256+46
        JSR ecris
        LDA #T_DEVINE
        JSR tex
        LDD #40*256+32
        JSR ecris
        LDD #60*256+152
        STD px
        LDA #DOS
        JSR carte
        LDA #148
        STA px
        LDA #152
        STA py
        LDA #33                 ; huit de carreau
        JMP carte
; une ligne de la table des gains, agrandie
i_gain  LDD #10*256+80
        LDX #235*256+36
        JSR cadre
        LDA #1
        LDX #noms
        JSR texte
        LDD #18*256+54
        JSR place
        LDD #$22*256+NOIR
        JSR ecrisg
        LDX #t1
        LDD #226*256+54
        JSR place
        LDD #$22*256+ROUGE
        JMP ecrisg
i_rien  RTS

; ---------- cartes ----------
; carte A, coin haut gauche en px, py : un pavé noir, le blanc par-dessus, les coins, puis ses traits
carte   ASLA
        LDX #CARTES
        LDX A,X
        PSHS X
        JSR attente
        CLR XH
        LDX #paves
.pave   LDA ,X+                 ; taille, 0 termine ; puis couleur, coin bas gauche
        BEQ .coins
        JSR attente
        STA CSIZE
        LDD ,X++
        STA REG1
        ADDB px
        STB XL
        LDB py
        SUBB ,X+
        STB YL
        LDA #$0B
        STA EF
        BRA .pave
.coins  JSR attente
        LDA #TABLE
        STA REG1
.coin   LDD ,X++                ; x + 1, distance au haut ; 0 termine
        BEQ .faits
        DECA
        TST eventail            ; sur la carte voisine : pas de coins à gauche
        BEQ .c
        CMPA #2
        BLO .coin
.c      ADDA px
        NEGB
        ADDB py
        JSR attente
        STA XL
        STB YL
        LDA #$80                ; un point
        STA EF
        BRA .coin
.faits  PULS X
        LDY #teintes
        LDA #88
        STA lignes
.ligne  JSR tic
        JSR attente
        LDA py
        STA YL
        DEC py
        LDA px
        STA xc
.t      LDB ,X+
        BEQ .fin
        TFR B,A
        ANDB #31
        LSRA
        LSRA
        LSRA
        LSRA
        LSRA
        BEQ .saut
        LDA A,Y
        PSHS A
        LDA #4
.a      BITA EF
        BEQ .a
        PULS A
        STA REG1
        LDA xc
        STA XL
        DECB
        STB DELTAX
        LDA #$18
        STA EF
        INCB
.saut   ADDB xc
        STB xc
        BRA .t
.fin    DEC lignes
        BNE .ligne
        RTS
teintes FCB BLANC,NOIR,ROUGE,BLEU,JAUNE,CYAN,VERT
; 48 x 88 en noir, puis 46 x 86 en blanc, par pavés de 44 x 44 qui se recouvrent
paves   FCB $CB,NOIR,0,43,$CB,NOIR,0,87
        FCB $BB,BLANC,1,44,$BB,BLANC,3,44,$BB,BLANC,1,86,$BB,BLANC,3,86,0
        FCB 1,0,2,0,1,1,47,0,48,0,48,1,1,87,2,87,1,86,47,87,48,87,48,86,0,0
evente  FCB 0,25,37,49,9        ; as de pique, roi de coeur, dame de carreau, valet de trèfle, dix de pique

; ---------- affichage ----------
attente PSHS A
        LDA #4
.a      BITA EF
        BEQ .a
        PULS A,PC

; tout l'écran aux couleurs de la table
vide    JSR attente
        LDA #TABLE
        STA REG1
        LDA #$0C
        STA EF
        JMP attente

; rectangle depuis px, py vers le bas : A = largeur - 1, B = hauteur, couleur de la table
rect    STB lignes
        LDB #TABLE
; A = largeur - 1, B = couleur, « lignes » = hauteur
rectc   STA larg
        JSR attente
        STB REG1
        LDA larg
        STA DELTAX
        LDB py
.l      LDA #4
.a      BITA EF
        BEQ .a
        CLR XH                  ; un trait contre le bord droit y laisse 1
        LDA px
        STA XL
        STB YL
        LDA #$18
        STA EF
        DECB
        DEC lignes
        BNE .l
        JSR attente
        CLR XH
        RTS

; point de départ du texte : A = x, B = y
place   JSR attente
        CLR XH
        STA XL
        STB YL
        RTS
; texte X en A, B, couleur « coul » ; X avance après le 0
ecris   BSR place
suite   LDB coul
        LDA #$11
; texte X : A = taille, B = couleur
ecrisg  JSR attente
        STA CSIZE
        STB REG1
.l      LDA ,X+
        BEQ .r
        JSR attente
        STA EF
        BRA .l
.r      RTS
; texte X au milieu de la ligne B ; X avance
centre  PSHS B
        BSR longueur
        LDA #3
        MUL
        NEGB
        ADDB #128
        TFR B,A
        PULS B
        BRA ecris
; longueur du texte X dans B ; garde X
longueur PSHS X
        LDB #$FF
.l      INCB
        TST ,X+
        BNE .l
        PULS X,PC
blanc1  LDX #tblanc
        BRA suite
; texte A dans la langue choisie, adresse dans X
tex     LDX #textes
texte   ASLA
        ASLA
        ADDA langue
        LDX A,X
        RTS
; nombre D, sans zéros devant
nombre  LDX #chif+5
        CLR ,X
.c      STX tmp                 ; D / 10 : quotient dans D, reste dans tmp + 2
        CLR tmp+2
        LDX #16
.d      ASLB
        ROLA
        ROL tmp+2
        PSHS A
        LDA tmp+2
        CMPA #10
        BLO .p
        SUBA #10
        STA tmp+2
        INCB
.p      PULS A
        LEAX -1,X
        BNE .d
        LDX tmp
        PSHS A
        LDA tmp+2
        ADDA #'0
        STA ,-X
        PULS A
        CMPD #0
        BNE .c
        BRA suite

; ---------- clavier ----------
; attend une touche, son caractère dans A
lire    LDA attend
        CLR attend
        TSTA
        BNE .r
.a      JSR trame
        BSR touche
        BEQ .a
.r      RTS
; caractère de la touche qui vient d'être enfoncée, ou Z ; à lire une fois par image, plus longue que les rebonds
touche  CLRB
.l      LDX #bits
        LDA B,X
        COMA
        STA CLAVA
        LDA CLAVB
        COMA
        BNE .la
        INCB
        CMPB #8
        BNE .l
        LDB #$FF
        BRA .vu
.la     STB tmp
        CLRB
.r      LSRA
        BCS .f
        ADDB #8
        BRA .r
.f      ADDB tmp
.vu     CMPB tprec
        BEQ .non
        STB tprec
        CMPB #$FF
        BEQ .non
        LDX #car
        ABX
        LDA ,X
        RTS
.non    CLRA
        RTS
bits    FCB 1,2,4,8,16,32,64,128
car     FCB 0,0,'E,'T,'Y,'I,'P,0
        FCB 0,'A,'Z,'R,'U,'O,0,0
        FCB 0,27,'3,'5,'6,'9,'0,13
        FCB 0,'1,'2,'4,'7,'8,0,0
        FCB 0,0,'X,'V,32,0,0,0
        FCB 0,0,'S,'F,'H,'K,'L,0
        FCB 0,0,'Q,'D,'G,'J,'M,0
        FCB 0,0,'W,'C,'B,'N,0,0

; attend le début du retour de trame ; le temps passé fait la graine
trame   LDX graine
        LDA #2
.a      LEAX 1,X
        BITA EF
        BNE .a
.b      LEAX 1,X
        BITA EF
        BEQ .b
        STX graine
        STA retour
        BRA sons
; à appeler souvent pendant un tracé : le son suit les images
tic     LDA EF
        ANDA #2
        CMPA retour
        BEQ .r
        STA retour
        TSTA
        BEQ .r
        BSR sons
        LDA attend              ; une touche frappée pendant le tracé attend son tour
        BNE .r
        PSHS B,X
        JSR touche
        STA attend
        PULS B,X
.r      RTS

; ---------- sons ----------
; suite de durée en images, volume, période sur deux octets ; durée 0 : fin
joue    STX sadr
        LDA #1
        STA sduree
        RTS
sons    TST sduree
        BEQ .r
        DEC sduree
        BNE .r
        PSHS B,X
        LDX sadr
        LDA ,X+
        STA sduree
        BEQ .fin
        LDA #8
        LDB ,X+
        BSR ay
        CLRA
        LDB 1,X
        BSR ay
        INCA
        LDB ,X++
        BSR ay
        STX sadr
        PULS B,X,PC
.fin    LDD #$0800
        BSR ay
        PULS B,X
.r      RTS
silence CLR sduree
        LDD #$0800
        BSR ay
        INCA
        BSR ay
        INCA
        BSR ay
        LDD #$0738              ; trois voies, sans bruit
ay      STA AYREG
        STB AYVAL
        RTS
; période = 109 375 / fréquence
s_piece FCB 3,11,0,111,9,10,0,83,0
s_refus FCB 6,11,3,226,0
s_garde FCB 2,10,0,140,0
s_donne FCB 3,11,0,209,3,11,0,166,0
s_rien  FCB 7,11,1,75,10,11,1,161,0
s_gagne FCB 6,12,0,209,6,12,0,166,6,12,0,140,16,12,0,104,0
s_fanfare FCB 6,13,0,209,6,13,0,166,6,13,0,140,12,13,0,104,6,13,0,140,24,13,0,104,8,9,0,104,0
s_double FCB 2,11,1,161,2,11,1,75,2,11,0,248,2,11,0,186,2,11,0,140,0
s_bravo FCB 4,12,0,140,4,12,0,111,4,12,0,104,12,12,0,70,0
s_perdu FCB 8,12,1,23,8,12,1,75,8,12,1,161,22,12,2,46,0

        INCLUDE "textes.asm"
fin
