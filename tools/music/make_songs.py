"""Composes the demo's two songs. Every note and every sound is made here: own work, part of GMOpenMPT.

    python tools/music/make_songs.py

rising_action.it: 11 named channels. Orders 0 to 3 are the journey, 4 and 5 the fight. Made for layers: pads alone already sound
complete, then bass, beat, arpeggio and melody can come in one after the other.
pocket_rocket.mod: four channels, as on an Amiga.
"""
import pathlib

import numpy as np

from trackers import CUT, OFF, Instrument, Sample, Song

OUT = pathlib.Path(__file__).resolve().parents[2] / 'source/GMOpenMPT_gml/datafiles/openmpt_demo'
OUT.mkdir(parents=True, exist_ok=True)
C = 440 * 2 ** (-9 / 12)
rng = np.random.default_rng(7)


def waves(length, cycles, parts, phases=None):
    """A loop without a seam: partials with whole numbers of waves. parts: (number, strength)"""
    t = np.arange(length) / length
    x = sum(a * np.sin(2 * np.pi * (cycles * n * t + (0 if phases is None else phases[k % len(phases)]))) for k, (n, a) in enumerate(parts))
    return x / np.abs(x).max()


def decay(n, rate, seconds):
    return np.exp(-np.arange(n) / rate / seconds)


# ------------------------------------------------------------------------------------------------ samples
def pad():
    n, parts = 8192, []
    for shift in (-1, 0, 1):  # three voices a little apart
        parts += [((96 * k + shift) / 96, 0.9 / k ** 1.5) for k in range(1, 8)]
    return Sample('Warm pad', waves(n, 96, parts, rng.random(40)) * 0.9, C * n / 96, (0, n), 64)


def bass():
    n = 2048
    body = waves(n, 16, [(k, 1 / k ** 1.2) for k in range(1, 12)])
    soft = waves(n, 16, [(1, 1), (2, 0.45), (3, 0.2)])
    mix = np.linspace(1, 0, n)
    return Sample('Round bass', np.concatenate([body * mix + soft * (1 - mix), soft]) * 0.95, C * n / 16, (n, 2 * n), 64)


def pluck():
    rate, n = C * 32, 6144
    x = sum(0.8 ** k / k * np.sin(2 * np.pi * k * np.arange(n) / 32) * decay(n, rate, 0.28 / k ** 0.6) for k in range(1, 10))
    return Sample('Glass pluck', x / np.abs(x).max() * np.linspace(1, 0, n) ** 0.3, rate, None, 64)


def lead():
    n = 1024
    x = waves(n, 16, [(k, np.sin(np.pi * k * 0.3) / k * np.exp(-k / 9)) for k in range(1, 16)])
    return Sample('Lead', x * 0.9, C * n / 16, (0, n), 64)


def kick(n=3000, rate=11025):
    t = np.arange(n) / rate
    return Sample('Kick', np.sin(2 * np.pi * (48 * t + 5.2 * (1 - np.exp(-t * 34)))) * np.exp(-t * 11) * np.minimum(1, (n - np.arange(n)) / 200), rate, None, 64)


def snare(n=2600, rate=14000):
    t = np.arange(n) / rate
    noise = rng.uniform(-1, 1, n)
    x = 0.75 * noise * np.exp(-t * 22) + 0.6 * np.sin(2 * np.pi * 190 * t) * np.exp(-t * 30)
    return Sample('Snare', x / np.abs(x).max(), rate, None, 64)


def hat(n=1500, rate=22050):
    noise = np.diff(np.diff(rng.uniform(-1, 1, n + 2)))
    return Sample('Hat', noise / np.abs(noise).max() * decay(n, rate, 0.016), rate, None, 64)


