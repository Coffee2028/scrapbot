"""Vygeneruje krátké retro zvukové efekty (16bitové mono WAV) pro prototyp SCRAPBOTu.

Použití:  python make_sfx.py ../../04-hra/assets/sfx
Zvuky jsou poskládané z obdélníkové vlny (jako staré konzole) a šumu.
"""
import sys
import wave
from pathlib import Path
import numpy as np

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)
RATE = 22050
rng = np.random.default_rng(3)


def t(sec):
    return np.arange(int(RATE * sec)) / RATE


def square(freq, sec, duty=0.5):
    """Obdélníková vlna; freq může být i pole (pro klouzavý tón)."""
    n = int(RATE * sec)
    f = np.broadcast_to(np.asarray(freq, dtype=float), (n,))
    phase = np.cumsum(f) / RATE
    return np.where((phase % 1.0) < duty, 1.0, -1.0)


def noise(sec):
    return rng.uniform(-1, 1, int(RATE * sec))


def env(n, attack=0.005, release=1.0):
    """Obálka hlasitosti: rychlý náběh, pak postupné doznění."""
    x = np.linspace(0, 1, n)
    a = np.clip(x / max(attack, 1e-4), 0, 1)
    return a * (1 - x) ** (2.0 * release)


def save(name, sig, vol=0.5):
    sig = np.clip(sig * vol, -1, 1)
    data = (sig * 32767).astype('<i2').tobytes()
    with wave.open(str(OUT / f"{name}.wav"), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data)


def slide(f0, f1, sec):
    return np.geomspace(f0, f1, int(RATE * sec))


# výstřel robota: krátký klesající tón
s = square(slide(1400, 500, 0.08), 0.08, 0.25)
save('shoot', s * env(len(s)), 0.25)

# výstřel nepřítele: hlubší, bzučivější
s = square(slide(700, 260, 0.1), 0.1, 0.5)
save('enemy_shoot', s * env(len(s)), 0.18)

# zásah nepřítele: cvaknutí šumu + pípnutí
n = noise(0.05) * 0.6 + square(slide(500, 300, 0.05), 0.05) * 0.4
save('hit', n * env(len(n)), 0.35)

# zničený nepřítel: výbuch šumu s klesajícím tónem
sec = 0.28
n = noise(sec)
lp = np.convolve(n, np.ones(6) / 6, mode='same')
s = lp * 0.7 + square(slide(300, 60, sec), sec) * 0.3
save('explode', s * env(len(s), release=0.8), 0.5)

# zásah robota: klesající tón
s = square(slide(600, 150, 0.25), 0.25, 0.5)
save('hurt', s * env(len(s), release=0.6), 0.35)

# sebrání věci: rychlé stoupající arpeggio
parts = [square(f, 0.05, 0.5) for f in (660, 880, 1320)]
s = np.concatenate(parts)
save('pickup', s * env(len(s), release=0.4), 0.25)

# předmět: delší fanfára
parts = [square(f, 0.09, 0.5) for f in (523, 659, 784, 1046)]
s = np.concatenate(parts + [square(1046, 0.25, 0.25)])
save('item', s * env(len(s), release=0.3), 0.25)

# otevření dveří: hluboké mechanické cvaknutí + syčení
sec = 0.3
s = square(slide(160, 90, sec), sec, 0.5) * 0.6 + noise(sec) * 0.25
save('door', s * env(len(s), release=0.7), 0.35)

# EMP: stoupající zapraskání, pak rána
z = square(slide(200, 2400, 0.2), 0.2, 0.5) * env(int(RATE * 0.2), attack=0.2, release=0.1)
b = noise(0.4)
b = np.convolve(b, np.ones(10) / 10, mode='same') * env(len(b), release=0.6)
save('emp', np.concatenate([z * 0.6, b]), 0.6)

# varování před nájezdem bosse: dunění
sec = 0.5
s = square(slide(70, 110, sec), sec, 0.5) * 0.7 + noise(sec) * 0.2
save('boss_charge', s * env(len(s), attack=0.1, release=0.4), 0.45)

# poražený boss: dlouhý klesající výbuch
sec = 1.2
n = np.convolve(noise(sec), np.ones(12) / 12, mode='same')
s = n * 0.8 + square(slide(200, 30, sec), sec) * 0.3
save('boss_die', s * env(len(s), release=0.5), 0.7)

