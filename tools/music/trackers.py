"""Writes tracker songs: .it, .xm, .s3m and .mod files, from Python. Used for the test modules and the demo's music.

A Song has samples, patterns and an order. Notes: 60 = middle C (C-5), at which a sample plays with its rate.
Cells are put with song.put(pattern, row, channel, note, instrument, volume, effect, parameter); effects are the letters of each
format: Impulse Tracker's for it and s3m ('A' speed, 'D' volume slide...), the number 0 to 15 for mod and xm.
"""
import struct

import numpy as np

OFF, CUT, FADE = -2, -3, -4


class Sample:
    def __init__(self, name, data, rate=8363, loop=None, volume=64, bits=8, pan=None, sustain=None):
        self.name, self.rate, self.loop, self.volume, self.bits, self.pan, self.sustain = name, int(round(rate)), loop, volume, bits, pan, sustain
        self.data = np.clip(np.asarray(data, dtype=float), -1, 1)  # -1 to 1

    def pcm(self, delta=False):
        full = 127 if self.bits == 8 else 32767
        x = np.round(self.data * full).astype(np.int64)
        if delta:
            x = np.diff(x, prepend=0)
        wrap = 256 if self.bits == 8 else 65536
        x = ((x + wrap // 2) % wrap) - wrap // 2
        return x.astype('<i1' if self.bits == 8 else '<i2').tobytes()


class Instrument:  # IT only
    def __init__(self, name, sample, fadeout=64, nna=0, volume_env=None, sustain=None, loop=None, pan_env=None):
        self.name, self.sample, self.fadeout, self.nna = name, sample, fadeout, nna
        self.volume_env, self.sustain, self.loop, self.pan_env = volume_env, sustain, loop, pan_env


class Song:
    def __init__(self, title, channels, speed=6, tempo=125, rows_per_beat=4, rows_per_measure=16):
        self.title, self.channels, self.speed, self.tempo = title, channels, speed, tempo
        self.rows_per_beat, self.rows_per_measure = rows_per_beat, rows_per_measure
        self.samples, self.instruments, self.patterns, self.order = [], [], [], []
        self.channel_names, self.pattern_names, self.message, self.pan = [], [], '', [32] * channels
        self.global_volume, self.mix_volume = 128, 48
        self.restart = 0

    def pattern(self, rows=64, name=''):
        self.patterns.append([[None] * self.channels for _ in range(rows)])
        self.pattern_names.append(name)
        return len(self.patterns) - 1

    def put(self, pattern, row, channel, note=None, instrument=0, volume=None, effect=None, parameter=0):
        self.patterns[pattern][row][channel] = (note, instrument, volume, effect, parameter)

    # ------------------------------------------------------------------------------------------------ Impulse Tracker
    def it(self):
        order = bytes(self.order) + b'\xff'
        if len(order) % 2:
            order += b'\xff'
        names = b''
        if any(self.pattern_names):
            names += b'PNAM' + struct.pack('<I', 32 * len(self.patterns)) + b''.join(text(n, 32) for n in self.pattern_names)
        if self.channel_names:
            names += b'CNAM' + struct.pack('<I', 20 * self.channels) + b''.join(text(n, 20) for n in self.channel_names)
        message = self.message.replace('\n', '\r').encode('cp437', 'replace') + b'\0' if self.message else b''
        ni, ns, npat = len(self.instruments), len(self.samples), len(self.patterns)
        at = 192 + len(order) + 4 * (ni + ns + npat) + len(names)
        message_at = at if message else 0
        at += len(message)
        instruments, offsets = b'', []
        for i in self.instruments:
            offsets.append(at + len(instruments))
            instruments += self._it_instrument(i)
        at += len(instruments)
        sample_at = at
        at += 80 * ns
        patterns = b''
        pattern_offsets = []
        for p in self.patterns:
            pattern_offsets.append(at + len(patterns))
            packed = self._it_pattern(p)
            patterns += struct.pack('<HHI', len(packed), len(p), 0) + packed
        at += len(patterns)
        headers, data, sample_offsets = b'', b'', []
        for k, s in enumerate(self.samples):
            sample_offsets.append(sample_at + 80 * k)
            raw = s.pcm()
            flags = 1 | (2 if s.bits == 16 else 0) | (16 if s.loop else 0) | (32 if s.sustain else 0)
            lo, hi = s.loop or (0, 0)
            so, sh = s.sustain or (0, 0)
            headers += (b'IMPS' + b'\0' * 13 + bytes([64, flags, s.volume]) + text(s.name, 26) + bytes([1, 32 if s.pan is None else 128 | s.pan])
                        + struct.pack('<IIIIIII', len(s.data), lo, hi, s.rate, so, sh, at + len(data)) + b'\0' * 4)
            data += raw
        head = (b'IMPM' + text(self.title, 26) + bytes([self.rows_per_beat, self.rows_per_measure])
                + struct.pack('<HHHHHHHH', len(order), ni, ns, npat, 0x0214, 0x0214, 1 | 8 | (4 if ni else 0), 4 | (1 if message else 0))
                + bytes([self.global_volume, self.mix_volume, self.speed, self.tempo, 128, 0])
                + struct.pack('<HII', len(message), message_at, 0)
                + bytes((self.pan + [32] * 64)[:64]) + b'\x40' * 64)
        tables = b''.join(struct.pack('<I', o) for o in offsets + sample_offsets + pattern_offsets)
        return head + order + tables + names + message + instruments + headers + patterns + data

    @staticmethod
    def _it_instrument(i):
        def envelope(points, sustain=None, loop=None):
            if not points:
                return b'\0' * 82
            flags = 1 | (2 if loop else 0) | (4 if sustain else 0)
            lb, le = loop or (0, 0)
            sb, se = sustain or (0, 0)
            b = bytes([flags, len(points), lb, le, sb, se])
            for tick, value in (points + [(0, 0)] * 25)[:25]:
                b += struct.pack('<bH', value, tick)
            return b + b'\0'
        head = (b'IMPI' + b'\0' * 13 + bytes([i.nna, 0, 0]) + struct.pack('<H', i.fadeout) + bytes([0, 60, 128, 128 | 32, 0, 0])
                + struct.pack('<HBB', 0x0214, 1, 0) + text(i.name, 26) + bytes([127, 0, 0, 0xff, 0xff, 0xff]))
        keys = b''.join(bytes([n, i.sample]) for n in range(120))
        return (head + keys + envelope(i.volume_env, i.sustain, i.loop) + envelope(i.pan_env) + envelope(None))[:554].ljust(554, b'\0')

    @staticmethod
    def _it_pattern(p):
        b = b''
        for row in p:
            for c, cell in enumerate(row):
                if cell is None:
                    continue
                note, ins, vol, fx, par = cell
                mask, body = 0, b''
                if note is not None:
                    mask |= 1
                    body += bytes([{OFF: 255, CUT: 254, FADE: 246}.get(note, note)])
                if ins:
                    mask |= 2
                    body += bytes([ins])
                if vol is not None:
                    mask |= 4
                    body += bytes([vol])
                if fx is not None:
                    mask |= 8
                    body += bytes([ord(fx) - 64, par])
                b += bytes([(c + 1) | 128, mask]) + body
            b += b'\0'
        return b

    # ------------------------------------------------------------------------------------------------ FastTracker 2
    def xm(self):
        b = (b'Extended Module: ' + text(self.title, 20) + b'\x1a' + text('GMOpenMPT tools', 20)
             + struct.pack('<HIHHHHHHHH', 0x0104, 276, len(self.order), self.restart, self.channels, len(self.patterns), len(self.samples), 1, self.speed, self.tempo)
             + bytes((self.order + [0] * 256)[:256]))
        for p in self.patterns:
            packed = b''
            for row in p:
                for cell in row:
                    note, ins, vol, fx, par = cell or (None, 0, None, None, 0)
                    n = 0 if note is None else 97 if note == OFF else note - 11  # C-5 (60) is FastTracker's C-4 (49)
                    packed += bytes([n, ins, 0 if vol is None else 0x10 + vol, fx or 0, par])
            b += struct.pack('<IBHH', 9, 0, len(p), len(packed)) + packed
        for s in self.samples:
            volume = [(0, 64), (1, 64)]
            points = b''.join(struct.pack('<HH', t, v) for t, v in volume) + b'\0' * 40
            b += (struct.pack('<I', 263) + text(s.name, 22) + b'\0' + struct.pack('<HI', 1, 40) + b'\0' * 96 + points + b'\0' * 48
                  + bytes([2, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0]) + struct.pack('<H', 1024) + b'\0' * 22)
            semitones = 12 * np.log2(s.rate / 8363)
            relative = int(round(semitones))
            fine = int(round((semitones - relative) * 128))
            width = s.bits // 8
            lo, hi = s.loop or (0, 0)
            b += struct.pack('<IIIBbBBbB', len(s.data) * width, lo * width, (hi - lo) * width, s.volume, fine, (1 if s.loop else 0) | (16 if width == 2 else 0),
                             128 if s.pan is None else min(255, s.pan * 4), relative, 0) + text(s.name, 22)
            b += s.pcm(delta=True)
        return b

    # ------------------------------------------------------------------------------------------------ Scream Tracker 3
    def s3m(self):
        order = bytes(self.order) + b'\xff'
        if len(order) % 2:
            order += b'\xff'
        n = len(self.samples)
        at = 96 + len(order) + 2 * (n + len(self.patterns)) + 32
        pad = lambda x: (x + 15) // 16 * 16
        blocks, offsets = [], []
        at = pad(at)
        head_at = at
        for k in range(n):
            offsets.append((at + 80 * k) // 16)
        at = head_at + 80 * n
        patterns, pattern_offsets = b'', []
        for p in self.patterns:
            packed = b''
            for row in p:
                for c, cell in enumerate(row):
                    if cell is None:
                        continue
                    note, ins, vol, fx, par = cell
                    what, body = c, b''
                    if note is not None or ins:
                        what |= 32
                        m = 255 if note is None else 254 if note in (CUT, OFF) else ((note // 12 - 1) << 4) | note % 12
                        body += bytes([m, ins])
                    if vol is not None:
                        what |= 64
                        body += bytes([vol])
                    if fx is not None:
                        what |= 128
                        body += bytes([ord(fx) - 64, par])
                    packed += bytes([what]) + body
                packed += b'\0'
            pattern_offsets.append((at + len(patterns)) // 16)
            block = struct.pack('<H', len(packed) + 2) + packed
            patterns += block + b'\0' * (pad(len(block)) - len(block))
        at += len(patterns)
        heads, data = b'', b''
        for s in self.samples:
            if isinstance(s, Adlib):
                heads += b'\x02' + text('', 12) + b'\0\0\0' + s.registers + bytes([s.volume, 0, 0, 0]) + struct.pack('<I', s.rate) + b'\0' * 12 + text(s.name, 28) + b'SCRI'
                continue
            raw = (np.round(s.data * 127).astype(np.int64) + 128).astype(np.uint8).tobytes()
            where = (at + len(data)) // 16
            lo, hi = s.loop or (0, 0)
            heads += (b'\x01' + text('', 12) + bytes([where >> 16]) + struct.pack('<H', where & 0xffff) + struct.pack('<III', len(raw), lo, hi)
                      + bytes([s.volume, 0, 0, 1 if s.loop else 0]) + struct.pack('<I', s.rate) + b'\0' * 12 + text(s.name, 28) + b'SCRS')
            data += raw + b'\0' * (pad(len(raw)) - len(raw))
        settings = bytes([255 if c >= self.channels else ((16 + c) if any(isinstance(s, Adlib) for s in self.samples) else c // 2 + (c % 2) * 8) for c in range(32)])
        head = (text(self.title, 28) + b'\x1a\x10\0\0' + struct.pack('<HHHHHH', len(order), n, len(self.patterns), 0, 0x1320, 2) + b'SCRM'
                + bytes([64, self.speed, self.tempo, 0xb0, 16, 252]) + b'\0' * 10 + settings)
        head += order + b''.join(struct.pack('<H', o) for o in offsets + pattern_offsets) + bytes([0x20 | p // 4 for p in (self.pan + [32] * 32)[:32]])
        return head + b'\0' * (head_at - len(head)) + heads + patterns + data

    # ------------------------------------------------------------------------------------------------ ProTracker
    def mod(self):
        periods = [int(round(428 * 2 ** ((60 - n) / 12))) for n in range(120)]
        b = text(self.title, 20)
        for k in range(31):
            if k >= len(self.samples):
                b += b'\0' * 28 + b'\0\x01'
                continue
            s = self.samples[k]
            lo, hi = s.loop or (0, 2)
            b += text(s.name, 22) + struct.pack('>HBBHH', len(s.data) // 2, 0, s.volume, lo // 2, (hi - lo) // 2)
        b += bytes([len(self.order), 127]) + bytes((self.order + [0] * 128)[:128]) + {4: b'M.K.', 6: b'6CHN', 8: b'8CHN'}[self.channels]
        for p in self.patterns:
            assert len(p) == 64
            for row in p:
                for cell in row:
                    note, ins, vol, fx, par = cell or (None, 0, None, None, 0)
                    if vol is not None:
                        assert fx is None
                        fx, par = 12, vol
                    period = 0 if note is None or note < 0 else periods[note]
                    b += bytes([(ins & 0xf0) | period >> 8, period & 0xff, (ins & 15) << 4 | (fx or 0), par])
        for s in self.samples:
            b += s.pcm()
        return b


class Adlib:  # S3M only: an instrument of the AdLib sound chip
    def __init__(self, name, registers, volume=64, rate=8363):
        self.name, self.registers, self.volume, self.rate = name, bytes(registers), volume, rate


def text(s, n):
    return s.encode('cp437', 'replace')[:n].ljust(n, b'\0')


def sine(cycle=32, cycles=1):
    return np.sin(np.arange(cycle * cycles) * 2 * np.pi / cycle)
