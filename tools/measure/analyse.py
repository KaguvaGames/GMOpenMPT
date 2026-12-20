"""Reads a recording of the demo's delay page (GMOPENMPT_DELAY=1) and tells the delay of the queue and every gap.

    python tools/measure/analyse.py recording.wav

Every 2 seconds the page plays the same click twice: at once as a GameMaker sound, and as a note that goes through the song's queue.
The time between the two is what the queue costs. Then comes a steady tone; a gap in it is a moment of silence."""
import struct, sys


def read(path):
    data = open(path, 'rb').read()
    at, rate, channels, bits, kind, body = 12, 0, 0, 0, 0, b''
    while at + 8 <= len(data):
        name, size = data[at:at + 4], struct.unpack_from('<I', data, at + 4)[0]
        if name == b'fmt ':
            kind, channels, rate, _, _, bits = struct.unpack_from('<HHIIHH', data, at + 8)
        if name == b'data':
            body = data[at + 8:at + 8 + size]
        at += 8 + size + (size & 1)
    code = {(16): 'h', (32): 'f' if kind != 1 else 'i'}[bits]
    n = len(body) // (bits // 8 * channels) * channels
    values = struct.unpack('<%d%s' % (n, code), body[:n * bits // 8])
    scale = {'h': 32768.0, 'i': 2147483648.0, 'f': 1.0}[code]
    return rate, [max(abs(v) for v in values[i:i + channels]) / scale for i in range(0, n, channels)]


def main(path):
    rate, s = read(path)
    if not s or max(s) < 0.001:
        sys.exit('the recording is silent')
    quiet = int(rate * 0.04)
    limit = max(s) * 0.05
    # runs of sound, parted by at least 40 ms of silence
    runs, start, last = [], None, 0
    for i, v in enumerate(s):
        if v > limit:
            if start is None:
                start = i
            elif i - last > quiet:
                runs.append((start, last))
                start = i
            last = i
    runs.append((start, last))
    clicks = [a / rate for a, b in runs if (b - a) / rate < 0.5]
    waits = []
    i = 0
    while i + 1 < len(clicks):
        d = clicks[i + 1] - clicks[i]
        if d < 1.5:
            waits.append(d * 1000)
            i += 2
        else:
            i += 1
    if waits:
        print('%d pairs of clicks: the queue costs %.0f ms (%.0f to %.0f)' % (len(waits), sum(waits) / len(waits), min(waits), max(waits)))
    # the tones: silences of 2 ms or more inside each. Less than 0.3 s of silence is a gap, more is the end of the tone
    tones = []
    for a, b in runs:
        if tones and a - tones[-1][1] < rate * 0.3:
            tones[-1][1] = b
        else:
            tones.append([a, b])
    for n, (a, b) in enumerate([t for t in tones if t[1] - t[0] > rate * 2]):
        gaps, zero = [], None
        for i in range(a, b):
            if s[i] < limit * 0.1:
                zero = i if zero is None else zero
            else:
                if zero is not None and i - zero >= rate * 0.002:
                    gaps.append('%.2f s: %.0f ms' % ((zero - a) / rate, (i - zero) / rate * 1000))
                zero = None
        print('tone %d: %.2f s, %d gaps of 2 ms or more %s' % (n, (b - a) / rate, len(gaps), ', '.join(gaps[:20])))


main(sys.argv[1])
