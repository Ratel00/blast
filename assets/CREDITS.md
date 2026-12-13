# Crediti asset

## Grafica e audio

**Side Blaster GFX** — Vesa Markku Vanhatupa ("Master484" / M484 Games)
Fonte: OpenGameArt — https://opengameart.org/content/side-blaster-gfx-m484-games
Licenza: **CC0 1.0** (pubblico dominio) — uso libero anche commerciale, credito apprezzato ma non obbligatorio.
Testo originale della licenza: `../Side Blaster GFX/License.txt`

### File usati in questo progetto

| File in `assets/` | Originale | Contenuto |
|---|---|---|
| `sprites/player_ship.png` | `images/image1.png` | nave del giocatore (50x50) |
| `sprites/player_shot.png` | `images/image5.png` | proiettile del giocatore (11x11) |
| `sprites/enemy_fighter.png` | `images/image30.png` | caccia nemico (50x50) |
| `sprites/enemy_ufo.png` | `images/image35.png` | UFO nemico (50x50) |
| `sprites/enemy_shot.png` | `images/image29.png` | proiettile nemico (11x11) |
| `sprites/boss_robot.png` | `images/image540.png` | boss livello 1: robot ritagliato senza gambe (262x270) |
| `sprites/boss_creature_1.png` | `images/image506.png` | boss livello 2: predatore, frame bocca chiusa (228x185) |
| `sprites/boss_creature_2.png` | `images/image507.png` | boss livello 2: predatore, frame bocca socchiusa (228x185) |
| `sprites/boss_creature_3.png` | `images/image508.png` | boss livello 2: predatore, frame bocca aperta (228x185) |
| `sprites/boss_creature_4.png` | `images/image509.png` | boss livello 2: predatore, frame bocca spalancata (228x185) |
| `sprites/powerup_cluster.png` | `images/image24.png` | potenziamento "sparo a grappolo" (15x15) |
| `sprites/explosion_3.png`, `explosion_4.png` | `images/image96.png`, `image97.png` | esplosione grande, 2 frame (40x40) |
| `sprites/explosion_1.png`, `explosion_2.png` | `images/image94.png`, `image95.png` | esplosione piccola, 2 frame (40x40, non ancora usata) |
| `audio/shoot.wav` | `sfx/sfx12.wav` | sparo del giocatore |
| `audio/enemy_shoot.wav` | `sfx/sfx28.wav` | sparo nemico |
| `audio/explosion.wav` | `sfx/sfx14.wav` | esplosione nemica |
| `audio/player_explosion.wav` | `sfx/sfx15.wav` | esplosione della navicella del giocatore |
| `audio/player_hit.wav` | `sfx/sfx9.wav` | impatto sul giocatore |
| `audio/hit.wav` | `sfx/sfx25.wav` | impatto su un nemico |
| `audio/powerup.wav` | `sfx/sfx2.wav` | jingle del potenziamento raccolto |
| `audio/dash.wav` | — (sintetizzato) | whoosh dello scatto (dash), generato proceduralmente dal progetto |

`audio/dash.wav` non proviene dal pack: è un effetto sintetizzato (rumore filtrato + sweep di frequenza), quindi resta sotto la licenza MIT del progetto e non richiede attribuzione.

Nota: i file `sfx*.wav` non hanno nomi descrittivi. L'abbinamento è stato dedotto da durata e contenuto spettrale ed è facilmente modificabile: basta sostituire il file in `assets/audio/` mantenendo il nome.

## Sfondi

**Space Backgrounds** — Luis Zuno (ansimuz)
Fonte: https://ansimuz.itch.io/space-background (pack gratuito)
Licenza: **CC0 / pubblico dominio** — testo in `assets/backgrounds/ansimuz_public_license.pdf`.

File usati nel livello 1 (`assets/backgrounds/ansimuz_old/`): `back.png`, `far-planets.png`, `stars.png`, `planet-big.png`, `planet-ring.png`.
File usati nel livello 2 (`assets/backgrounds/ansimuz_blue/`): `blue-back.png`, `blue-stars.png`, `prop-planet-big.png`, `prop-planet-small.png`, `asteroid-1.png`, `asteroid-2.png`.

## Musica

**Space Shooter Music** — Oblidivm
Fonte: OpenGameArt — https://opengameart.org/content/space-shooter-music
Licenza: **CC-BY 3.0** — uso libero anche commerciale con attribuzione.

Attribuzione richiesta:

> MUSIC BY OBLIDIVM

### Tracce incluse in `assets/music/`

| File | Titolo originale | Uso previsto |
|---|---|---|
| `rain_of_lasers.ogg` | Rain of Lasers | livello (prima traccia del loop) |
| `battle_in_the_stars.ogg` | Battle in the Stars | livello |
| `space_heroes.ogg` | Space Heroes | livello |
| `alone_against_enemy.ogg` | Alone Against Enemy | livello |
| `without_fear.ogg` | Without Fear | livello |
| `skyfire_title.ogg` | SkyFire (Title Screen) | schermata titolo (non ancora usata) |
| `brave_pilots_menu.ogg` | Brave Pilots (Menu Screen) | menu (non ancora usata) |
| `deathmatch_boss.ogg` | DeathMatch (Boss Theme) | boss (non ancora usata) |
| `victory.ogg` | Victory Tune | vittoria (non ancora usata) |
| `defeated_game_over.ogg` | Defeated (Game Over Tune) | game over (non ancora usata) |

### Musica locale (non inclusa nel repository)

`scripts/music.gd` controlla la cartella `user://music/` (su Windows:
`%APPDATA%\Godot\app_userdata\Blast\music\`). Se ci sono file `.ogg`, `.mp3` o `.wav`
usa quelli al posto delle tracce incluse. Serve per ascoltare musica personale
senza caricarla su GitHub.


