"""Generates the button icons of the help bar (resources/help/*.svg).

Usage:  python tools/gerar-ajuda.py      (needs the fonttools package)

EmulationStation draws the help bar itself (what each button does, translated
and changing with the screen); the theme only gives the icons. They use the
names of EmulationStation's own icons: a theme's resources folder replaces
EmulationStation's, so the menus get them too; theme.xml also names them in
<helpsystem>. Style taken from Retrofix's help graphics:
  A, B, X, Y      filled round button, the letter cut out
  L, R            filled shoulder button, the letter cut out
  START, SELECT   outlined pill with the word
  F1              outlined pill with "F1"
  d-pad           outlined cross; the arms in use are filled
All white: EmulationStation tints them with iconColor.
Letters become outlines (path): EmulationStation does not draw <text> in SVG.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fonte import Fonte  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
fonte = Fonte(os.path.join(RAIZ, '_inc', 'fonts', 'RedHatDisplay-Bold.ttf'))
DESTINO = os.path.join(RAIZ, 'resources', 'help')
A = 64          # icon height; widths follow the content
TRACO = 5       # outline width


def texto(t, tamanho, cx, cy):
    """Outlines of t, centered on (cx, cy) by its cap height."""
    x = cx - fonte.largura(t, tamanho) / 2
    base = cy + fonte.cap * tamanho / fonte.upm / 2
    return fonte.contorno(t, tamanho, x, base)


def svg(largura, corpo, nome):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{largura:g}" height="{A}" '
            f'viewBox="0 0 {largura:g} {A}">\n'
            f'  <!-- Help bar icon: {nome}. Made by tools/gerar-ajuda.py -->\n'
            f'{corpo}</svg>\n')


def redondo(letra):
    """Filled circle with the letter cut out (even-odd fill)."""
    r = A / 2 - 1
    circulo = f'M{A / 2 - r} {A / 2} A{r} {r} 0 1 0 {A / 2 + r} {A / 2} A{r} {r} 0 1 0 {A / 2 - r} {A / 2} Z'
    return svg(A, f'  <path fill="#ffffff" fill-rule="evenodd" d="{circulo} {texto(letra, 36, A / 2, A / 2)}"/>\n',
               f'button {letra}')


def ombro(letra, w=84):
    """Shoulder button: rounded at the top, flat at the bottom, letter cut out."""
    r = 22
    forma = f'M1 {A - 6} V{r + 4} Q1 4 {r + 1} 4 H{w - r - 1} Q{w - 1} 4 {w - 1} {r + 4} V{A - 6} Z'
    return svg(w, f'  <path fill="#ffffff" fill-rule="evenodd" d="{forma} {texto(letra, 32, w / 2, A / 2 + 4)}"/>\n',
               f'shoulder button {letra}')


def pilula(palavra, tamanho=30):
    """Outlined pill with the word, as tall as the round buttons."""
    w = fonte.largura(palavra, tamanho) + 44
    m = TRACO / 2 + 4
    r = A / 2 - m
    corpo = (f'  <rect x="{m}" y="{m}" width="{w - 2 * m:g}" height="{A - 2 * m:g}" rx="{r:g}" '
             f'fill="none" stroke="#ffffff" stroke-width="{TRACO}"/>\n'
             f'  <path fill="#ffffff" d="{texto(palavra, tamanho, w / 2, A / 2)}"/>\n')
    return svg(w, corpo, palavra)


def direcional(cima_baixo, esq_dir):
    """Outlined d-pad cross; the arms in use are filled."""
    b, c = 20, A / 2           # arm width, center
    braco = {
        'cima': f'M{c - b / 2} 3 H{c + b / 2} V{c - b / 2} H{c - b / 2} Z',
        'baixo': f'M{c - b / 2} {c + b / 2} H{c + b / 2} V{A - 3} H{c - b / 2} Z',
        'esq': f'M3 {c - b / 2} H{c - b / 2} V{c + b / 2} H3 Z',
        'dir': f'M{c + b / 2} {c - b / 2} H{A - 3} V{c + b / 2} H{c + b / 2} Z',
    }
    cruz = (f'M{c - b / 2} 3 H{c + b / 2} V{c - b / 2} H{A - 3} V{c + b / 2} H{c + b / 2} V{A - 3} '
            f'H{c - b / 2} V{c + b / 2} H3 V{c - b / 2} H{c - b / 2} Z')
    usados = (['cima', 'baixo'] if cima_baixo else []) + (['esq', 'dir'] if esq_dir else [])
    corpo = (f'  <path d="{cruz}" fill="none" stroke="#ffffff" stroke-width="4" stroke-linejoin="round"/>\n'
             + ''.join(f'  <path d="{braco[u]}" fill="#ffffff"/>\n' for u in usados))
    nome = {(1, 0): 'd-pad up/down', (0, 1): 'd-pad left/right', (1, 1): 'd-pad'}[(cima_baixo, esq_dir)]
    return svg(A, corpo, nome)


ICONES = {
    'button_a.svg': redondo('A'), 'button_b.svg': redondo('B'),
    'button_x.svg': redondo('X'), 'button_y.svg': redondo('Y'),
    'button_l.svg': ombro('L'), 'button_r.svg': ombro('R'), 'button_lr.svg': ombro('LR', 112),
    'button_start.svg': pilula('START'), 'button_select.svg': pilula('SELECT'), 'F1.svg': pilula('F1'),
    'dpad_updown.svg': direcional(1, 0), 'dpad_leftright.svg': direcional(0, 1),
    'dpad_all.svg': direcional(1, 1),
}

os.makedirs(DESTINO, exist_ok=True)
for nome, conteudo in ICONES.items():
    with open(os.path.join(DESTINO, nome), 'w', encoding='utf-8', newline='\n') as f:
        f.write(conteudo)
print(f'{len(ICONES)} help icons in resources/help/')
