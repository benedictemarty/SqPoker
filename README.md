# SqPoker

Vidéo-poker à un joueur pour le Squale d'Apollo 7 (1984), en français et en anglais. Portage de *Poker pour Neo6502* de Bénédicte Marty (2026), d'après le vidéo-poker d'ASN Diffusion pour Oric 1 (1983).

⚠️ Avertissement : ce programme est un programme généré par Claude Code sous la supervision d'un être humain : il a été utilisé pour améliorer, développer, rendre compatible ou traduire ce logiciel.

![Présentation, écart et mise](docs/poker.png)

**Version 0.2.0.** Essayé dans l'émulateur Phosquale ; pas encore sur un vrai Squale.

## Fabriquer et lancer

`make` demande seulement un compilateur C et les outils Unix habituels ; il fait les trois supports. Pour jouer, mettre [Phosquale](https://github.com/benedictemarty/Phosquale) à côté de ce dossier, ou ajouter `PHOSQUALE=dossier`.

| Support | Lancer dans l'émulateur | Fichier | Sur un Squale |
|---|---|---|---|
| Cartouche | `make run` | `poker.rom` | démarre seule |
| Cassette | `make run-cassette` | `poker.wav`, 5 min 55 s | `E` à l'invite `*`, puis lecture |
| Disquette | `make run-disquette` | `poker.imd`, simple densité | démarre seule, ou `D` |
| SQDOS | `POKER`, une fois le fichier copié sur la disquette | `build/POKER.CMD` | |

## Jouer

- Présentation : **F** français, **E** anglais, **H** aide en cinq pages, **Espace** jouer, **Échap** retour au moniteur.
- Mise : **M** ajoute un crédit (10 au plus), **C** annule, **D** donne ; sans mise, **D** reprend la précédente. **Q** quitte la partie.
- Écart : **1** à **5** gardent ou changent une carte, **D** tire.
- Gain : **Q** encaisse, **D** propose de doubler ; **R** rouge ou **N** (ou **B**) noir. **Espace** : manche suivante.
- On part avec 20 crédits ; à zéro, la partie est finie.

| Combinaison | Gain par crédit misé |
|---|---|
| Paire de valets, dames, rois ou as | 1 |
| Double paire | 2 |
| Brelan | 3 |
| Suite, as en haut ou en bas | 5 |
| Couleur | 7 |
| Full | 10 |
| Carré | 40 |
| Quinte flush | 100 |
| Flush royale | 500 |

## Ce qui change par rapport au Neo6502

- Écran de 256 x 256 au lieu de 320 x 240 : textes de l'aide raccourcis, couleurs du Squale.
- Cartes de 48 x 88 points, redessinées pour le Squale : celles de l'original, réduites, étaient illisibles.
- Les cartes se referment par le haut et le bas, puis les nouvelles se dessinent ; cinq figures prennent moins d'une seconde.
- Une touche arrête le clignotement de la ligne gagnante, et compte.
- Le crédit s'arrête à 65 535 ; il repartait de zéro au-delà.
- Les sons sont refaits pour l'AY-3-8910. L'aide n'a pas la loupe.
- Hasard, mélange, combinaisons, gains et règles du quitte ou double sont les mêmes : à graine égale, les mêmes cartes sortent.

## Fichiers

- `src/` : `poker.asm`, le jeu, en $C100 ; `textes.asm`, les textes des deux langues ; `disquette.asm`, le lanceur de la disquette ; `amorce.asm` et `equ.inc`, l'amorçage, repris de SQDOS.
- `cartes/cartes.txt` : les 53 cartes, un caractère par point, à retoucher à la main si l'on veut. `cartes/cartes.py` contient le dessin des figures et des signes, et le refait.
- `outils/` : assembleur 6809, conversion des cartes, cassette et disquette, repris de Phosquale 0.37.0.
- `tests/test_poker.c` : moteur comparé à un modèle en C, cartes comparées à leur dessin point par point, parties au clavier, cassette et disquettes. `make tests` demande Phosquale ; `make tests TOUT=TOUT` essaie les 2 598 960 mains.
- [Plan agile](docs/AGILE_PLAN.md), [versions](VERSION_TRACKING).

## Crédits et licence

- Jeu d'origine : Bénédicte Marty, 2026, d'après ASN Diffusion, 1983.
- Cartes : dessins propres à cette version ; valets, dames et rois dessinés par Gemini (Google) sur un gabarit du projet, puis relevés, corrigés et déclinés point par point.
- Jaquette du catalogue : illustration de Gemini (Google).
- EUPL-1.2, voir [LICENSE](LICENSE).
