"""Generates the tabs and folder bodies of the home screen (systems).

Usage:  python tools/gerar-pastas.py      (needs the fonttools package)

For each system in the SISTEMAS table it creates, in the system's _inc folder:
  aba.svg    narrow, tall tab in the system color, with the name rotated
             (read from bottom to top, like a book spine)
  aba-direita.svg  same tab rotated 180 degrees around its center (38.5,
             360), for the "Tabs side: Right" mode: the rounded corners
             move to the outer (right) edge, the dark stripe to the inner
             (left) edge, and the name reads top to bottom, facing into
             the theme. Every aba*.svg gets its aba-direita*.svg mirror
             (aba.svg, aba-<lang>.svg and aba-padrao.svg alike).
  pasta.svg  body of the selected system's folder, in the same color
  pasta-aberta.svg  wider body, for the games screen (open folder)
It also creates _inc/pastas/aba-padrao.svg and pasta-padrao.svg, used by
systems that are not in the table, and _inc/assets/logo-tabs.svg.
Collections (tools/textos.py, ABAS): aba-<lang>.svg with the translated name, and
logo-branco-<lang>.svg (star + "Favorites") for auto-favorites, (trophy +
"RetroAchievements") for auto-retroachievements, (wrench + "Ferramentas") for
auto/Ferramentas, (chip + "Emulators") for the native Emulators system
(systems/emulators, deep violet #512a84) and (picture + "Screenshots") for
the native Screenshots system (systems/imageviewer, green #308847);
logo-branco.svg is the English one.
The native Tools system
(systems/tools) gets the same teal and translated wrench art as the Ferramentas
collection, so it does not keep the default grey folder.
Japanese, Korean and Chinese use Noto Sans JP/KR/SC Bold (OFL license), only to
generate the outlines: put the static .ttf files in the folder named by the
FONTES_CJK environment variable (NotoSans-jp-Bold.ttf, NotoSans-kr-Bold.ttf,
NotoSans-sc-Bold.ttf). Without it, those languages are not generated again
(the existing files are kept).
Names become outlines (path): EmulationStation does not draw <text> in SVG.
Sizes in pixels of a 1280 x 720 (16:9) screen.
"""
import os
import re
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fonte import Fonte  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTE = os.path.join(RAIZ, '_inc', 'fonts', 'RedHatDisplay-Bold.ttf')

ABA_L, ABA_A = 77, 720      # 0.06 x 1.0 of the screen
PASTA_L, PASTA_A = 973, 720  # 0.76 x 1.0 of the screen (closed folder, home screen)
ABERTA_L = 1203              # 0.94 x 1.0 of the screen (open folder, games screen)
RAIO = 12

