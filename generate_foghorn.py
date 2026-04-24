#!/usr/bin/env python3
"""Generate NHL-arena-style timer end sound effects.

Produces three .wav files stylistically modeled after common arena sounds:
  - foghorn.wav   — deep boat/arena foghorn
  - buzzer.wav    — classic electric end-of-period buzzer
  - goalhorn.wav  — train-horn-style multi-note goal horn

These are synthesized approximations. Replace any .wav in
MiniStickTimer/Resources/Sounds/ with a real recording if you have one.
"""

import math
import os
import random
import struct

SAMPLE_RATE = 44100


def write_wav(path, samples):
    sample_width = 2
    num_channels = 1
    data_size = len(samples) * sample_width
    with open(path, "wb") as f:
        f.write(b"RIFF")
        f.write(struct.pack("<I", 36 + data_size))
        f.write(b"WAVE")
        f.write(b"fmt ")
        f.write(struct.pack("<I", 16))
        f.write(struct.pack("<H", 1))
        f.write(struct.pack("<H", num_channels))
        f.write(struct.pack("<I", SAMPLE_RATE))
        f.write(struct.pack("<I", SAMPLE_RATE * num_channels * sample_width))
        f.write(struct.pack("<H", num_channels * sample_width))
        f.write(struct.pack("<H", sample_width * 8))
        f.write(b"data")
        f.write(struct.pack("<I", data_size))
        for s in samples:
            v = int(max(-1.0, min(1.0, s)) * 32767)
            f.write(struct.pack("<h", v))


def soft_clip(x, drive=1.5):
    return math.tanh(x * drive)


def envelope(t, duration, attack, release):
    if t < attack:
        return t / attack
    if t > duration - release:
        return max(0.0, (duration - t) / release)
    return 1.0


def generate_foghorn(duration=3.0):
    n = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = envelope(t, duration, attack=0.15, release=0.6)
        if t < 0.4:
            freq = 60 + 10 * (t / 0.4)
        else:
            freq = 68 + 0.6 * math.sin(2 * math.pi * 3 * t)
        phase = 2 * math.pi * freq * t
        s = (
            1.00 * math.sin(phase)
            + 0.80 * math.sin(2 * phase)
            + 0.55 * math.sin(3 * phase)
            + 0.35 * math.sin(4 * phase)
            + 0.20 * math.sin(5 * phase)
            + 0.10 * math.sin(6 * phase)
        ) / 3.0
        noise = (random.random() * 2 - 1) * 0.04
        samples.append(soft_clip(s + noise, drive=1.4) * 0.9 * env)
    return samples


def generate_buzzer(duration=1.8):
    n = int(SAMPLE_RATE * duration)
    samples = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = envelope(t, duration, attack=0.01, release=0.08)
        freq = 200
        phase = 2 * math.pi * freq * t
        s = (
            math.sin(phase)
            + 0.5 * math.sin(3 * phase)
            + 0.33 * math.sin(5 * phase)
            + 0.25 * math.sin(7 * phase)
            + 0.20 * math.sin(9 * phase)
        ) / 2.3
        am = 0.55 + 0.45 * (1.0 if math.sin(2 * math.pi * 30 * t) > 0 else -1.0)
        samples.append(soft_clip(s * am, drive=2.0) * env * 0.85)
    return samples


def generate_goalhorn(duration=2.6):
    n = int(SAMPLE_RATE * duration)
    samples = []
    freqs = [110.0, 164.81, 220.0]  # A2, E3, A3 — arena-horn chord stack
    for i in range(n):
        t = i / SAMPLE_RATE
        env = envelope(t, duration, attack=0.1, release=0.5)
        s = 0.0
        for f in freqs:
            vib = 1 + 0.002 * math.sin(2 * math.pi * 5 * t)
            phase = 2 * math.pi * f * vib * t
            s += (
                1.00 * math.sin(phase)
                + 0.60 * math.sin(2 * phase)
                + 0.35 * math.sin(3 * phase)
                + 0.18 * math.sin(4 * phase)
            )
        s /= len(freqs) * 2.13
        samples.append(soft_clip(s, drive=1.6) * env * 0.9)
    return samples


def main():
    out_dir = os.path.join(
        os.path.dirname(os.path.abspath(__file__)),
        "MiniStickTimer",
        "Resources",
        "Sounds",
    )
    os.makedirs(out_dir, exist_ok=True)
    for name, gen in [
        ("foghorn", generate_foghorn),
        ("buzzer", generate_buzzer),
        ("goalhorn", generate_goalhorn),
    ]:
        path = os.path.join(out_dir, f"{name}.wav")
        write_wav(path, gen())
        size = os.path.getsize(path)
        print(f"Generated {path} ({size / 1024:.1f} KB)")


if __name__ == "__main__":
    main()