# ------------------------------------------------------------------------------------------------ Rising Action
CHANNELS = ['Pad 1', 'Pad 2', 'Pad 3', 'Bass', 'Kick', 'Snare', 'Hat', 'Arpeggio', 'Arp echo', 'Lead', 'Lead echo']
PAD, BASS, KICK, SNARE, HAT, ARP, ARP2, LEAD, LEAD2 = 0, 3, 4, 5, 6, 7, 8, 9, 10
CHORDS = {'Am': (57, 60, 64), 'F': (53, 57, 60), 'C': (55, 60, 64), 'G': (55, 59, 62), 'Dm': (57, 62, 65), 'E': (56, 59, 64), 'Bb': (58, 62, 65), 'Em': (55, 59, 64)}
ROOT = {'Am': 33, 'F': 29, 'C': 36, 'G': 31, 'Dm': 38, 'E': 28, 'Bb': 34, 'Em': 28}

s = Song('Rising Action', len(CHANNELS), 6, 125)
s.samples = [pad(), bass(), pluck(), lead(), kick(), snare(), hat()]
s.instruments = [
    Instrument('Warm pad', 1, 40, 3, [(0, 20), (24, 64), (60, 56)], (2, 2)),
    Instrument('Round bass', 2, 200, 0, [(0, 64), (30, 44), (90, 30)], (2, 2)),
    Instrument('Glass pluck', 3, 64, 1, [(0, 64), (60, 64)]),
    Instrument('Lead', 4, 90, 2, [(0, 50), (2, 64), (20, 46)], (2, 2)),
    Instrument('Kick', 5, 256, 0), Instrument('Snare', 6, 256, 0), Instrument('Hat', 7, 256, 0)]
s.channel_names = CHANNELS
s.pan = [12, 52, 32, 32, 32, 34, 42, 20, 46, 32, 24]
s.rows_per_beat, s.rows_per_measure = 4, 16
s.mix_volume = 44
s.message = ('Rising Action\nThe demo song of GMOpenMPT.\n\nPlay it with only the pads, and let the other\nchannels in as the action grows.\n'
             'Orders 4 and 5 are the fight: jump there.')


def journey(name, chords, melody, fill=False, tempo=None):
    p = s.pattern(64, name)
    if tempo:
        s.put(p, 1, PAD + 2, None, 0, None, 'T', tempo)
    for bar, chord in enumerate(chords):
        at, notes, root = bar * 16, CHORDS[chord], ROOT[chord]
        for v in range(3):
            s.put(p, at, PAD + v, notes[v] + (12 if v == 0 else 0), 1, 34)
        for r, octave in ((0, 0), (3, 0), (6, 12), (8, 0), (11, 0), (14, 7)):
            s.put(p, at + r, BASS, root + 12 + octave, 2, 56 if r in (0, 8) else 44)
        for r in (0, 8, 10) if bar % 2 else (0, 6, 8):
            s.put(p, at + r, KICK, 60, 5, 60)
        for r in (4, 12):
            s.put(p, at + r, SNARE, 60, 6, 46)
        if fill and bar == 3:
            for r, v in ((10, 22), (13, 30), (14, 38), (15, 46)):
                s.put(p, at + r, SNARE, 60, 6, v)
        for r in range(0, 16, 2):
            s.put(p, at + r, HAT, 60 if r % 4 else 57, 7, 22 if r % 4 == 0 else 34)
        steps = [notes[0] + 12, notes[1] + 12, notes[2] + 12, notes[0] + 24, notes[2] + 12, notes[1] + 12]
        for r in range(16):
            n = steps[r % 6]
            s.put(p, at + r, ARP, n, 3, 34 if r % 4 == 0 else 24)
            if at + r + 3 < 64:
                s.put(p, at + r + 3, ARP2, n, 3, 10)
    sing(p, melody)
    return p


def sing(p, melody):
    for r, n, long in melody:
        s.put(p, r, LEAD, n, 4, 44)
        if long >= 6:
            for k in range(3, long - 1):
                s.put(p, r + k, LEAD, None, 0, None, 'H', 0x43)  # vibrato
        if r + long < 64 and all(m[0] != r + long for m in melody):
            s.put(p, r + long, LEAD, OFF)
        if r + 3 < 64:
            s.put(p, r + 3, LEAD2, n, 4, 14)
        if r + 3 + long < 64 and all(m[0] != r + long for m in melody):
            s.put(p, r + 3 + long, LEAD2, OFF)