BRANCO, ESCURO = '#ffffff', '#1e1e1e'
# folder: (name on the tab, folder color, text color)
SISTEMAS = {
    'systems/atari2600':    ('Atari 2600',           '#8a5a2b', BRANCO),
    'systems/wonderswan':   ('WonderSwan',           '#1f6fb2', BRANCO),
    'systems/pcengine':     ('PC Engine',            '#e07b00', BRANCO),
    'systems/nes':          ('NES',                  '#c4161c', BRANCO),
    'systems/gb':           ('Game Boy',             '#6f7f32', BRANCO),
    'systems/snes':         ('Super Nintendo',       '#5b3e8f', BRANCO),
    'systems/n64':          ('Nintendo 64',          '#2b8a3e', BRANCO),
    'systems/gbc':          ('Game Boy Color',       '#00999a', BRANCO),
    'systems/gba':          ('Game Boy Advance',     '#4b3f9e', BRANCO),
    'systems/pokemini':     ('Pokémon Mini',         '#f2c200', ESCURO),
    'systems/mastersystem': ('Master System',        '#c8102e', BRANCO),
    'systems/megadrive':    ('Mega Drive',           '#1d4fa0', BRANCO),
    'systems/gamegear':     ('Game Gear',            '#3a3a3a', BRANCO),
    'systems/segacd':       ('Mega CD',              '#4a6fa5', BRANCO),
    'systems/saturn':       ('Saturn',               '#3b4a8c', BRANCO),
    'systems/ngpc':         ('Neo Geo Pocket Color', '#00428a', BRANCO),
    'systems/psx':          ('PlayStation',          '#5f6b7a', BRANCO),
    'systems/psp':          ('PSP',                  '#222831', BRANCO),
    'auto/auto-allgames':   ('Todos os Jogos',       '#455a64', BRANCO),
    # Dark text on the golden folder, like Pokémon Mini and Masterizados:
    # white was hard to read on #b8901e.
    'auto/auto-favorites':  ('Favoritos',            '#b8901e', ESCURO),
    'auto/auto-retroachievements': ('Conquistas Retrô', '#1d3f73', BRANCO),
    # Fixed collection for the tools (Ports / PortMaster games and similar):
    # a custom collection the user creates in EmulationStation with this name
    # (see collections.info at the theme root).
    'auto/Ferramentas':     ('Ferramentas',          '#00796b', BRANCO),
    # Fixed collections the user creates in EmulationStation with these names
    # (see collections.info at the theme root): games the player has beaten
    # (Finalizados) and games with all achievements earned (Masterizados).
    # Colors chosen for this version, distinct from every faixa already in
    # the theme. See tools/textos.py ABAS for the translated names.
    'auto/Finalizados':     ('Finalizados',          '#009e60', BRANCO),
    # Dark text on the golden folder, like Pokémon Mini: white was hard
    # to read on #e8a90c.
    'auto/Masterizados':    ('Masterizados',         '#e8a90c', ESCURO),
    # New genre collections (1.0.17): colors chosen for this version, distinct
    # from every faixa already in the theme. The ES genre key is the folder
    # name (auto-<key>); see tools/textos.py ABAS for the translated names.
    'auto/auto-casual':       ('Casual',               '#c75b1e', BRANCO),
    'auto/auto-playingcards': ('Card Game',            '#c2185b', BRANCO),
    'auto/auto-quiz':         ('Quiz',                 '#1e88d6', BRANCO),
    'auto/auto-simulation':   ('Simulation',           '#7cb342', BRANCO),
    'auto/auto-various':      ('Various',              '#e53935', BRANCO),
    'auto/auto-board':        ('Board Games',          '#795548', BRANCO),
}
PADRAO = ('', '#5a5f66', BRANCO)

fonte = Fonte(FONTE)
FONTES_CJK = os.environ.get('FONTES_CJK', '')
ARQ_CJK = {'ja': 'NotoSans-jp-Bold.ttf', 'ko': 'NotoSans-kr-Bold.ttf', 'zh': 'NotoSans-sc-Bold.ttf'}

def fonte_do_idioma(codigo):
    """Font for the language, or None if the CJK font is not available."""
    if codigo not in ARQ_CJK:
        return fonte
    caminho = os.path.join(FONTES_CJK, ARQ_CJK[codigo])
    return Fonte(caminho) if FONTES_CJK and os.path.exists(caminho) else None

def nome_girado(texto, tamanho, cor, f=fonte):
    """Horizontal name, rotated -90 degrees and centered on the tab."""
    if not texto:
        return ''
    while f.largura(texto, tamanho) > ABA_A - 80 and tamanho > 16:
        tamanho -= 1
    d = f.contorno(texto, tamanho, -f.largura(texto, tamanho) / 2, f.cap * tamanho / f.upm / 2)
    return (f'<g transform="translate({ABA_L / 2 - 3} {ABA_A / 2}) rotate(-90)">'
            f'<path d="{d}" fill="{cor}"/></g>')

def aba(nome, cor, cor_texto, f=fonte):
    r = RAIO
    forma = (f'M{r} 0 H{ABA_L} V{ABA_A} H{r} Q0 {ABA_A} 0 {ABA_A - r} V{r} Q0 0 {r} 0 Z')
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{ABA_L}" height="{ABA_A}" viewBox="0 0 {ABA_L} {ABA_A}">
  <path d="{forma}" fill="{cor}"/>
  <rect x="{ABA_L - 7}" y="0" width="7" height="{ABA_A}" fill="#000000" fill-opacity="0.22"/>
  {nome_girado(nome, 30, cor_texto, f)}
