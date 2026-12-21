#!/usr/bin/env python3
"""BLOOD RUSH — synthesize SFX WAVs (stdlib only, no external assets).

Audio provenance: the FAB_ASSETS_VAULT contains zero audio files, so all
SFX are procedurally synthesized here and committed as WAV. Announcer
voice clips are TTS (see README).
"""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parent.parent / "audio"
OUT.mkdir(exist_ok=True)


def write_wav(name, samples, gain=0.8):
    path = OUT / name
    with wave.open(str(path), "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        frames = bytearray()
        for s in samples:
            s = max(-1.0, min(1.0, s * gain))
            frames += struct.pack("<h", int(s * 32767))
        w.writeframes(bytes(frames))
    print(f"  {name:16} {len(samples)/RATE:.2f}s  {path.stat().st_size/1024:.0f}KB")


def env(t, dur, attack=0.005, release=0.05):
    if t < attack:
        return t / attack
    if t > dur - release:
        return max(0.0, (dur - t) / release)
    return 1.0


def noise_hit(dur, lowpass=0.35, decay=6.0):
    out = []
    last = 0.0
    for i in range(int(RATE * dur)):
        t = i / RATE
        n = random.uniform(-1, 1)
        last = last + lowpass * (n - last)  # simple low-pass
        out.append(last * math.exp(-decay * t))
    return out


def tone(dur, freq, freq2=None, decay=4.0, shape="sine"):
    out = []
    f2 = freq2 if freq2 is not None else freq
    for i in range(int(RATE * dur)):
        t = i / RATE
        f = freq + (f2 - freq) * (t / max(dur, 1e-6))
        ph = 2 * math.pi * f * t
        v = math.sin(ph) if shape == "sine" else math.copysign(1.0, math.sin(ph))
        out.append(v * math.exp(-decay * t))
    return out


def mix(*layers):
    n = max(len(x) for x in layers)
    out = [0.0] * n
    for layer in layers:
        for i, v in enumerate(layer):
            out[i] += v
    return out


def pad(samples, dur):
    n = int(RATE * dur)
    return (samples + [0.0] * n)[:n]


def main():
    random.seed(7)
    print("BLOOD RUSH SFX synthesis")

    punch = mix(tone(0.12, 160, 60, 22), noise_hit(0.1, 0.5, 28))
    write_wav("punch.wav", pad(punch, 0.16))

    kick = mix(tone(0.16, 110, 42, 16), noise_hit(0.13, 0.4, 20))
    write_wav("kick.wav", pad(kick, 0.2))

    heavy = mix(tone(0.24, 90, 34, 10), tone(0.12, 220, 120, 18), noise_hit(0.2, 0.35, 12))
    write_wav("heavy.wav", pad(heavy, 0.3))

    whoosh = noise_hit(0.28, 0.12, 5.0)
    for i in range(len(whoosh)):
        t = i / RATE
        whoosh[i] *= math.sin(math.pi * t / 0.28) * 1.6
    write_wav("whoosh.wav", pad(whoosh, 0.32))

    block = mix(tone(0.08, 900, 1400, 30, "square"), noise_hit(0.06, 0.8, 40))
    write_wav("block.wav", pad(block, 0.12))

    clash = mix(
        tone(0.32, 1870, 1760, 7),
        tone(0.28, 2620, 2490, 8),
        tone(0.18, 3300, 3100, 12),
        noise_hit(0.1, 0.9, 26),
    )
    write_wav("clash.wav", pad(clash, 0.38))

    dodge = noise_hit(0.22, 0.1, 7.0)
    for i in range(len(dodge)):
        t = i / RATE
        dodge[i] *= math.sin(math.pi * t / 0.22) * 1.4
    write_wav("dodge.wav", pad(dodge, 0.26))

    rise = [0.0] * int(RATE * 0.55)
    for i in range(len(rise)):
        t = i / RATE
        f = 220 + 660 * (t / 0.55) ** 1.6
        rise[i] = math.sin(2 * math.pi * f * t) * (0.2 + 0.8 * t / 0.55)
    boom = mix(tone(0.5, 70, 30, 6), noise_hit(0.35, 0.3, 9))
    special = rise + [v * 1.1 for v in boom]
    write_wav("special.wav", pad(special, 1.1), 0.9)

    ko = mix(
        tone(1.0, 220, 55, 3.2),
        tone(0.9, 330, 82, 3.6),
        tone(0.7, 110, 40, 4.5),
        noise_hit(0.3, 0.3, 8),
    )
    write_wav("ko.wav", pad(ko, 1.2), 0.9)

    click = mix(tone(0.05, 1200, 1800, 60, "square"), noise_hit(0.03, 0.9, 60))
    write_wav("click.wav", pad(click, 0.07), 0.5)

    notes = [262, 330, 392, 523, 392, 523, 659]
    vic = []
    for i, f in enumerate(notes):
        seg = tone(0.22, f, f, 6)
        vic += [v * 0.8 for v in seg]
    vic += [v * 1.2 for v in tone(0.6, 131, 131, 3)]
    write_wav("victory.wav", pad(vic, 1.7), 0.7)

    # ambient: dark pulsing drum + rumble, loopable
    amb = []
    beat = RATE // 2  # 0.5s
    total = int(RATE * 4.0)
    rumble = tone(4.0, 42, 38, 0.4)
    for i in range(total):
        v = rumble[i] * 0.35 if i < len(rumble) else 0.0
        amb.append(v)
    for b in range(8):
        start = b * beat
        drum = tone(0.18, 90, 45, 14)
        for i, d in enumerate(drum):
            if start + i < total:
                amb[start + i] += d * (0.7 if b % 2 == 0 else 0.4)
    write_wav("ambient.wav", amb, 0.55)
    print("done ->", OUT)


if __name__ == "__main__":
    main()