# pípnutí v menu
s = square(990, 0.04, 0.5)
save('blip', s * env(len(s)), 0.2)

# rozbitá bedna: suché prasknutí dřeva
sec = 0.16
n = np.convolve(noise(sec), np.ones(3) / 3, mode='same')
s = n * 0.8 + square(slide(220, 90, sec), sec, 0.3) * 0.35
save('crate', s * env(len(s), release=1.2), 0.45)

# ---------- verze 0.4 (přidáno na konec, starší zvuky zůstanou stejné) ----------
# cáknutí barvy: tlumený šum
n = np.convolve(noise(0.18), np.ones(10) / 10, mode='same')
save('paint', n * env(len(n), release=0.9), 0.9)

# teleport jiskry: rychlé „fiuu“ nahoru
s = square(slide(300, 2400, 0.14), 0.14, 0.3)
save('teleport', s * env(len(s), release=0.5), 0.2)

# laser jádra: bzučivý tón se zachvěním
x = t(0.5)
s = square(220 + 30 * np.sin(x * 60), 0.5, 0.5) * 0.6 + noise(0.5) * 0.15
save('laser', s * env(len(s), attack=0.05, release=0.3), 0.3)

# oheň (hod pánve, ohnivá vlna): šum s klesajícím tónem
sec = 0.3
s = np.convolve(noise(sec), np.ones(4) / 4, mode='same') * 0.7 + square(slide(200, 80, sec), sec) * 0.3
save('fire', s * env(len(s), attack=0.03, release=0.7), 0.45)

# odhalení známky: krátký zvonek
s = square(slide(1600, 1500, 0.12), 0.12, 0.25)
save('grade', s * env(len(s), release=0.5), 0.2)

# nový rekord: vítězná fanfárka
parts = [square(f, d, 0.5) for f, d in ((523, 0.08), (659, 0.08), (784, 0.08), (1047, 0.25))]
s = np.concatenate(parts)
save('record', s * env(len(s), release=0.3), 0.25)

# střela se odrazí od štítu: kovové ťuknutí
s = square(slide(2200, 1800, 0.06), 0.06, 0.15)
save('shield', s * env(len(s), release=1.5), 0.2)

# ---------- verze 0.5: hudba (smyčky, které hra přehrává dokola) ----------
# Malý „sekvencer“: akordy → basa na osminách, arpeggio na šestnáctinách, bicí.
NOTE = {n: i for i, n in enumerate(['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'])}


def hz(name, octave):
    return 440.0 * 2 ** ((NOTE[name] + 12 * (octave + 1) - 69) / 12)


def tone(freq, sec, duty=0.5, vol=1.0, release=1.0):
    s = square(freq, sec, duty)
    return s * env(len(s), attack=0.003, release=release) * vol


def kick(sec):
    x = t(sec)
    return np.sin(2 * np.pi * np.cumsum(np.geomspace(160, 45, len(x))) / RATE) * env(len(x), release=0.6)


def hat(sec):
    n = noise(sec)
    return (n - np.convolve(n, np.ones(3) / 3, mode='same')) * env(len(n), release=2.0)


def snare(sec):
    return noise(sec) * env(int(RATE * sec), release=1.2) * 0.7


def song(name, bpm, chords, lead_octave=5, duty=0.25, drums='calm', vol=0.5):
    """chords = seznam akordů po taktech, akord = (tónika, [intervaly v půltónech])."""
    step = 60.0 / bpm / 4                     # délka šestnáctiny
    n_step = int(RATE * step)
    total = n_step * 16 * len(chords)
    out = np.zeros(total + RATE)
    def put(sig, at):
        out[at:at + len(sig)] += sig
    for bar, (root, ints) in enumerate(chords):
        base = bar * 16 * n_step
        r = hz(root, 2)
        for i in range(16):
            at = base + i * n_step
            if i % 2 == 0:                                     # basa
                put(tone(r * (2 if i % 8 == 6 else 1), step * 1.8, 0.5, 0.35, 0.8), at)
            f = hz(root, lead_octave) * 2 ** (ints[i % len(ints)] / 12)
            put(tone(f, step * 0.9, duty, 0.16, 1.5), at)      # arpeggio
            if drums == 'calm':
                if i in (0, 8):
                    put(kick(0.15) * 0.5, at)
                if i % 4 == 2:
                    put(hat(0.04) * 0.12, at)
            else:                                              # boss: rychlé bicí
                if i % 4 == 0:
                    put(kick(0.15) * 0.6, at)
                if i % 8 == 4:
                    put(snare(0.12) * 0.35, at)
                if i % 2 == 1:
                    put(hat(0.03) * 0.15, at)
    out = out[:total]
    save(name, out / max(1e-6, np.abs(out).max()), vol)