</svg>
'''

def aba_direita(nome, cor, cor_texto, f=fonte):
    """Mirror of aba(): the same tab rotated 180 degrees around its center
    (38.5, 360), for the "Tabs side: Right" mode. Wraps the output of aba()
    in <g transform="rotate(180 38.5 360)">...</g> by textual insertion, so
    the inner content stays byte-identical to the normal tab."""
    svg = aba(nome, cor, cor_texto, f)
    i = svg.index('>', svg.index('<svg')) + 1
    j = svg.rindex('</svg>')
    return (svg[:i] + '\n  <g transform="rotate(180 38.5 360)">' + svg[i:j]
            + '  </g>\n' + svg[j:])

def pasta(cor, largura=PASTA_L):
    r = RAIO * 2
    forma = (f'M0 0 H{largura - r} Q{largura} 0 {largura} {r} V{PASTA_A - r} '
             f'Q{largura} {PASTA_A} {largura - r} {PASTA_A} H0 Z')
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{largura}" height="{PASTA_A}" viewBox="0 0 {largura} {PASTA_A}">
  <path d="{forma}" fill="{cor}"/>
</svg>
'''

def grava(caminho, conteudo):
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    with open(caminho, 'w', encoding='utf-8', newline='') as f:
        f.write(conteudo)

# Every other folder in systems/ and auto/ gets a tab too: name from
# tools/sistemas.py (systems) or tools/textos.py ABAS (collections, English on
# aba.svg), color spread around the color wheel (golden angle) so neighbors differ.
import colorsys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sistemas import NOMES, NOVOS  # noqa: E402
from textos import ABAS as _ABAS  # noqa: E402

def cor_gerada(i):
    r, g, b = colorsys.hls_to_rgb(((i * 137.508) % 360) / 360, 0.36, 0.48)
    return '#%02x%02x%02x' % (round(r * 255), round(g * 255), round(b * 255))

TODOS = dict(SISTEMAS)
# Systems in NOVOS come last, so adding them does not change the other colors.
outros = sorted([f'systems/{d}' for d in os.listdir(os.path.join(RAIZ, 'systems'))
                 if d not in NOVOS] +
                [f'auto/{d}' for d in os.listdir(os.path.join(RAIZ, 'auto'))])
outros += sorted(f'systems/{d}' for d in NOVOS if os.path.isdir(os.path.join(RAIZ, 'systems', d)))
NOMES = {**NOMES, **NOVOS}
for i, p in enumerate(q for q in outros if q not in SISTEMAS):
    nome = NOMES.get(p.split('/', 1)[1]) or (_ABAS[p][0] if p in _ABAS else p.split('/', 1)[1])
    TODOS[p] = (nome, cor_gerada(i), BRANCO)

# Native Tools system: same teal as the Ferramentas collection (#00796b),
# instead of a generated color — so the system does not keep a green folder
# while the collection is teal. Overridden here, after the enumeration, so
# no other folder's generated color changes.
TODOS['systems/tools'] = ('Tools', '#00796b', BRANCO)

# Native Emulators system: its own deep violet (#512a84), instead of a
# generated color. Overridden here, after the enumeration, so no other
# folder's generated color changes.
TODOS['systems/emulators'] = ('Emulators', '#512a84', BRANCO)

# Native Screenshots system (imageviewer): its current green (#308847, the
# color it already had) fixed as its own, instead of a generated color that
# could shift if folders are added. Overridden here, after the enumeration,
# so no other folder's generated color changes.
TODOS['systems/imageviewer'] = ('Screenshots', '#308847', BRANCO)

for pasta_sis, (nome, cor, cor_texto) in TODOS.items():
    base = os.path.join(RAIZ, pasta_sis, '_inc')
    grava(os.path.join(base, 'aba.svg'), aba(nome, cor, cor_texto))
    grava(os.path.join(base, 'aba-direita.svg'), aba_direita(nome, cor, cor_texto))
    grava(os.path.join(base, 'pasta.svg'), pasta(cor))
    grava(os.path.join(base, 'pasta-aberta.svg'), pasta(cor, ABERTA_L))
