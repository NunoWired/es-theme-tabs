"""Text to SVG outlines (EmulationStation's SVG renderer does not draw <text>).

Used by tools/gerar-pastas.py and tools/gerar-ajuda.py. Needs the fonttools package.
"""
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen


class Fonte:
    def __init__(self, caminho):
        f = TTFont(caminho)
        self.glifos, self.cmap = f.getGlyphSet(), f.getBestCmap()
        self.upm, self.cap = f['head'].unitsPerEm, f['OS/2'].sCapHeight

    def glifo(self, c):
        """Glyph name for c; characters missing from the font become '?'."""
        return self.cmap.get(ord(c)) or self.cmap[ord('?')]

    def largura(self, texto, tamanho):
        return sum(self.glifos[self.glifo(c)].width for c in texto) * tamanho / self.upm

    def contorno(self, texto, tamanho, x, base):
        """Path commands for the text, starting at x, on the baseline."""
        e = tamanho / self.upm
        caneta = SVGPathPen(self.glifos)
        for c in texto:
            g = self.glifo(c)
            self.glifos[g].draw(TransformPen(caneta, (e, 0, 0, -e, x, base)))
            x += self.glifos[g].width * e
        return caneta.getCommands()
