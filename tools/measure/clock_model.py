#!/usr/bin/env python3
"""The player's clock (__clock and __fill in GMOpenMPT_Tools.gml) against made-up sound devices: ones that move in steps, stumble,
and have a clock of their own, with uneven frames. Prints how far the player's idea is from the truth, and how often the queue ran dry.

    python tools/measure/clock_model.py
"""
import random
import statistics

RATE = 48000
PIECE = 0.05


def run(seed, skew, step, stumble, slow, ahead=0.15, length=120):
    rnd = random.Random(seed)
    pieces = []
    rendered = 0
    heard = at = lost = device = collected = standing = t = 0.0
    last = None
    errors = []
    dry = 0
    while t < length:
        dt = rnd.choice([.033, .05, .08, .12]) if rnd.random() < slow else 1 / 60
        t += dt
        # the device
        if standing > 0:
            standing -= dt
        else:
            collected += dt * RATE
            if rnd.random() < stumble:
                standing = rnd.uniform(.01, .12)
        n = int(collected // step) * step
        collected -= n
        device = min(rendered, device + n)
        if rendered and device >= rendered:
            heard = at = float(rendered)
            pieces = []
            lost = 0
            last = None
            dry += 1
        position = next((device - a for a, b in pieces if a <= device < b), None)
        # __clock
        moved = dt * RATE * skew
        heard = min(rendered, heard + moved)
        if position:
            found = -1
            if position == last:
                found = at
            else:
                aim = at + moved
                for a, b in pieces:
                    now = a + position
                    if at - 64 - lost <= now <= aim + 0.045 * RATE + lost and now <= b + 64:
                        if found < 0 or abs(now - aim) < abs(found - aim):
                            found = now
                if found >= 0:
                    lost = 0
            last = position
            if found < 0:
                at += moved
                lost = min(0.5 * RATE, lost + moved * 0.25)
            else:
                at = found
                heard = min(rendered, max(0, heard + (found - heard) * 0.1))
        # __fill
        need = max(ahead, dt * 2.5 + 0.05)
        if rendered - heard < need * RATE:
            n = int((need + min(PIECE, need / 2)) * RATE - (rendered - heard))
            pieces.append((rendered, rendered + n))
            rendered += n
        pieces = [p for p in pieces if p[1] > heard - RATE]
        if t > 2:
            errors.append(abs(heard - device) / RATE * 1000)
    errors.sort()
    return errors[len(errors) // 2], errors[int(len(errors) * .99)], dry


for name, kw in {"even": dict(stumble=0, slow=0), "slow frames": dict(stumble=0, slow=.02),
                 "stumbles": dict(stumble=.005, slow=.02), "very bad": dict(stumble=.03, slow=.1)}.items():
    r = [run(seed, skew, step, **kw) for seed in range(6) for skew in (.997, 1, 1.003) for step in (256, 512, 1024, 2048)]
    print(f"{name:12} typical error {statistics.median(x[0] for x in r):5.1f} ms, in the worst run {max(x[0] for x in r):5.1f} ms, "
          f"99 of 100 frames within {max(x[1] for x in r):6.1f} ms, dry {sum(x[2] for x in r) / len(r):.1f} times in 2 minutes")