nome, cor, cor_texto = PADRAO
grava(os.path.join(RAIZ, '_inc', 'pastas', 'aba-padrao.svg'), aba(nome, cor, cor_texto))
grava(os.path.join(RAIZ, '_inc', 'pastas', 'aba-padrao-direita.svg'), aba_direita(nome, cor, cor_texto))
grava(os.path.join(RAIZ, '_inc', 'pastas', 'pasta-padrao.svg'), pasta(cor))
grava(os.path.join(RAIZ, '_inc', 'pastas', 'pasta-aberta-padrao.svg'), pasta(cor, ABERTA_L))


# "Tabs" logo (loading screens): one tab per system, in the table colors,
# and the theme name below (as outlines, no <text>).
def texto_path(texto, tamanho, x0, base, cor):
    d = fonte.contorno(texto, tamanho, x0 - fonte.largura(texto, tamanho) / 2, base)
    return f'<path d="{d}" fill="{cor}"/>'

def logo():
    cores = [cor for _, cor, _ in SISTEMAS.values()]
    lb, gap, alt, r = 24, 4, 140, 6
    w = len(cores) * (lb + gap) - gap
    abas = ''.join(
        f'<path d="M{i * (lb + gap)} {alt} V{r} Q{i * (lb + gap)} 0 {i * (lb + gap) + r} 0 '
        f'H{i * (lb + gap) + lb - r} Q{i * (lb + gap) + lb} 0 {i * (lb + gap) + lb} {r} V{alt} Z" fill="{c}"/>'
        for i, c in enumerate(cores))
    h = alt + 150
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">\n'
            f'  {abas}\n  {texto_path("Tabs", 130, w / 2, h - 18, "#ffffff")}\n</svg>\n')

grava(os.path.join(RAIZ, '_inc', 'assets', 'logo-tabs.svg'), logo())

# Systems with no logo at all, white or colored (none in the themes we take
# logos from):
# the name in white, so the folder is not left without a title. Only written
# when logo-branco.svg is missing; a real logo saved there replaces it.
def logo_texto(nome):
    tamanho = 30
    larg = fonte.largura(nome, tamanho) + 4
    d = fonte.contorno(nome, tamanho, 2, 30)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {larg:.1f} 40">\n'
            f'  <!-- No logo available: the system name, made by tools/gerar-pastas.py -->\n'
            f'  <path d="{d}" fill="#ffffff"/>\n</svg>\n')

for pasta_sis, (nome, _, _) in TODOS.items():
    destino = os.path.join(RAIZ, pasta_sis, '_inc', 'logo-branco.svg')
    colorido = os.path.join(RAIZ, pasta_sis, '_inc', 'mainlogo.svg')
    if pasta_sis.startswith('systems/') and not os.path.exists(destino) and not os.path.exists(colorido):
        grava(destino, logo_texto(nome))
        print('text logo:', pasta_sis)