def fight(name, chords, melody):
    p = s.pattern(64, name)
    s.put(p, 1, PAD + 2, None, 0, None, 'T', 150)
    for bar, chord in enumerate(chords):
        at, notes, root = bar * 16, CHORDS[chord], ROOT[chord]
        for v in range(3):
            s.put(p, at, PAD + v, notes[v], 1, 34)
        for r in range(16):
            if r % 4 != 3:
                s.put(p, at + r, BASS, root + (24 if r % 4 == 2 else 12), 2, 58 if r % 4 == 0 else 46)
        for r in (0, 3, 6, 8, 11, 14):
            s.put(p, at + r, KICK, 60, 5, 64)
        for r, v in ((4, 52), (7, 16), (12, 52), (15, 22)):
            s.put(p, at + r, SNARE, 60, 6, v)
        for r in range(16):
            s.put(p, at + r, HAT, 60, 7, 34 if r % 4 == 2 else 18)
        steps = [notes[0] + 24, notes[2] + 12, notes[1] + 12, notes[2] + 12]
        for r in range(16):
            n = steps[r % 4] + (12 if r >= 12 and bar == 3 else 0)
            s.put(p, at + r, ARP, n, 3, 36 if r % 4 == 0 else 26)
            if at + r + 2 < 64:
                s.put(p, at + r + 2, ARP2, n, 3, 10)
    sing(p, melody)
    return p


a = journey('Setting out', ['Am', 'F', 'C', 'G'],
            [(0, 76, 6), (6, 74, 2), (8, 72, 4), (12, 69, 4), (16, 77, 6), (22, 76, 2), (24, 72, 6), (32, 79, 6), (38, 76, 2), (40, 72, 4), (44, 74, 4), (48, 74, 6), (54, 71, 2), (56, 67, 8)], tempo=125)
b = journey('The hills', ['Am', 'F', 'Dm', 'E'],
            [(0, 81, 6), (6, 79, 2), (8, 76, 4), (12, 72, 4), (16, 77, 4), (20, 76, 4), (24, 72, 6), (32, 74, 4), (36, 77, 4), (40, 81, 4), (44, 77, 4), (48, 76, 4), (52, 80, 4), (56, 83, 8)], fill=True)
c = journey('Clearing', ['F', 'G', 'Am', 'Am'],
            [(0, 72, 8), (8, 69, 4), (12, 72, 4), (16, 74, 8), (24, 71, 4), (28, 74, 4), (32, 76, 12), (48, 72, 4), (52, 71, 4), (56, 69, 8)])
d = journey('Almost there', ['F', 'G', 'C', 'E'],
            [(0, 77, 8), (8, 81, 4), (12, 77, 4), (16, 79, 8), (24, 83, 4), (28, 79, 4), (32, 84, 8), (40, 79, 4), (44, 76, 4), (48, 80, 8), (56, 76, 8)], fill=True)
e = fight('The fight', ['Am', 'Am', 'Bb', 'Em'],
          [(0, 81, 3), (3, 80, 3), (6, 81, 2), (8, 84, 4), (12, 81, 4), (16, 76, 8), (24, 81, 4), (28, 84, 4), (32, 86, 3), (35, 84, 3), (38, 82, 2), (40, 77, 8), (48, 79, 3), (51, 78, 3), (54, 79, 2), (56, 83, 8)])
f = fight('No way back', ['Am', 'F', 'Dm', 'E'],
          [(0, 88, 8), (8, 84, 4), (12, 81, 4), (16, 84, 3), (19, 81, 3), (22, 77, 2), (24, 81, 8), (32, 86, 4), (36, 84, 4), (40, 81, 4), (44, 77, 4), (48, 80, 4), (52, 83, 4), (56, 86, 2), (58, 83, 2), (60, 80, 4)])
