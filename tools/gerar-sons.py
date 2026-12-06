"""Generates the theme sounds (made from scratch here, so they are the theme's own).

Usage:  python tools/gerar-sons.py

  _inc/sound/cursor.wav  games screen: a short soft click when moving between games
  _inc/sound/slide.wav   home screen: a quick paper "swish", like flipping a folder tab
16-bit stereo 44.1 kHz WAV, as EmulationStation expects. Standard library only.
"""
import math
import os
import random
import struct
import wave

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TAXA = 44100


def grava(nome, amostras):
    pico = max(abs(a) for a in amostras) or 1
    with wave.open(os.path.join(RAIZ, '_inc', 'sound', nome), 'wb') as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(TAXA)
        quadros = b''.join(struct.pack('<hh', v, v) for v in
                           (int(a / pico * 32767 * VOLUME[nome]) for a in amostras))
        w.writeframes(quadros)


VOLUME = {'cursor.wav': 0.45, 'slide.wav': 0.40}


def clique():
    """Two damped sines (a body and a brighter tick), 60 ms."""
    n = int(TAXA * 0.06)
    out = []
    for i in range(n):
        t = i / TAXA
        corpo = math.sin(2 * math.pi * 1050 * t) * math.exp(-t * 90)
        brilho = 0.35 * math.sin(2 * math.pi * 2600 * t) * math.exp(-t * 220)
        ataque = min(1.0, i / 40)          # 1 ms fade in: no pop
        out.append((corpo + brilho) * ataque)
    return out


def papel():
    """Band-passed noise whose pitch rises then falls, 140 ms."""
    random.seed(7)                         # same file every time
    n = int(TAXA * 0.14)
    out, lp1, lp2 = [], 0.0, 0.0
    for i in range(n):
        x = i / n
        envelope = math.sin(math.pi * min(1.0, x * 1.6)) ** 2 if x < 0.625 else \
            math.sin(math.pi * 0.5 * (1 - (x - 0.625) / 0.375)) ** 2
        corte = 0.10 + 0.25 * math.sin(math.pi * x)   # low-pass amount follows the swish
        ruido = random.uniform(-1, 1)
        lp1 += corte * (ruido - lp1)
        lp2 += 0.02 * (lp1 - lp2)          # removes the low rumble (band-pass)
        out.append((lp1 - lp2) * envelope)
    return out


grava('cursor.wav', clique())
grava('slide.wav', papel())
print('cursor.wav and slide.wav generated')