# Image for games without artwork (and for the "no entries found" placeholder):
# a plain empty folder drawn in translucent white lines, cover-shaped, so it
# sits quietly on any folder color.
def sem_imagem():
    # Dark folder with a big clear gamepad (plus D-pad, 4 buttons in a
    # diamond, shoulder buttons): unmistakably a controller, not glasses.
    # Same drawing as _inc/images/sem-imagem.svg; keep both in sync.
    # The folder fills the canvas edge to edge on purpose: the tile code
    # puts the RetroAchievements badge on the top-right corner of the
    # drawn image and the Favorites star on the top-left, so a folder
    # with big transparent margins would leave both badges floating in
    # empty space. Here the visible top corners of the folder are the
    # corners of the canvas (give or take the stroke), so both badges
    # sit on the folder, exactly like on a real cover.
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="300" height="400" viewBox="0 0 300 400">\n'
        "  <!-- Games without artwork (and empty collections): a folder in the theme's\n"
        '       dark greys, with a big clear gamepad in the middle.\n'
        '       The pad is unmistakable: a plus-shaped D-pad on the left, four buttons in\n'
        '       a diamond on the right, shoulder buttons on top, all inside one body\n'
        '       outline. Made by hand (tools/gerar-pastas.py keeps the same drawing in\n'
        '       its sem_imagem(), so regenerating the folders does not bring back the\n'
        '       old one).\n'
        '       The folder fills the canvas edge to edge on purpose: the tile code\n'
        '       puts the RetroAchievements badge on the top-right corner of the drawn\n'
        '       image and the Favorites star on the top-left, so a folder with big\n'
        '       transparent margins would leave both badges floating in empty space.\n'
        '       Here the visible top corners of the folder are the corners of the\n'
        '       canvas (give or take the stroke), so both badges sit on the folder,\n'
        '       exactly like on a real cover. Same viewBox as before (300x400). -->\n'
        '  <defs>\n'
        '    <linearGradient id="fundo" x1="0" y1="0" x2="0" y2="1">\n'
        '      <stop offset="0" stop-color="#3a3a3e"/>\n'
        '      <stop offset="1" stop-color="#2e2e31"/>\n'
        '    </linearGradient>\n'
        '  </defs>\n'
        '  <!-- Folder body, edge to edge -->\n'
        '  <g fill="url(#fundo)" stroke="#ffffff" stroke-opacity="0.18" stroke-width="6" stroke-linejoin="round">\n'
        '    <path d="M4 20 V14 Q4 8 10 8 H290 Q296 8 296 14 V384 Q296 394 286 394 H14 Q4 394 4 384 Z"/>\n'
        '  </g>\n'
        '  <!-- Tab flap, top-left, slightly lighter, with the front-face line -->\n'
        '  <path d="M16 8 H110 Q118 8 122 14 L132 38 H16 Z" fill="#454549" stroke="#ffffff" stroke-opacity="0.18" stroke-width="4" stroke-linejoin="round"/>\n'
        '  <path d="M132 38 H296" fill="none" stroke="#ffffff" stroke-opacity="0.12" stroke-width="4"/>\n'
        '  <!-- Gamepad: body, shoulders, D-pad (plus), 4 buttons (diamond), start/select -->\n'
        '  <g fill="#ffffff" fill-opacity="0.55">\n'
        '    <!-- shoulder buttons -->\n'
        '    <rect x="104" y="166" width="36" height="10" rx="5"/>\n'
        '    <rect x="172" y="166" width="36" height="10" rx="5"/>\n'
        '    <!-- D-pad: a plus, not a circle -->\n'
        '    <rect x="98" y="200" width="14" height="42" rx="3"/>\n'
        '    <rect x="84" y="214" width="42" height="14" rx="3"/>\n'
        '    <!-- 4 buttons in a diamond -->\n'
        '    <circle cx="200" cy="203" r="8"/>\n'
        '    <circle cx="218" cy="221" r="8"/>\n'
        '    <circle cx="200" cy="239" r="8"/>\n'
        '    <circle cx="182" cy="221" r="8"/>\n'
        '    <!-- start / select -->\n'
        '    <circle cx="150" cy="206" r="3.5"/>\n'
        '    <circle cx="168" cy="206" r="3.5"/>\n'
        '  </g>\n'
        '  <rect x="58" y="178" width="184" height="84" rx="32" fill="none" stroke="#ffffff" stroke-opacity="0.55" stroke-width="6"/>\n'
        '</svg>\n'
    )

grava(os.path.join(RAIZ, '_inc', 'images', 'sem-imagem.svg'), sem_imagem())
print(f'{len(TODOS)} folders ({len(SISTEMAS)} with their own color) + default + logo')

# Translated versions of the collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from textos import CODIGOS, ABAS  # noqa: E402

# Star (same points as _inc/images/estrela.svg), 100 x 100, scaled down in the logo
ESTRELA = ('<g transform="translate(7 7.5) scale(0.26)"><path d="M50.00 2.00 L61.76 33.82 '
           'L95.65 35.17 L69.02 56.18 L78.21 88.83 L50.00 70.00 L21.79 88.83 L30.98 56.18 '
           'L4.35 35.17 L38.24 33.82 Z" fill="#ffffff"/></g>')

# Trophy (Material Design "emoji_events" icon, Apache 2.0), 24 x 24, for RetroAchievements
TROFEU = ('<g transform="translate(6 6) scale(1.17)"><path d="M19 5h-2V3H7v2H5c-1.1 0-2 .9-2 2v1c0 2.55 1.92 4.63 4.39 4.94.63 1.5 1.98 2.63 3.61 2.96V19H7v2h10v-2h-4v-3.1c1.63-.33 2.98-1.46 3.61-2.96C19.08 12.63 21 10.55 21 8V7c0-1.1-.9-2-2-2zM5 8V7h2v3.82C5.84 10.4 5 9.3 5 8zm14 0c0 1.3-.84 2.4-2 2.82V7h2v1z" fill="#ffffff"/></g>')

