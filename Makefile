# SPDX-License-Identifier: EUPL-1.2
# make : cartouche, cassette, disquette | make run | make run-cassette | make run-disquette | make tests [TOUT=TOUT]
# Fabriquer ne demande qu'un compilateur C. Lancer et essayer demandent Phosquale : make tests PHOSQUALE=dossier
CC ?= cc
CFLAGS ?= -O2 -g
override CFLAGS += -std=c11 -D_DEFAULT_SOURCE -Wall -Wextra
PHOSQUALE ?= ../Phosquale
B := build
SYM = $$(awk '$$1 == "$(1)" { print $$2 }' $B/poker.sym)
FCB = od -An -v -tx1 $(1) | sed 's/ \(..\)/,$$\1/g; s/^,/        FCB /' > $(2)

.PHONY: dist all run run-cassette run-disquette tests phosquale clean
.DELETE_ON_ERROR:
all: poker.rom poker.wav poker.imd
$B:
	mkdir -p $@
$B/asmram: outils/asmram.c outils/asm6809.c | $B
	$(CC) $(CFLAGS) -o $@ $<
$B/cartes: outils/cartes.c | $B
	$(CC) $(CFLAGS) -o $@ $<
$B/disque: outils/disque.c | $B
	$(CC) $(CFLAGS) -o $@ $<
$B/cassette: outils/cassette.c outils/tape.c outils/tape.h | $B
	$(CC) $(CFLAGS) -o $@ outils/cassette.c outils/tape.c -lm
# le programme en C100, les cartes en 4000
$B/cartes.inc: cartes/cartes.txt $B/cartes
	$B/cartes $B/cartes.bin $@ $<
$B/poker.jeu: src/poker.asm src/textes.asm $B/cartes.inc $B/asmram
	$B/asmram $< $B/poker.bin -r C100 E5FF -z poker C100 E5FF -s $B/poker.sym -L $B/poker.lst
	head -c $$(( 0x$(call SYM,fin) - 0xC100 )) $B/poker.bin > $@
poker.rom: $B/poker.jeu
	cat $B/poker.jeu $B/cartes.bin > $@
poker.wav: $B/poker.jeu $B/cassette
	$B/cassette creer $@ -l $(call SYM,debut) $B/poker.jeu@C100 $B/cartes.bin@4000
$B/amorce.bin: src/amorce.asm src/equ.inc $B/asmram
	$B/asmram $< $@ -r C100 C1FF -z amorce C100 C1FF
$B/POKER.CMD: src/disquette.asm $B/poker.jeu $B/asmram
	echo "lance EQU \$$$(call SYM,debut)" > $B/poker.equ
	$(call FCB,$B/poker.jeu,$B/poker.fcb)
	$(call FCB,$B/cartes.bin,$B/cartes.fcb)
	$B/asmram $< $@ -l 1000 -z programme 1000 3FFF -z cartes 4000 BDFF
poker.imd: $B/POKER.CMD $B/disque $B/amorce.bin
	$B/disque creer $@ -n POKER -v 1 -s
	$B/disque ajouter $@ -b $B/POKER.CMD POKER.CMD
	$B/disque amorce $@ $B/amorce.bin POKER.CMD
	$B/disque controler $@

phosquale:
	@test -f $(PHOSQUALE)/include/squale.h || { echo "Phosquale absent de $(PHOSQUALE) : https://github.com/benedictemarty/Phosquale"; exit 1; }
	$(MAKE) --no-print-directory -C $(PHOSQUALE) phosquale dos
run: poker.rom phosquale
	$(PHOSQUALE)/phosquale --rom libre -c poker.rom $(ARGS)
run-cassette: poker.wav phosquale
	$(PHOSQUALE)/phosquale --rom libre -t poker.wav --turbo-tape --type-keys e $(ARGS)
run-disquette: poker.imd phosquale
	$(PHOSQUALE)/phosquale --rom libre --disk poker.imd --protect $(ARGS)
# l'essai emploie le code de l'émulateur ; TOUT=TOUT : toutes les mains, au lieu d'une sur 41
$B/test_poker: tests/test_poker.c tests/check.h phosquale | $B
	$(CC) $(CFLAGS) -DPHOSQUALE='"$(PHOSQUALE)"' -I$(PHOSQUALE)/include -o $@ $< $(addprefix $(PHOSQUALE)/,$(shell sed -n 's/^CORE := //p' $(PHOSQUALE)/Makefile 2>/dev/null)) -lm -lpthread
$B/poker-sqdos.imd: $B/POKER.CMD $B/disque phosquale
	cp $(PHOSQUALE)/build/dos/systeme.imd $@
	$B/disque ajouter $@ -b $B/POKER.CMD POKER.CMD
tests: all $B/test_poker $B/poker-sqdos.imd
	$B/test_poker poker.rom $B/poker.sym cartes/cartes.txt $(TOUT)
	$B/test_poker SUPPORTS $B/poker.jeu $B/poker.sym $B/cartes.bin poker.wav poker.imd $B/poker-sqdos.imd
# dossier pour le catalogue Prophet, build/paquet/poker-squale, et sa jaquette
VERSION := $(shell sed -n 's/.*Version \([0-9.]*[0-9]\).*/\1/p' README.md)
dist: all $B/test_poker
	rm -rf $B/paquet && mkdir -p $B/paquet/poker-squale $B/ecrans
	cp poker.rom poker.wav poker.imd $B/paquet/poker-squale/ && cp LICENSE $B/paquet/poker-squale/LICENSE.txt
	for f in README.txt desc.yaml; do sed 's/@VERSION@/$(VERSION)/g;s/@DATE@/'$$(date +%F)'/' paquet/$$f > $B/paquet/poker-squale/$$f; done
	$B/test_poker poker.rom $B/poker.sym cartes/cartes.txt $B/ecrans
	python3 paquet/couverture.py $B/ecrans/titre.ppm paquet/squale.png $B/paquet/poker-squale.png
clean:
	rm -rf $B poker.rom poker.wav poker.imd
