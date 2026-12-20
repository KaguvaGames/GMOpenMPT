"""Makes the test modules: known notes at known times, so that the tests can measure pitch, time and silence.

    python tools/music/make_tests.py

Four channels, each with its own sine: A-4, E-5, A-5, E-6 (about 220, 330, 440 and 659 Hz with C-5 = 261.6 Hz).
Pattern 0, rows 0 to 63: all four start on row 0 and ring. Pattern 1: a short click on every 4th row on channel 0, else nothing.
6 ticks a row at 125 = 0.12 s a row, 7.68 s a pattern. Order 0, 1.
"""
import pathlib

import numpy as np

from trackers import CUT, OFF, Adlib, Instrument, Sample, Song, sine

OUT = pathlib.Path(__file__).resolve().parents[2] / 'source/GMOpenMPT_gml/datafiles/openmpt_test'
OUT.mkdir(parents=True, exist_ok=True)
NOTES = [57, 64, 69, 76]
C = 440 * 2 ** (-9 / 12)  # middle C, 261.63 Hz


def tone(kind):
    s = Song('GMOpenMPT test ' + kind, 4)
    cycle = 32
    s.samples = [Sample('sine %d' % (k + 1), sine(cycle, 8), C * cycle, (0, cycle * 8), 32) for k in range(4)]
    click = np.zeros(512)
    click[:256] = np.where(np.arange(256) // 8 % 2, -0.8, 0.8)
    s.samples.append(Sample('click', click, C * cycle * 2, None, 64))
    s.pan = [32, 32, 32, 32]
    a, b = s.pattern(64, 'Tones'), s.pattern(64, 'Clicks')
    for c, n in enumerate(NOTES):
        s.put(a, 0, c, n, c + 1)
        s.put(b, 0, c, None if kind == 'mod' else CUT if kind in ('it', 's3m') else OFF, 0, 0)
    for r in range(0, 64, 4):
        s.put(b, r, 0, 60, 5, 64 if kind != 'mod' else None)
    if kind == 'mod':  # no note cut in ProTracker: volume 0
        for c in range(1, 4):
            s.put(b, 0, c, None, 0, 0)
    s.order = [a, b]
    s.channel_names = ['Low', 'Fifth', 'Middle', 'High']
    s.message = 'A test of GMOpenMPT.\nSecond line.'
    return s


for kind in ('it', 'xm', 's3m', 'mod'):
    (OUT / ('tone.' + kind)).write_bytes(getattr(tone(kind), kind)())

# An instrument with a release, two subsongs, odd pattern lengths, tempo changes
s = Song('Two songs', 2, 6, 125)
s.samples = [Sample('sine', sine(32, 8), C * 32, (0, 256), 64, 16)]
s.instruments = [Instrument('Organ', 1, 256, 2, [(0, 64), (10, 48), (60, 0)], (1, 1)), Instrument('Bell', 1, 512, 3, [(0, 64), (50, 0)])]
a, b, c = s.pattern(16, 'First'), s.pattern(24, 'Second'), s.pattern(32, 'Other song')
for r in range(0, 16, 4):
    s.put(a, r, 0, 60 + r, 1)
s.put(b, 0, 0, 72, 1, None, 'T', 250)
s.put(b, 12, 0, OFF)
s.put(b, 8, 1, None, 0, None, 'A', 3)
for r in range(0, 32, 2):
    s.put(c, r, 1, 48 + r, 2, None, 'T' if r == 0 else None, 100)
s.put(c, 31, 1, None, 0, None, 'B', 3)
s.order = [a, b, 255, c]
s.channel_names = ['Organ', 'Bell']
(OUT / 'songs.it').write_bytes(s.it())

# The AdLib chip
s = Song('AdLib', 2)
s.samples = [Adlib('fm organ', [0x21, 0x21, 0x1a, 0x00, 0xf0, 0xf0, 0x05, 0x05, 0x00, 0x00, 0x02])]
a = s.pattern(64)
s.put(a, 0, 0, 57, 1, 64)
s.put(a, 32, 0, 69, 1, 32)
s.order = [a]
s.samples[0].registers = s.samples[0].registers.ljust(12, b'\0')
(OUT / 'adlib.s3m').write_bytes(s.s3m())

for f in sorted(OUT.iterdir()):
    print(f.name, f.stat().st_size)
