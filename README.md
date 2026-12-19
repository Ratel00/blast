# Blast

**Gioca nel browser:** https://ratel00.github.io/blast/

[![Deploy web](https://github.com/Ratel00/blast/actions/workflows/pages.yml/badge.svg)](https://github.com/Ratel00/blast/actions/workflows/pages.yml)

Shoot 'em up orizzontale in stile Darius, in sviluppo con Godot 4.8 (GDScript).

## Download

Build per Windows, Linux e macOS nelle [Release](https://github.com/Ratel00/blast/releases).
La build macOS non è firmata: al primo avvio serve clic destro → Apri.

## Screenshot

| Menu | Livello 1 |
|---|---|
| ![Menu](screenshots/menu.png) | ![Livello 1](screenshots/livello-1.png) |

| Livello 2: sparo a grappolo | Boss predatore (livello 2) |
|---|---|
| ![Livello 2](screenshots/livello-2.png) | ![Boss predatore](screenshots/boss-predatore.png) |

## Comandi

| Azione | Tasti |
|---|---|
| Muovi | WASD oppure frecce |
| Spara | Barra spaziatrice |
| Scatto breve (dash) | Shift |
| Naviga nei menu | WASD oppure frecce |
| Pausa | Esc |
| Timer di debug | F3 (mostra/nasconde il tempo rimasto) |

## Menu iniziale

La scena di avvio è `scenes/menu.tscn`: titolo, **Gioca**, **Esci** (su web “Torna al progetto”) e la classifica dei migliori 5 punteggi. La musica del menu è `skyfire_title.ogg`; premendo Gioca si passa a `scenes/game.tscn`.

## Struttura di un livello

Ogni livello configura il proprio fondale in `LEVELS`: può usare le **texture di ansimuz** (sfondo, stelle, oggetti con parallasse) oppure la modalità procedurale (nebulosa + stelle), con densità, velocità e tinta regolabili.

1. **Ondate**: timer nascosto (90 s nel livello 1, 75 s nel livello 2); con il passare del tempo le ondate diventano più numerose e veloci. Densità e frequenza sono configurabili per livello.
2. **Boss**: a timer finito, quando non restano nemici in scena, entra il boss del livello. Livello 1: **robot** (80 HP) che oscilla e spara raffiche triple. Livello 2: **predatore organico** (110 HP) che insegue il giocatore, si ritrae aprendo la bocca e carica sparando un ventaglio. Niente più timer né ondate: va abbattuto.
3. **Livelli**: boss distrutto → +1 vita e bonus punti (3000, poi 4000); si passa al livello successivo mantenendo punti e vite. Dopo il boss del livello 2 il punteggio va in classifica e compare la schermata “HAI VINTO”.

## Potenziamenti

Durante le ondate compare ogni tanto (18 s nel livello 1, 14 s nel livello 2) un **potenziamento** che attraversa la scena da destra: si raccoglie toccandolo con la nave.

- **Sparo a grappolo**: tre proiettili in espansione (centro, 25° in su, 25° in giù), con lo sprite orientato lungo la traiettoria. Resta attivo finché non vieni colpito; al primo colpo torni allo sparo singolo.

## Struttura

```
assets/      sprite, audio e musica (solo quelli usati nel livello di prova)
scenes/      menu, game, player, bullet, enemy, enemy_bullet, explosion, hud, pause_menu, music
scripts/     GDScript del gioco
Side Blaster GFX/   pack originale scaricato (sorgente, non referenziato)
```

## Note

- Risoluzione interna 576x324, finestra 1152x648, filtro texture Nearest.
- Collisioni su Area2D: layer 1 player, 2 proiettili player, 3 nemici, 4 proiettili nemici.
- Colonna sonora: pack **Space Shooter Music** di Oblidivm (CC-BY 3.0), 5 tracce in loop da `assets/music/`. Crediti obbligatori: “MUSIC BY OBLIDIVM”.
- Musica personale: metti file `.ogg`/`.mp3`/`.wav` in `user://music/` (`%APPDATA%\Godot\app_userdata\Blast\music\`) e il gioco userà quelli al posto delle tracce incluse, senza caricarli nel repository.

## Licenze

- **Codice** (script, scene, configurazione del progetto): **MIT** — vedi `LICENSE`.
- **Grafica e effetti sonori**: **CC0** (Vesa Markku Vanhatupa / M484 Games).
- **Musica**: **CC-BY 3.0** (Oblidivm) — attribuzione richiesta: “MUSIC BY OBLIDIVM”.
- **Motore**: Godot Engine, licenza MIT (di terzi).

Dettagli e provenienza dei file in `assets/CREDITS.md`.