# Wrench (Material Design "build" icon, Apache 2.0), 24 x 24, for Ferramentas
CHAVE = ('<g transform="translate(6 6) scale(1.17)"><path d="M22.7 19l-9.1-9.1c.9-2.3.4-5-1.5-6.9-2-2-5-2.4-7.4-1.3L9 6 '
         '6 9 1.6 4.7C.4 7.1.9 10.1 2.9 12.1c1.9 1.9 4.6 2.4 6.9 1.5l9.1 9.1c.4.4 1 .4 1.4 0l2.3-2.3c.5-.4.5-1.1.1-1.4z" '
         'fill="#ffffff"/></g>')

# Chip (Material Design "memory" icon, Apache 2.0), 24 x 24, for Emulators
CHIP = ('<g transform="translate(6 6) scale(1.17)"><path d="M15 9H9v6h6V9zm-2 4h-2v-2h2v2zm8-2V9h-2V7c0-1.1-.9-2-2-2h-2V3h-2v2h-2V3H9v2H7c-1.1 0-2 .9-2 2v2H3v2h2v2H3v2h2v2c0 1.1.9 2 2 2h2v2h2v-2h2v2h2v-2h2c1.1 0 2-.9 2-2v-2h2v-2h-2v-2h2zm-4 6H7V7h10v10z" '
        'fill="#ffffff"/></g>')

# Picture (Material Design "image" icon, Apache 2.0), 24 x 24, for Screenshots
IMAGEM = ('<g transform="translate(6 6) scale(1.17)"><path d="M21 19V5c0-1.1-.9-2-2-2H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2z'
          'M8.5 13.5l2.5 3.01L14.5 12l4.5 6H5l3.5-4.5z" fill="#ffffff"/></g>')

def logo_icone(nome, f, icone=None, comentario='Favorites collection', cor='#ffffff'):
    """Icon (star by default) + name, in italics, in the given color
    (white, except Favorites: dark, to read on its golden folder)."""
    tamanho = 22
    larg = 40 + f.largura(nome, tamanho) + 8
    d = f.contorno(nome, tamanho, 0, 0)
    icone = icone or ESTRELA.replace('#ffffff', cor)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {larg:.1f} 40">\n'
            f'  <!-- {comentario} -->\n  {icone}\n'
            f'  <g transform="translate(40 27.5) skewX(-10)"><path d="{d}" fill="{cor}"/></g>\n</svg>\n')

def logo_favoritos(nome, f):
    # Dark star and name: white was hard to read on the golden folder.
    return logo_icone(nome, f, cor=ESCURO)

# RetroAchievements collection art (folder image): golden trophy in a badge,
# like the RetroAchievements badge on the covers
def arte_conquistas():
    estrelas = ''.join(
        f'<path transform="translate({x} {y}) scale({s})" d="M0 -10 L2.4 -3.1 L9.5 -3.1 L3.8 1.2 '
        f'L5.9 8.1 L0 3.9 L-5.9 8.1 L-3.8 1.2 L-9.5 -3.1 L-2.4 -3.1 Z" fill="#ffe08a"/>'
        for x, y, s in ((120, 150, 1.6), (480, 140, 2.0), (500, 430, 1.3), (95, 420, 1.1)))
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="600" height="600" viewBox="0 0 600 600">\n'
            f'  <!-- RetroAchievements collection, made by tools/gerar-pastas.py -->\n'
            f'  <circle cx="300" cy="300" r="250" fill="#0b1a33" fill-opacity="0.85"/>\n'
            f'  <circle cx="300" cy="300" r="225" fill="none" stroke="#f5c542" stroke-width="18"/>\n'
            f'  <circle cx="300" cy="300" r="196" fill="none" stroke="#f5c542" stroke-opacity="0.35" stroke-width="4"/>\n'
            f'  <path transform="translate(156 150) scale(12)" d="M19 5h-2V3H7v2H5c-1.1 0-2 .9-2 2v1c0 2.55 1.92 4.63 4.39 4.94.63 1.5 1.98 2.63 3.61 2.96V19H7v2h10v-2h-4v-3.1c1.63-.33 2.98-1.46 3.61-2.96C19.08 12.63 21 10.55 21 8V7c0-1.1-.9-2-2-2zM5 8V7h2v3.82C5.84 10.4 5 9.3 5 8zm14 0c0 1.3-.84 2.4-2 2.82V7h2v1z" fill="#b8860b"/>\n'
            f'  <path transform="translate(150 144) scale(12)" d="M19 5h-2V3H7v2H5c-1.1 0-2 .9-2 2v1c0 2.55 1.92 4.63 4.39 4.94.63 1.5 1.98 2.63 3.61 2.96V19H7v2h10v-2h-4v-3.1c1.63-.33 2.98-1.46 3.61-2.96C19.08 12.63 21 10.55 21 8V7c0-1.1-.9-2-2-2zM5 8V7h2v3.82C5.84 10.4 5 9.3 5 8zm14 0c0 1.3-.84 2.4-2 2.82V7h2v1z" fill="#f5c542"/>\n'
            f'  {estrelas}\n</svg>\n')

