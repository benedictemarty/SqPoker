POKER for the Apollo 7 Squale - version @VERSION@ (beta)

  poker.rom   cartridge image, starts by itself
  poker.wav   tape: type E at the monitor prompt "*", then play (6 minutes)
  poker.imd   floppy disk, single density, boots by itself (D at "*")

Emulator (Phosquale, package "phosquale" of this repository):
  ./phosquale --rom libre -c poker.rom
  ./phosquale --rom libre -t poker.wav --turbo-tape      then type E
  ./phosquale --rom libre --disk poker.imd

Title:   F French, E English, H help, space to play, Esc to leave.
Bet:     M adds a credit (10 at most), C cancels, D deals, Q leaves the game.
Draw:    1 to 5 keep or change a card, D draws.
Win:     Q takes the money, D double or nothing, then R red or B black.
Space:   next hand. You start with 20 credits.

Port of Poker for the Neo6502 by Benedicte Marty (2026), after the video poker
of ASN Diffusion for the Oric 1 (1983). The jacks, queens and kings were drawn
by Gemini (Google) on a template of the project, then corrected dot by dot.
Tested in the emulator only, never on a real Squale.
Licence: EUPL 1.2 (LICENSE.txt).
Sources: https://github.com/benedictemarty/SqPoker
