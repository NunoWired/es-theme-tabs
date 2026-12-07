Tabs - A folder-style theme for Batocera and Knulli handhelds
=============================================================

Theme by NunoWired.

Every system is a colored tab in a binder: pick a tab on the home screen and its
folder opens to show the games, with covers, an info line and
RetroAchievements / favorite badges. Launching a game shows its cover on the
system's folder. The games screen can also show the games as folders, like the
home screen (see "List style" below).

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
- **List style:** how the games screen looks: the cover grid (as before) or
  folders, like the home screen. With folders, the system tab stays on the
  left, then come 3 game tabs, and the selected game opens in a folder: its
  fanart darkened as background, its logo top left, its name and info line
  below the logo, and a single media area on the right, in the cover's
  place, where its images and video take turns in a loop (cover, screenshot,
  title screen, fanart, logo and video, each for 5.5 s with a 0.5 s crossfade
  (33 s loop).
  The game artwork option chooses the cover (the loop's first image). A game
  without a video shows its screenshot in the video slot. The video has no
  sound in the folders style, and it starts playing after the video delay
  option, not when its slot shows. Up and down do not switch images of the
  same game: they move between games, as always (the theme cannot change the
  image with a key press). The slideshow loop uses the storyboard repeat
  documented in the Batocera theme docs; if the images do not rotate on
  your device, the cover stays in that spot.
- **Info line: item 1/2/3:** what goes in the line below the game name (release year,
  genre, developer, publisher, players, rating, region, times played, time played,
  last played or nothing). Empty items are skipped.
- **Folder statistics:** shows or hides the home screen lines about what was played
  (games played, most played, time played, last played).
- **System tabs:** how many extra system tabs show on the home screen to the left of
  the selected one (3, 2, 1 or 0; 3 is the current look). Fewer tabs leave more room
  for the folder; with 0 only the selected tab shows. The folder contents (system
  image and info) shift to stay centered in the folder as the tabs change.
- **Video delay on games screen**, **Animations**, **Theme screen ratio**.
- **Theme language:** see below.

Languages: English, Français, Español, Português (Brasil), Deutsch, Italiano, 日本語, 한국어
and 简体中文. The theme follows the system language (English when it is not in the list);
the "Theme language" option changes the on-screen texts. Translations live in
`tools/textos.py` (corrections are welcome) and are turned into `_inc/idiomas/*.xml` by
`tools/gerar-idiomas.py`.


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