grava(os.path.join(RAIZ, 'auto', 'auto-retroachievements', '_inc', 'arte.svg'), arte_conquistas())

pulados = set()
for pasta_sis, nomes in ABAS.items():
    _, cor, cor_texto = TODOS[pasta_sis]
    base = os.path.join(RAIZ, pasta_sis, '_inc')
    for codigo, nome in zip(CODIGOS, nomes):
        f = fonte_do_idioma(codigo)
        if f is None:
            pulados.add(codigo)
            continue
        grava(os.path.join(base, f'aba-{codigo}.svg'), aba(nome, cor, cor_texto, f))
        grava(os.path.join(base, f'aba-direita-{codigo}.svg'), aba_direita(nome, cor, cor_texto, f))
        if pasta_sis in ('auto/auto-favorites', 'auto/auto-retroachievements',
                         'auto/Ferramentas', 'systems/emulators',
                         'systems/imageviewer'):
            if pasta_sis == 'auto/auto-favorites':
                logo = logo_favoritos(nome, f)
            elif pasta_sis == 'auto/auto-retroachievements':
                logo = logo_icone(nome, f, TROFEU, 'RetroAchievements collection')
            elif pasta_sis == 'systems/emulators':
                logo = logo_icone(nome, f, CHIP, 'Emulators system')
            elif pasta_sis == 'systems/imageviewer':
                logo = logo_icone(nome, f, IMAGEM, 'Screenshots system')
            else:
                logo = logo_icone(nome, f, CHAVE, 'Ferramentas collection')
            grava(os.path.join(base, f'logo-branco-{codigo}.svg'), logo)
            if codigo == 'en':
                grava(os.path.join(base, 'logo-branco.svg'), logo)
print('translated collections: ' + ', '.join(c for c in CODIGOS if c not in pulados)
      + (f' (no FONTES_CJK, skipped: {", ".join(sorted(pulados))})' if pulados else ''))

# Native Tools system: same translated art as the Ferramentas collection
# (teal tab, white wrench + translated name), so the system does not keep
# the default art while the collection is teal. Uses the Ferramentas
# translations from textos.py (ABAS['auto/Ferramentas']).
_, cor_tools, cor_texto_tools = TODOS['systems/tools']
base_tools = os.path.join(RAIZ, 'systems', 'tools', '_inc')
feitos_tools = []
for codigo, nome in zip(CODIGOS, ABAS['auto/Ferramentas']):
    f = fonte_do_idioma(codigo)
    if f is None:
        continue
    grava(os.path.join(base_tools, f'aba-{codigo}.svg'), aba(nome, cor_tools, cor_texto_tools, f))
    grava(os.path.join(base_tools, f'aba-direita-{codigo}.svg'), aba_direita(nome, cor_tools, cor_texto_tools, f))
    logo = logo_icone(nome, f, CHAVE, 'Ferramentas collection')
    grava(os.path.join(base_tools, f'logo-branco-{codigo}.svg'), logo)
    if codigo == 'en':
        grava(os.path.join(base_tools, 'logo-branco.svg'), logo)
    feitos_tools.append(codigo)
print('native Tools system: ' + ', '.join(feitos_tools))