s.order = [a, b, c, d, e, f]
(OUT / 'rising_action.it').write_bytes(s.it())

# ------------------------------------------------------------------------------------------------ Pocket Rocket
m = Song('Pocket Rocket', 4, 6, 125)


def single(name, x, volume):  # one wave of 32 samples, at the rate where note 60 is middle C
    return Sample(name, np.tile(x, 4), 8363, (0, 128), volume)


step = np.arange(32)
noise = rng.uniform(-1, 1, 1600)
m.samples = [
    single('Pulse 25%', np.where(step < 8, 0.8, -0.4), 40), single('Pulse 50%', np.where(step < 16, 0.6, -0.6), 26),
    single('Triangle', 1 - np.abs((step / 16 + 0.5) % 2 - 1) * 2, 64),
    Sample('Kick', np.concatenate([np.sin(2 * np.pi * 14 * (1 - np.exp(-np.arange(1200) / 300))) * np.linspace(1, 0, 1200)]), 8363, None, 64),
    Sample('Snare', noise * np.linspace(1, 0, 1600) ** 2, 8363, None, 44), Sample('Hat', np.diff(noise[:501]) * np.linspace(0.6, 0, 500) ** 1.5, 8363, None, 34)]
m.message = ''


def chip(chords, tune, drums=True):
    p = m.pattern(64)
    kinds = {'M': 0x47, 'm': 0x37}
    for bar, (root, kind) in enumerate(chords):
        at = bar * 16
        for r in range(0, 16, 4):
            m.put(p, at + r, 1, root + 12, 2, None, 0, kinds[kind])  # effect 0: the chord as a fast arpeggio
            for k in range(1, 4):
                m.put(p, at + r + k, 1, None, 0, None, 0 if k < 3 else 12, kinds[kind] if k < 3 else 10)
        for r, n in ((0, 0), (2, 0), (4, 12), (6, 0), (8, 0), (10, 7), (12, 12), (14, 7)):
            m.put(p, at + r, 2, root + n, 3)
        if drums:
            for r in range(0, 16, 2):
                m.put(p, at + r, 3, 60 if r % 4 else (60 if r % 8 else 55), {0: 4, 4: 5}.get(r % 8, 6))
    for r, n, long in tune:
        m.put(p, r, 0, n, 1)
        if r + long < 64:
            m.put(p, r + long - 1, 0, None, 0, None, 10, 0x08)
    m.put(p, 63, 0, None, 0, None, 15, 5)  # speed 5 from here on
    return p


one = [(48, 'M'), (55, 'M'), (57, 'm'), (53, 'M')]
two = [(53, 'M'), (55, 'M'), (52, 'm'), (57, 'm')]
hook = [(0, 76, 2), (2, 79, 2), (4, 76, 2), (6, 72, 4), (10, 74, 2), (12, 76, 4), (16, 74, 4), (20, 71, 4), (24, 67, 6), (32, 72, 2), (34, 76, 2), (36, 72, 2), (38, 69, 4), (42, 71, 2), (44, 72, 4), (48, 69, 4), (52, 72, 4), (56, 77, 6)]
bridge = [(0, 81, 4), (4, 77, 4), (8, 72, 4), (12, 77, 4), (16, 79, 4), (20, 74, 4), (24, 71, 4), (28, 74, 4), (32, 76, 4), (36, 79, 4), (40, 83, 4), (44, 79, 4), (48, 81, 8), (56, 79, 2), (58, 76, 2), (60, 74, 2)]
p1, p2, p3 = chip(one, [], True), chip(one, hook), chip(two, bridge)
m.put(p1, 0, 0, None, 0, None, 15, 5)
m.order = [p1, p2, p2, p3, p2]
m.restart = 1
(OUT / 'pocket_rocket.mod').write_bytes(m.mod())

for x in sorted(OUT.iterdir()):
    print(x.name, x.stat().st_size)
