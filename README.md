Tabs - A folder-style theme for Batocera and Knulli handhelds
=============================================================
Version 1.0.0

Theme by NunoWired.

Every system is a colored tab in a binder: pick a tab on the home screen and its
folder opens to show the games, with covers, an info line and
RetroAchievements / favorite badges. Launching a game shows its cover on the
system's folder.

<!-- Screenshots: put device captures in screenshots/ and uncomment.
| Home screen | Games screen | Launching a game |
| --- | --- | --- |
| ![Home screen](screenshots/home.png) | ![Games screen](screenshots/games.png) | ![Launching a game](screenshots/launch.png) |
-->

Made for handheld screens: tested on a Trimui Smart Pro (16:9, 1280 x 720), with
layouts for 4:3 (640 x 480) and square 1:1 (720 x 720) screens, picked automatically.


Theme options
-------------
In Batocera / Knulli: Main menu > User interface settings > Theme configuration.

- **Folder image:** controllers, consoles or controller silhouettes, each with the white
  logo, and controllers or consoles with the colored logo.
- **Game artwork:** 2D box, 3D box, title screen, screenshot or game logo.
- **Info line: item 1/2/3:** what goes in the line below the game name (release year,
  genre, developer, publisher, players, rating, region, times played, time played,
  last played or nothing). Empty items are skipped.
- **Folder statistics:** shows or hides the home screen lines about what was played
  (games played, most played, time played, last played).
- **System tabs:** how many extra system tabs show on the home screen to the left of
  the selected one (3, 2, 1 or 0; 3 is the current look). Fewer tabs leave more room
  for the folder; with 0 only the selected tab shows. The folder contents (system
  image and info) shift to stay centered in the folder as the tabs change.
- **Video delay on games screen:** how long to wait before the game video starts
  (1, 2, 5, 10 or 15 seconds, or off; 5 seconds is the default). **Animations**,
  **Theme screen ratio**.
- **Grid columns:** how many game covers show per row on the games screen (1, 3 or
  5; 3 is the current look). Only odd numbers, so the selected game stays in the
  middle. With 1 only the selected game shows, large; with 5 five games show,
  smaller.
- **Game counter:** the games screen shows the total number of games in the system
  at the top center, on the same row as the RetroAchievements user name
  ("Total: 50 games", "Total: 1 game"), in the theme language. Only the total:
  the current game number does not exist in Batocera's theme variables.
- **Game and system logos:** on the games screen, the system's colored logo shows
  under the game on the left, and the selected game's logo under the game on the
  right, in the strip between the covers and the game name. The game logo only
  shows when the game has one; the system logo falls back to the white logo when
  there is no colored one. With 1 column they sit where the side games
  would be (the 3-column positions); with 5 columns there is only one of
  each, both at the 3-column size: the system logo centered between columns
  1 and 2, the game logo centered between columns 4 and 5.
- **Selected cover:** the selected cover is a bit larger than before (zoom 1.55
  instead of 1.45).
- Games without artwork (and empty collections) show a dark grey folder with a
  small controller, instead of the white folder outline.
- **Theme language:** see below.

Languages: English, Français, Español, Português (Brasil), Deutsch, Italiano, 日本語, 한국어
and 简体中文. The theme follows the system language (English when it is not in the list);
the "Theme language" option changes the on-screen texts. Translations live in
`tools/textos.py` (corrections are welcome) and are turned into `_inc/idiomas/*.xml` by
`tools/gerar-idiomas.py`.


Versioning and updates
----------------------
The theme version lives in the `VERSION` file at the root of the repository
(and in the `theme.xml` header comment). Each release updates `VERSION`
together with the changes, and the release itself is cut on GitHub with the
tag `vX.Y.Z` (for example `v1.0.0`).

To update the theme on the device, use the **Update Tabs Theme** port:

1. Copy `Update.Tabs.Theme.sh` (from the repository root) to the device's
   shared folder, folder `roms/ports/` — on the device it is
   `/userdata/roms/ports/`. If the entry does not start, set the executable
   bit once over SSH: `chmod +x /userdata/roms/ports/Update.Tabs.Theme.sh`.
2. On the device: Start > Game Settings > Update Gamelists, so the
   "Update Tabs Theme" entry shows up in Ports. (On its first run the port
   also adds itself to `roms/ports/gamelist.xml`.)
3. Open Ports > Update Tabs Theme. It finds the installed Tabs theme,
   checks the latest release on GitHub and, when there is a newer version,
   downloads it, checks that it really is a Tabs theme of that version,
   keeps a backup of the old theme (`<folder>.bak`) and swaps the folders.
   The result screen closes by itself after a few seconds; the full log is
   at `/userdata/system/tema-tabs-update.log`. The port stays in Ports:
   run it again any time a new version comes out.
4. After an update, restart EmulationStation from its menu so the new
   theme loads.

The port needs no login, so the repository must stay public.


Based on
--------
Tabs started as a modification of [Retrofix Mini](https://github.com/20GotoTen/es-theme-retrofix-mini)
by 20GotoTen, licensed under CC BY-NC-SA 4.0. The layout, artwork and screens were redesigned;
the fonts and part of the theme structure come from it.


Credits:
--------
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
  "emoji_events" icon by Google, Apache License 2.0.
- Tabs, folders and logo (`tools/gerar-pastas.py`) were made for this theme.
- The camera line art of the Screenshots gallery (`systems/imageviewer/_inc/silhueta.svg`) was
  made for this theme, in the style of the Carbon drawings.
- Sounds (`_inc/sound/*.wav`) were made for this theme (`tools/gerar-sons.py`).


Notice:
-------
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
