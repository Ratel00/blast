# Blast

**Gioca nel browser:** https://ratel00.github.io/blast/

[![Deploy web](https://github.com/Ratel00/blast/actions/workflows/pages.yml/badge.svg)](https://github.com/Ratel00/blast/actions/workflows/pages.yml)

Shoot 'em up orizzontale in stile Darius, in sviluppo con Godot 4.8 (GDScript).

## Download

Build per Windows, Linux e macOS nelle [Release](https://github.com/Ratel00/blast/releases).
La build macOS non è firmata: al primo avvio serve clic destro → Apri.

## Comandi

| Azione | Tasti |
|---|---|
| Muovi | WASD oppure frecce |
| Spara | Barra spaziatrice |
| Pausa | Esc |

## Struttura

```
assets/      sprite, audio e musica (solo quelli usati nel livello di prova)
scenes/      main, player, bullet, enemy, enemy_bullet, explosion, hud, pause_menu, music
scripts/     GDScript del livello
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