m, M = [0, 3, 7, 12], [0, 4, 7, 12]
song('music_sklad', 96, [('A', m), ('F', M), ('C', M), ('G', M)] * 2)
song('music_lakovna', 108, [('D', [0, 4, 7, 11]), ('G', [0, 4, 7, 9]), ('E', m), ('A', [0, 3, 7, 10])] * 2, duty=0.125)
song('music_slevarna', 88, [('E', m), ('E', [0, 3, 6, 12]), ('C', M), ('B', [0, 4, 7, 10])] * 2, lead_octave=4, duty=0.5)
song('music_jadro', 116, [('F#', m), ('D', M), ('A', M), ('E', [0, 2, 7, 12])] * 2, lead_octave=5, duty=0.125)
song('music_boss', 150, [('A', m), ('A', m), ('F', M), ('G', [0, 4, 7, 10])] * 2, lead_octave=5, duty=0.25, drums='boss')

# ---------- verze 0.6: raketové boty ----------
# jet: šum (tryska), který zesílí a pomalu dozní, pod ním hluboký stoupající tón
_n = noise(0.45)
_n = np.convolve(_n, np.ones(6) / 6, mode='same') * env(len(_n), attack=0.05, release=1.2)
_x = t(0.45)
_tone = square(np.linspace(90, 180, len(_x)), 0.45, 0.5) * env(len(_x), attack=0.02, release=1.5) * 0.3
save('jet', _n * 0.9 + _tone, 0.5)

# ---------- verze 0.7: menu ----------
# clunk: zmáčknutí kovového tlačítka (hluboké žuchnutí + cvaknutí)
_c = square(slide(150, 55, 0.09), 0.09, 0.5) * env(int(RATE * 0.09), release=1.4)
_k = noise(0.02) * env(int(RATE * 0.02), release=2.0) * 0.6
_c[:len(_k)] += _k
save('clunk', _c, 0.45)

# ---------- verze 0.8: zbraně ----------
# charge: nabíjení paprsku (stoupající bzučení, 0,9 s)
_x = square(slide(180, 900, 0.9), 0.9, 0.3)
save('charge', _x * env(len(_x), attack=0.6, release=0.3) * 0.6, 0.35)
# beam: výstřel paprsku (hluboký šum + vysoký tón)
_n = noise(0.45)
_n = np.convolve(_n, np.ones(3) / 3, mode='same')
_b = square(slide(320, 120, 0.45), 0.45, 0.5) * 0.5
save('beam', (_n * 0.6 + _b) * env(len(_b), attack=0.01, release=1.0), 0.5)
# laser: krátké „píí“ shora dolů
_l = square(slide(2200, 700, 0.11), 0.11, 0.25)
save('zap_laser', _l * env(len(_l)), 0.25)
# saw: vrčení pily (tón s chvěním)
_x = t(0.3)
_s = square(600 + 80 * np.sin(_x * 2 * np.pi * 30), 0.3, 0.5)
save('saw', _s * env(len(_s), attack=0.03, release=1.0), 0.2)
# flame: syčení plamene (tlumený šum)
_f = np.convolve(noise(0.18), np.ones(10) / 10, mode='same')
save('flame', _f * env(len(_f), attack=0.03, release=1.0) * 3.0, 0.35)
# zap: výboj Teslovy cívky (skákající tón)
_z = np.concatenate([square(f, 0.02, 0.5) for f in rng.uniform(300, 1800, 6)])
save('zap', _z * env(len(_z), release=0.6), 0.3)

print('zvuků:', len(list(OUT.glob('*.wav'))))
