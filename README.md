Tabs - A folder-style theme for Batocera and Knulli handhelds
=============================================================

Theme by NunoWired.

Every system is a colored tab in a binder: pick a tab on the home screen and its
folder opens to show the games, with covers, an info line and
RetroAchievements / favorite badges.

Made for small 16:9 screens (tested on a Trimui Smart Pro, 1280 x 720), with a 4:3 option.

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
  Most of those logos were sourced and modified by him from the work of
  [Dan Patrick](https://archive.org/details/console-logos-professionally-redrawn-plus-official-versions).
- Colored system logos (`systems/*/_inc/mainlogo.svg`, "Colored system logo" option) come from
  Retrofix Mini.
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
