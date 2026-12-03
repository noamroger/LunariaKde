# Lunaria pour KDE Plasma 6

Un thème complet qui reprend le style de LunariaOS (tel qu'on le voit dans les vidéos du site) sur n'importe quel Linux avec KDE Plasma 6. Les couleurs, formes et dispositions sont calées sur les vidéos de présentation de LunariaOS. Les fonds d'écran, l'icône du lanceur et les décorations sont des créations originales : aucun logo ni fond d'écran de LunariaOS n'est copié.

![Aperçu (maquette)](docs/apercu.png)

> L'aperçu est une maquette du rendu visé. Le rendu réel dépend de ta version de Plasma et de tes applications (voir « Limites » plus bas).

## Le style LunariaOS, et comment il est reproduit

| Dans les vidéos | Dans ce thème |
|---|---|
| Applis claires presque blanches, coins très arrondis, grandes ombres douces | Jeu de couleurs **Lunaria** (`#F4F7FB` / blanc) + décoration de fenêtre **Lunaria** : rayon 16 px, ombre diffuse de 28 px |
| Accent bleu vif, boutons en dégradé bleu | Accent `#2F7BF5` partout (sélections, boutons, liens) |
| Boutons de fenêtre : tiret, carré plein arrondi, croix, en noir | Mêmes glyphes, monochromes, pastille grise au survol, rouge pour fermer |
| Une seule barre flottante en bas, verre ardoise sombre | Style Plasma **lunaria** (`#2F3749` à 80 %, flou fort, rayon 16 px) |
| Barre : logo, séparateur, applis à gauche ; capsule musique, capsule wifi/son/batterie, date et heure à droite | Disposition installée telle quelle (lanceur, séparateur, applis épinglées, espace, widget musique, zone de notification, horloge « lun. 15 14:23 ») |
| Lanceur et notifications en verre sombre | Même style ardoise pour tous les popups |
| Icônes colorées, brillantes, en relief (dossier bleu, engrenage métal…) | Pack **WhiteSur** (le plus proche), Papirus en secours |
| Curseur blanc arrondi à contour noir | **Bibata Modern Ice** |
| Police géométrique arrondie | **DM Sans** (Inter en secours) |
| Fonds « Abstraction », « Cloudy » jour/nuit, « Ultra Glass » | Fonds originaux **Halo**, **Nuages** (clair et sombre, bascule avec le thème) et **Verre** |
| Activity Bar (capsule média) | Widget **Plasmusic Toolbar** (pochette + titre) |
| Index (recherche de fichiers) | KRunner : `Alt+Espace`, ou tape dans le lanceur |
| Multitâche en une touche | Appui seul sur `Super` → Vue d'ensemble |
| Animations fluides | Zoom à l'ouverture, « lampe magique » à la réduction, bureaux qui glissent, popups en fondu |

## Ce qu'il te faut

- **KDE Plasma 6**, sur Debian 13 « Trixie », Ubuntu/Kubuntu 24.10+, Fedora KDE, Arch, openSUSE Tumbleweed…
  - Debian/Ubuntu : `sudo apt install kde-plasma-desktop`
  - Fedora : `sudo dnf install @kde-desktop-environment`
  - Arch : `sudo pacman -S plasma-meta`
- Être connecté à une session Plasma, de préférence **Wayland** (flou et animations plus fluides).

## Installation en une ligne

```bash
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash
```

Un menu s'ouvre :

```
  ◐  Lunaria pour KDE Plasma 6

  1) Installer (version claire)
  2) Installer (version sombre)
  3) Désinstaller
  4) Quitter
```

Après l'installation, **déconnecte-toi et reconnecte-toi**.

Pour installer, la commande détecte ta distribution (Debian/Ubuntu, Fedora, Arch, openSUSE), installe ce qui manque (`curl`, `git`, polices Inter et JetBrains Mono), télécharge la [dernière release](https://github.com/noamroger/LunariaKde/releases/latest) et lance l'installation. `sudo` te demandera ton mot de passe pour les paquets. Ne lance pas la commande en root.

Pour sauter le menu, ajoute des options après `bash -s --`, par exemple `... | bash -s -- --install --dark` :

| Option | Effet |
|---|---|
| `--install` | installe directement |
| `--uninstall` | désinstalle directement |
| `--dark` | version sombre |
| `--no-packages` | n'installe aucun paquet (pas de `sudo`) |
| `--no-download` | ne télécharge ni icônes, ni curseur, ni police, ni widget |
| `--keep-layout` | garde tes panneaux actuels |
| `--version v1.0.0` | installe une release précise |

Avant tout changement, ta config est sauvegardée dans `~/.config/lunaria-backup-<date>/`.

### Installation manuelle

1. Télécharge `lunaria-kde.tar.gz` depuis la [dernière release](https://github.com/noamroger/LunariaKde/releases/latest).
2. `tar -xzf lunaria-kde.tar.gz && cd lunaria-kde`
3. `./install.sh` (ou `./install.sh --dark`)

## Finitions à la main (5 minutes, recommandé)

1. **Capsules dans la barre** (comme le wifi/batterie et la musique dans les vidéos) : clic droit sur la barre › *Ajouter des composants graphiques* › *Obtenir de nouveaux composants* › installe **Panel Colorizer**. Ajoute-le à la barre, puis dans ses réglages active *Widget background* avec un rayon maximal et une bordure blanche à 15 %.
2. **Lanceur en grille** : clic droit sur la demi-lune › *Configurer* › affiche les favoris et les applis en grille (le script le règle déjà, vérifie juste).
3. **Fond d'écran** : clic droit sur le bureau › *Configurer le bureau* › choisis **Lunaria Halo**, **Lunaria Nuages** ou **Lunaria Verre**.
4. **Bascule auto clair/sombre** (Plasma 6.5+) : *Configuration du système › Couleurs et thèmes › Thème global* › active le changement automatique avec *Lunaria* le jour et *Lunaria Dark* la nuit.

## Limites honnêtes

- **Le contenu des applis** (Dolphin, Réglages…) garde la structure des applis KDE. Le thème change couleurs, arrondis et polices, pas la mise en page des fenêtres que montrent les maquettes LunariaOS.
- **Coins arrondis en bas des fenêtres** : KWin ne rogne pas le contenu. L'effet [KDE Rounded Corners](https://github.com/matinlotfali/KDE-Rounded-Corners) le fait (à compiler, instructions sur sa page).
- **Écran de verrouillage** : il reçoit le fond *Nuages*, mais l'heure reste centrée (dans LunariaOS elle est en haut à gauche). Ça demande un thème d'écran de verrouillage dédié, possible dans une prochaine version.
- **Lanceur** : Kickoff n'a pas les filtres en pilules (« Productivity », « Games »…). Il a la recherche, les favoris et les catégories en liste.
- Le thème n'a pas pu être testé sur un vrai Plasma depuis ici : les fichiers sont validés, mais si quelque chose s'affiche mal, envoie une capture et je corrige.

## Désinstaller

Relance la commande d'installation et choisis **3) Désinstaller**, ou directement :

```bash
curl -fsSL https://raw.githubusercontent.com/noamroger/LunariaKde/main/get.sh | bash -s -- --uninstall
```

Si tu as installé à la main, lance `./uninstall.sh` dans le dossier de l'archive. La désinstallation restaure ta dernière sauvegarde, remet Breeze et supprime les fichiers Lunaria. Déconnecte-toi ensuite.

## Contenu du dépôt

```
get.sh                          menu installer / désinstaller en une ligne
install.sh / uninstall.sh       installation et retour arrière
color-schemes/                  LunariaLight.colors, LunariaDark.colors
desktoptheme/lunaria/           style Plasma : barre, popups, infobulles en verre ardoise
aurorae/Lunaria, LunariaDark/   décorations de fenêtre claire et sombre
look-and-feel/org.lunaria.*     thèmes globaux clair et sombre + disposition de la barre
wallpapers/LunariaHalo, ...     fonds d'écran 4K (Halo, Nuages, Verre)
icons/lunaria-start.svg         icône du lanceur (demi-lune)
tools/generate.py               régénère tout depuis la palette (couleurs en haut du fichier)
```

## Développement

- `main` = production. Chaque push sur `main` lance les vérifications puis, si le numéro dans `VERSION` est nouveau, publie automatiquement la release `vX.Y.Z` avec l'archive `lunaria-kde.tar.gz`.
- `dev` = travail en cours. Les vérifications (CI) tournent à chaque push.
- Pour sortir une version : travaille sur `dev`, augmente `VERSION`, puis fusionne `dev` dans `main`.
- Les couleurs, décorations et fonds se changent dans `tools/generate.py`. Après modification : `python3 tools/generate.py`, puis commite les fichiers générés (la CI vérifie qu'ils sont à jour). Les PNG des fonds se rendent depuis `tools/wallpaper-src/` (Inkscape ou un navigateur).

Ce thème n'est pas affilié à LunariaOS ni à la Dimension Team.
