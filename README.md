<p align="center">
  <img src="tools/images/Update-Tabs-Theme-thumb-quadrado.png" width="360" alt="Tabs Theme square cover">
</p>

Tabs - A folder-style theme for Batocera and Knulli handhelds
=============================================================
![Version](https://img.shields.io/github/v/release/NunoWired/es-theme-tabs)
![Platform](https://img.shields.io/badge/platform-Batocera%20%7C%20Knulli-orange)
![Last commit](https://img.shields.io/github/last-commit/NunoWired/es-theme-tabs)

Version 1.0.20

Theme by NunoWired.

Think of your game library as a binder. Every system is a colored tab: pick
one on the home screen and its folder opens to show your games, with covers,
a short info line, and RetroAchievements and favorite badges. Launch a game
and its cover appears on the system's folder.

Screenshots
-----------

Real captures from a Trimui Smart Pro (1280 x 720).

![Super Nintendo grid](screenshots/01-grid-super-nintendo.png)
*Super Nintendo grid — Super Mario RPG selected, RetroAchievements badge on the cover.*

![Mega Drive home, tabs on the right](screenshots/02-home-megadrive-right-tabs.png)
*Mega Drive home screen with the tabs on the right.*

![All Games collection](screenshots/03-collection-all-games.png)
*All Games collection — 518 games.*

![Sonic video playing](screenshots/05-video-sonic.png)
*Sonic the Hedgehog video playing in the grid.*

Made for handheld screens. Tested on a Trimui Smart Pro (16:9, 1280 x 720),
with layouts for 4:3 (640 x 480) and square 1:1 (720 x 720) screens, picked
automatically.


Install and update
------------------
Everything goes through one tool: **Update Tabs Theme**. It installs the
theme, keeps it updated, and also installs and updates CoverSwap in Tools.

**First time**

1. Copy `Update.Tabs.Theme.sh` (from the repository root) to the device's
   shared folder, into `roms/tools/` — on the device that's
   `/userdata/roms/tools/`. If the entry doesn't start, set the executable
   bit once over SSH: `chmod +x /userdata/roms/tools/Update.Tabs.Theme.sh`.
2. On the device: Start > Game Settings > Update Gamelists, so
   "Update Tabs Theme" shows up in Tools. (On its first run the tool adds
   itself to `roms/tools/gamelist.xml`.)
3. Open Tools > Update Tabs Theme.

That's it. The tool finds your installed Tabs theme — or installs it from
scratch into `/userdata/themes/es-theme-tabs` if there is none, or if the
folder is broken. Deleting the theme and running the tool installs the
latest version again.

**What the tool does**

- Checks the latest release on GitHub. When there's a newer version, it
  downloads it and checks that it really is a Tabs theme of that version.
- Swaps the folders by rename, never by delete: the old folder moves aside
  to a staging folder in `/userdata/system/` and the new one moves in.
  Renaming works even while EmulationStation keeps theme files open —
  deleting the live theme doesn't work on this device (EmulationStation
  keeps one `controle.webp` open per `_inc` folder, and `/userdata` is a
  FUSE filesystem where open files cannot be deleted).
- After the move, it checks that the new `theme.xml` and `VERSION` are in
  place before reporting success, and puts the old theme back if they
  aren't. A failed update leaves the old theme intact.
- The old theme in staging moves to a holding folder
  (`/userdata/.tabs-archive/`) instead of being deleted — deleting a whole
  theme at once can freeze the device. You can delete it by hand later.
- There is no backup of the theme on the device: the theme can always be
  downloaded again from GitHub. A backup inside `/userdata/themes/` would
  become a second theme that EmulationStation might load instead of the
  new one.
- On every run it also moves any stray `<folder>.bak` left inside
  `/userdata/themes/` aside to the same holding folder, and removes its old
  traces from Ports (the entry in `roms/ports/gamelist.xml` and any old copy
  of the script in `roms/ports/`).
- On every run it also makes sure its own entry in Tools shows as
  "Update Tabs Theme", with its cover and logo: it fixes the name when
  EmulationStation created the entry from the file name, and installs
  the images from the theme.
- After a successful update it updates itself with the new
  `Update.Tabs.Theme.sh` from the release, so the next update needs no
  manual copy. From 1.0.3 on the tool updates itself.
- After the theme, it also installs or updates **CoverSwap** in Tools: it
  reads the installed CoverSwap version, checks the latest CoverSwap
  release on GitHub, and when there's a newer version — or when CoverSwap
  isn't in Tools yet — it downloads the release and installs it in Tools
  (app, launcher, images, gamelist entry), then removes the old CoverSwap
  traces from Ports. Key files, config, cache, frames and originals are
  never touched, and the iiDB key isn't handled here: you add it later
  inside the CoverSwap app (first-run assistant). The two steps are
  independent: a failure in one never stops the other, and the result
  screen reports each one separately.
- The result screen closes by itself after a few seconds. The full log is
  at `/userdata/system/tema-tabs-update.log`.
- When something was installed or updated, the tool restarts
  EmulationStation by itself a few seconds after the result screen, so the
  new theme loads and CoverSwap shows up in Tools. When everything is
  already on the latest version, it doesn't restart. The restart is
  scheduled as the very last thing the tool does (after the result screen
  and after updating itself), because the tool runs from inside
  EmulationStation. It uses Batocera's own `batocera-es-swissknife
  --restart` when available, and otherwise stops EmulationStation and lets
  its launcher start it again.
- It also keeps your RetroAchievements profile picture fresh:
  EmulationStation downloads the picture once and keeps the saved copy
  forever, so a picture changed on the RetroAchievements site never shows
  up in the theme. On every run the tool deletes the saved copy
  (`.../tmp/media.retroachievements.org/UserPic/`) and installs a small
  script that deletes it again every time EmulationStation exits (quit,
  reboot and shutdown), so the theme downloads the current picture on the
  next start. Only that one folder is deleted; nothing else in the ES tmp
  folder is touched. (The script is installed by the tool itself, so it
  appears after the first run of the 1.0.11 tool; deleting the saved copy
  never forces a restart by itself.)

The tool lives in Tools: run it again any time a new version comes out.

The updater needs no login, so the repository must stay public.

**If an update fails**

The tool says so on screen and in the log
(`/userdata/system/tema-tabs-update.log`) — it never reports success
without checking that the new `theme.xml` and `VERSION` are in place. If
EmulationStation shows a broken or empty theme after a failed update, run
the tool again: it moves a broken theme folder aside and installs the
latest version from scratch. As a last resort, download the theme from
GitHub and copy the folder to `/userdata/themes/` by hand, then restart
EmulationStation.

**Versioning**

The theme version lives in the `VERSION` file at the root of the repository
(and in the `theme.xml` header comment). Each release updates `VERSION`
together with the changes, and the release itself is cut on GitHub with the
tag `vX.Y.Z` (for example `v1.0.0`).


Theme options
-------------
In Batocera / Knulli: Main menu > User interface settings > Theme configuration.

- **Folder image:** controllers, consoles or controller silhouettes, each
  with the white logo — and controllers or consoles with the colored logo.
- **Game artwork:** 2D box, 3D box, title screen, screenshot or game logo.
- **Info line (items 1, 2 and 3):** what goes in the line below the game
  name — release year, genre, developer, publisher, players, rating,
  region, times played, time played, last played, or nothing. Empty items
  are skipped.
- **Folder statistics:** shows or hides the home screen lines about what
  you played (games played, most played, time played, last played).
- **Game count:** shows or hides the game count of each system on the home
  screen ("Total: N games"; shown is the default). Some people have only a
  few games and prefer that small number not to be shown. Hiding it also
  hides the "played of total" line, which would give the total away. The
  favorites count is not hidden: it is not the system game count. Folder
  statistics above stays as it is — it hides the four "played" lines; this
  one hides the count itself.
- **System tabs:** how many extra system tabs show on the home screen next
  to the selected one (3, 2, 1 or 0; 3 is the current look). Fewer tabs
  leave more room for the folder; with 0 only the selected tab shows. The
  folder contents (system image and info) shift to stay centered in the
  folder as the tabs change.
- **Home screen tabs:** shows or hides ALL system tabs on the home screen
  (shown is the default). When hidden, only the selected system's folder
  shows, full width, with its contents centered; **System tabs** then has
  no visible effect. Hiding the home tabs also hides the tab on the games
  screen — and on entry the tab doesn't slide out (there is no tab on the
  home screen to slide from), it simply stays hidden while the folder is
  already full width.
- **Tab side:** the system tabs can sit on the right side of the home
  screen instead of the left (left is the default). With the tabs on the
  right, the folder stays on the left, the top icons move to the left in
  the same order as on the right (clock, network, battery, percentage)
  with the same small margin from the edge, the controller/console image
  moves to the left and the system info to the right. The text itself
  doesn't move or mirror, only its position changes. The tab count (0–3)
  still applies, with the extra tabs now extending to the right of the
  selected tab; on entry the tab slides right and out of the screen,
  mirroring the left-side movement. The options to hide the tabs (home
  screen tabs, system tab on games screen) keep working in the mirrored
  layout. The tabs themselves are mirrored copies (`aba-direita.svg`,
  made by `tools/gerar-pastas.py`): their rounded corners sit on the right
  (outer) edge and the system name reads top to bottom, facing the folder.
  A system without a mirrored tab falls back to its normal tab. The
  RetroAchievements username also sits at the top right in the mirrored
  layout, immediately left of the profile picture.
- **Video delay on games screen:** how long to wait before the game video
  starts (15, 10, 5, 2 or 1 seconds, or off; 15 seconds is the default for
  new installs — users who already picked a value keep it).
- **Animations** and **Theme screen ratio**.
- **Grid columns:** how many game covers show per row on the games screen
  (1 or 3; 3 is the current look). Only odd numbers, so the selected game
  stays in the middle. With 1 only the selected game shows, large.
- **System tab on games screen:** shows or hides the vertical system tab
  on the left of the games screen (shown is the default). When hidden, the
  folder and the grid stretch to the full width and everything is centered
  on the screen, so no black void is left where the tab was; the covers
  keep the same size. On entry the tab keeps sliding left and out of the
  screen, over the left game's cover, while the folder is already full
  width from the start, so no black gap appears while the tab slides. It
  slides over the cover in both modes (tabs on the left or on the right)
  and whether the tab is shown or hidden — before, it slid under the cover
  whenever the tab was shown.
- **Rounded game covers:** the covers in the grid have rounded corners
  with the same radius as the iiDB system frames (platform_border) that
  CoverSwap pastes on framed covers, so framed and unframed covers look
  identical in the grid. The radius (0.05, a fraction of the cover side)
  is an estimate — no frame image could be measured without an iiDB key —
  so compare framed and unframed covers side by side and adjust the single
  `roundCorners` value in `theme.xml` (`gridtile.image`) if needed. The
  selected cover keeps the same radius, the tile video inherits it, and the
  "no image" icon stays square. Logos and marquees are not rounded. 3D box
  art has empty corners, so the rounding doesn't change it visibly.
- **Top right icons:** the order is clock, network, battery icon, battery
  percentage (left to right) on both screens. With the tabs on the right,
  the same icons sit at the top left, in the same order and with the same
  margin from the edge.
- **Games screen layout:** the game name and the info lines sit close to
  the bottom of the screen, and the covers are a bit smaller than in 1.0.2,
  so tall covers (for example Atari 2600) fit whole. The RetroAchievements
  and favorite badges are also a bit smaller, both the same size. In 1.0.19
  the selected cover is bigger: the selected tile has its own smaller
  padding, so a square cover grows (360 to 434 px on a 16:9 screen) while a
  tall 2:3 cover gets slightly smaller instead of being cut at the bottom;
  the side covers keep their size. On 4:3 and 1:1 screens the cover sizes
  stay as before.
- **"No cover" image:** a folder that fills its whole canvas, so the
  RetroAchievements badge and the favorite star sit on the folder instead
  of floating in empty space above it.
- **Theme language:** see below.


Collection folder images
------------------------
Each collection has its own glossy 3D image inside the folder, in the
collection's color — same style as the 3D stars of the Favorites
collection. They show with the "Folder image" option on Controller or
Console (the default is Controller); with Silhouettes the silhouette art
still shows instead.

**Main collections**

| Collection | Image | Color |
| --- | --- | --- |
| All Games | Gamepad | Slate blue-grey |
| Never Played | Hourglass | Rust brown |
| Last Played | Hourglass (green — it replaces the previous painted hourglass) | Green |
| 2 Players | Two gamepads, slightly overlapping | Purple |
| 4 Players | Four gamepads | Olive |
| Tools | Wrench (same image for the native Tools system and the Ferramentas collection) | Green |
| Ports | Game cartridge | Teal-green |
| RetroAchievements | Trophy (replaces the flat trophy art, `arte.svg`, in the Controller and Console options) | Dark blue |

**Genre collections**

25 genre collections, each with its own image in its color:

| Collection | Image | Color |
| --- | --- | --- |
| Action | Lightning bolt | Dark red |
| Adventure | Compass | Green |
| Beat 'em Up | Bare fist | Petrol blue |
| Board Games | Board game with a pawn and a die | Wood brown |
| Card Game | Fan of playing cards | Pink |
| Casual | Six-sided die | Orange |
| Fighting | Boxing glove | Magenta |
| Lightgun | Light gun | Blue-purple |
| Pinball | Classic pinball machine | Teal-green |
| Platform | Mushroom | Purple |
| Puzzle | Puzzle piece | Olive |
| Quiz | Question mark | Sky blue |
| Racing | Formula 1 car | Steel blue |
| Reflection | Mirror | Crimson |
| RPG | 20-sided die | Green |
| Shoot 'em Up | Gradius-style fighter spaceship | Purple |
| Simulation | Globe | Lime green |
| Shooter | Target with crosshair | Gold |
| Spinner Games | Rotary knob | Cyan |
| Sports | Soccer ball | Magenta |
| Strategy | Chess king | Olive green |
| Trackball Games | Trackball | Dark blue |
| Various | Gift box | Bright red |
| Vertical Arcade | Arcade joystick | Red |
| Wheel Games | Steering wheel | Green |

**Finalizados and Masterizados**

| Collection | Image | Color |
| --- | --- | --- |
| Finalizados | Laurel wreath in a U shape | Emerald green |
| Masterizados | Royal crown, slightly tilted | Vivid gold |

With Silhouettes there is no silhouette art for Finalizados and
Masterizados yet, so they show no folder image in that option.


Languages
---------
English, Français, Español, Português (Brasil), Deutsch, Italiano, 日本語, 한국어
and 简体中文. The theme follows the system language (English when it is not
in the list); the "Theme language" option changes the on-screen texts.
Translations live in `tools/textos.py` (corrections are welcome) and are
turned into `_inc/idiomas/*.xml` by `tools/gerar-idiomas.py`.


Special collections
-------------------

### "Ferramentas" collection

The theme styles a fixed collection for the tools (Ports / PortMaster games
and similar), called **Ferramentas** (Tools in English, and translated to
the other languages: its tab, folder and wrench logo are in
`auto/Ferramentas/_inc/`). The mechanism follows Retrofix Mini's
per-folder collections (a folder named after the collection with its own
logo art), adapted to Tabs' generated tabs and translated names.

The theme does NOT create the collection by itself: create it in
EmulationStation (Main menu > Game collection settings > Create new custom
collection), name it exactly **Ferramentas**, and add the games to it. The
theme then shows it as its own entry on the home screen, with the
translated name. The `collections.info` file at the theme root lists the
collection so EmulationStation gives it its own entry instead of grouping
it under "Collections".

The native **Tools** system (`roms/tools/`) has the same art as this
collection: a teal tab and folder and the white wrench logo, translated to
the 9 languages (tab and logo in `systems/tools/_inc/`, made by
`tools/gerar-pastas.py`). Before, it only had the color strip and used the
default grey folder; the collection is now complete in the 9 languages too
(Japanese, Korean and Chinese were missing).

### "Finalizados" and "Masterizados" collections

The theme styles two fixed collections for the games you finished
(Finalizados) and the games with all achievements earned (Masterizados):
**Finalizados** (Completed in English) and **Masterizados** (Mastered in
English), translated to the other languages — their tab, folder and logo
are in `auto/Finalizados/_inc/` and `auto/Masterizados/_inc/`. The
mechanism is the same as the "Ferramentas" collection above.

The theme does NOT create the collections by itself: create each one in
EmulationStation (Main menu > Game collection settings > Create new custom
collection), name it exactly **Finalizados** and **Masterizados**, and add
the games to it. The theme then shows each as its own entry on the home
screen, with the translated name. The `collections.info` file at the theme
root lists both collections so EmulationStation gives them their own
entries instead of grouping them under "Collections".

Each collection has its own glossy 3D image inside the folder (see the
table above): a laurel wreath in a U shape (Finalizados, emerald green)
and a royal crown, slightly tilted as if about to crown the viewer
(Masterizados, vivid gold).


Based on
--------
Tabs started as a modification of [Retrofix Mini](https://github.com/20GotoTen/es-theme-retrofix-mini)
by 20GotoTen, licensed under CC BY-NC-SA 4.0. The layout, artwork and screens were redesigned;
the fonts and part of the theme structure come from it.


Credits
-------
- Monochrome system logos (`systems/*/_inc/logo-branco.svg` and `auto/*/_inc/logo-branco.svg`,
  shown on the home screen folders) are taken unmodified from the
  [art-book-next](https://github.com/anthonycaccese/art-book-next-es) theme by Anthony Caccese,
  licensed under [CC BY-NC-SA](https://creativecommons.org/licenses/by-nc-sa/2.0/).
  The black Pokemon Mini logo (`systems/pokemini/_inc/logo-preto.svg`) was derived from it
  by inverting its grayscale colors.
  For some of the logos added later from the Knulli system list, the millimeter/point sizes
  were removed (the viewBox is kept) and the text styles were turned into plain white fills,
  so they draw the same in EmulationStation; the drawings are unchanged.
  Systems with no logo in that theme show their name instead (made by `tools/gerar-pastas.py`).
  Most of those logos were sourced and modified by him from the work of
  [Dan Patrick](https://archive.org/details/console-logos-professionally-redrawn-plus-official-versions).
- Colored system logos (`systems/*/_inc/mainlogo.svg`, "...colored logo" folder options) come from
  Retrofix Mini, except Pokemon Mini and the All Games collection, whose colored logos were
  made for this theme by recoloring the art-book-next white logos above.
- System controller images (`systems/*/_inc/controle.webp` and
  `_inc/pastas/controle-padrao.webp`) are taken unmodified from the
  [iconic-es](https://github.com/Delgan/iconic-es) theme by Delgan, released under
  [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).
- The 3D collection images (`auto/auto-allgames/`, `auto/auto-neverplayed/`,
  `auto/auto-at2players/`, `auto/auto-at4players/` and
  `auto/auto-retroachievements/_inc/controle.webp`, `systems/tools/_inc/controle.webp`,
  `systems/ports/_inc/controle.webp` and the copy in `auto/Ferramentas/_inc/`) were
  made for this theme.
- Controller line art (`systems/*/_inc/silhueta.svg`, `auto/*/_inc/silhueta.svg`, "Controller
  silhouettes" option) is taken from the [Carbon](https://github.com/fabricecaruso/es-theme-carbon)
  theme by Rookervik (Eric Hettervik), based on "simple" by Nils Bonenberger, licensed under
  CC BY-NC-SA. Change: the fully transparent gradient of the Mega Drive and MSU-MD drawings was removed.
- Console images (`systems/*/_inc/console.webp`) are taken from the
  [Neutral](https://github.com/Mattersons/es-theme-neutral) theme by Mattersons (based on Carbon
  by Fabrice Caruso), licensed under CC BY-NC-SA 4.0. Changes: cropped, resized and converted to WebP.
- Main menu icons (`_inc/menu/*.svg`) are taken unmodified from the
  [art-book-next](https://github.com/anthonycaccese/art-book-next-es) theme by Anthony Caccese,
  licensed under CC BY-NC-SA.
  The plane mode, manual and netplay icons (`menu-icon-planemode.svg`, `menu-icon-manual.svg`,
  `menu-icon-netplay.svg`) were made for this theme.
- Font: [Red Hat Display](https://github.com/RedHatOfficial/RedHatFont), SIL Open Font License 1.1.
- Japanese, Korean and Chinese collection tabs and logos are outlines generated from
  [Noto Sans JP/KR/SC](https://fonts.google.com/noto) (SIL Open Font License 1.1);
  the fonts themselves are not included.
- The trophy in the RetroAchievements badge, the RetroAchievements collection art
  (`auto/auto-retroachievements/_inc/arte.svg`) and its logos is the Material Design
  "emoji_events" icon by Google, Apache License 2.0. The wrench in the Ferramentas
  collection logos (`auto/Ferramentas/_inc/logo-branco*.svg`) is the Material Design
  "build" icon by Google, Apache License 2.0.
- Tabs, folders and logo (`tools/gerar-pastas.py`) were made for this theme.
- The camera line art of the Screenshots gallery (`systems/imageviewer/_inc/silhueta.svg`) was
  made for this theme, in the style of the Carbon drawings.
- Sounds (`_inc/sound/*.wav`) were made for this theme (`tools/gerar-sons.py`).


Notice
------
- All system logos, game artwork, screenshots and trademarks are copyright of their respective owners.
- Commercial distribution is prohibited.
- The inclusion of this theme in "all-in-one" or "preloaded" distributions is prohibited.


Licence
-------
**Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0)**
https://creativecommons.org/licenses/by-nc-sa/4.0/

![Creative Commons Licence](https://i.creativecommons.org/l/by-nc-sa/4.0/88x31.png "Creative Commons Licence")

Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International Public License

You are free to:

- **Share:** copy and redistribute the material in any medium or format
- **Adapt:** remix, transform, and build upon the material

**Under the following terms:**

**Attribution:** You must give appropriate credit, provide a link to the license, and indicate if
changes were made. You may do so in any reasonable manner, but not in any way that suggests the
licensor endorses you or your use.

**NonCommercial:** You may not use the material for commercial purposes.

**ShareAlike:** If you remix, transform, or build upon the material, you must distribute your
contributions under the same license as the original.

No additional restrictions — You may not apply legal terms or technological measures that legally
restrict others from doing anything the license permits.
