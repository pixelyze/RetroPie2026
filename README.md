# RetroPie 2026

> Mes configs et optimisations pour une borne d'arcade DIY à base de **Raspberry Pi 3** dans un boîtier **Kintaro Super Kuma 9000**.

Aucune ROM, aucune metadata scrappée. Juste les fichiers de configuration qui transforment un RetroPie vanilla en kiosk réactif avec une expérience de jeu propre.

## Hardware

- Raspberry Pi 3 Model B (BCM2837, 1.2 GHz, 1 Go RAM)
- Boîtier **Kintaro Super Kuma 9000** (look SNES + boutons power/reset GPIO + fan PWM)
- Sortie HDMI 1920x1080
- Manette **Razer Raiju Tournament Edition** (filaire)
- RetroPie 4.8 (Buster)

## Ce que ce repo contient

| Catégorie | Détails |
|---|---|
| **Audio** | Driver `alsa`, latence 256, 44.1 kHz, HDMI forcé — supprime le grésillement classique sur Pi 3 |
| **Manette** | Mapping Razer Raiju en convention SNES-layout (Cross=B, Circle=A, Square=Y, Triangle=X) |
| **Combos** | Start+Select = quitter, L3+R3 = menu RetroArch, L2 = turbo |
| **Save states** | Auto-save/load → reprise automatique à chaque relance |
| **Boot** | `disable_splash=1`, `disable_overscan=1`, console redirigée sur tty3 (boot Linux invisible) |
| **EmulationStation** | Thème snes-mini customisé (style SNES USA, police VT323 lisible, layout 1080p calibré), transitions instantanées, auto-collections Favorites + Recent |
| **Cores par défaut** | `lr-fbneo` pour arcade, `lr-picodrive` pour Megadrive, `mupen64plus-gles2rice` pour N64 |
| **Boîtier Kintaro** | Service systemd qui gère shutdown propre, reboot, LED, fan PWM via GPIO |

## Ce que ce repo NE contient PAS

- ❌ Aucune ROM (raison légale, taille, et c'est dans `.gitignore`)
- ❌ Aucun gamelist scrappé ni image de jeu (regenerables avec un scraper)
- ❌ Aucun credential (les fichiers sensibles ne sont jamais committés)
- ❌ Aucun core RetroArch upstream (shaders, assets, databases — ils sont fournis par RetroArch lui-même)

## Structure

```
RetroPie2026/
├── pi/                                 # Miroir du filesystem du Pi
│   ├── boot/                           # config.txt, cmdline.txt
│   ├── etc/
│   │   ├── emulationstation/themes/    # Thème snes-mini customisé
│   │   └── systemd/system/             # kintaro.service
│   ├── opt/
│   │   ├── Kintaro/                    # Script GPIO du boîtier
│   │   └── retropie/configs/           # RetroArch + ES configs
│   └── home/pi/.emulationstation/      # Settings ES utilisateur
└── scripts/
    └── deploy.sh                       # Rsync + provisioning sur un Pi neuf
```

## Déploiement sur un Pi propre

Prérequis : RetroPie 4.8 installé, SSH activé, hostname `retropie.local`.

```bash
git clone https://github.com/pixelyze/RetroPie2026.git
cd RetroPie2026
./scripts/deploy.sh pi@retropie.local
```

Le script :
1. Rsync `pi/` vers `/tmp/retropie-deploy/` sur le Pi
2. Copie les fichiers boot dans `/boot/`
3. Active le service Kintaro (`systemctl enable kintaro.service`)
4. Synchronise le thème dans `/etc/emulationstation/themes/`
5. Pousse les configs RetroPie dans `/opt/retropie/configs/`

Reboot après le déploiement pour appliquer les changements de firmware (`/boot/config.txt`).

## Combos manette en jeu

| Combo | Action |
|-------|--------|
| **Start + Select** | Quitter le jeu → retour à EmulationStation |
| **L3 + R3** | Ouvrir le menu RetroArch |
| Select + R1 | Save state manuel |
| Select + L1 | Load state manuel |
| Select + Circle | Reset |
| **Maintenir L2 + bouton** | Auto-fire (turbo) sur ce bouton |

Auto save/load activé : pas besoin de faire les save states manuels, RetroArch reprend où tu en étais à chaque relance.

## Optimisations Pi 3 documentées

- **N64 Yoshi's Story** → forcé sur `lr-mupen64plus` (le standalone crashe le son du jeu)
- **Megadrive** → `lr-picodrive` par défaut (plus léger que genesis-plus-gx sur Pi 3)
- **Arcade tous cores** → `lr-fbneo` par défaut (mame2003 a des configs joypad corrompues qui désactivent le D-pad)
- **ES animations** → désactivées (transition=instant, MoveCarousel=false) pour navigation fluide

## Boîtier Kintaro

Le script `pi/opt/Kintaro/kintaro.py` lit les GPIO :

- **Pin 5** (Power) → `shutdown -h now` propre
- **Pin 3** (Reset) → `reboot`
- **Pin 7** (LED) → allumée tant que le système tourne
- **Pin 8** (Fan) → PWM qui démarre à 60°C, monte à fond à 80°C

Le service systemd démarre le script au boot et le relance s'il crashe.

## Licence

Configs et scripts en MIT. Le thème snes-mini est © Ruckage (voir son [repo](https://github.com/ruckage/es-theme-snes-mini)) — modifications locales pour adapter à 1080p et améliorer la lisibilité.
