"""Genera los efectos de sonido y la música en assets/audio/ (audio original).

Uso:  python tools/make_audio.py
"""
import math
import os
import random
import struct
import wave

RATE = 22050
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio")


def save(name, samples):
    with wave.open(os.path.join(ROOT, name), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32000)) for s in samples))


def osc(kind, phase):
    p = phase % 1.0
    if kind == "square":
        return 1.0 if p < 0.5 else -1.0
    if kind == "triangle":
        return 4.0 * abs(p - 0.5) - 1.0
    return math.sin(2.0 * math.pi * p)


def tone(f0, f1, dur, kind="square", vol=0.3, attack=0.004, release=None):
    """Tono con barrido de frecuencia de f0 a f1."""
    n = int(RATE * dur)
    release = dur * 0.6 if release is None else release
    out, phase = [], 0.0
    for i in range(n):
        t = i / RATE
        phase += (f0 + (f1 - f0) * i / n) / RATE
        env = min(1.0, t / attack) * min(1.0, (dur - t) / release)
        out.append(osc(kind, phase) * env * vol)
    return out


def noise(dur, vol=0.5, smooth=0.6, attack=0.004):
    rng = random.Random(5)
    n = int(RATE * dur)
    out, last = [], 0.0
    for i in range(n):
        last = last * smooth + rng.uniform(-1, 1) * (1 - smooth)
        out.append(last * vol * 2.0 * min(1.0, i / RATE / attack) * (1 - i / n) ** 2)
    return out


def mix(*tracks):
    out = [0.0] * max(len(t) for t in tracks)
    for t in tracks:
        for i, s in enumerate(t):
            out[i] += s
    return out


def note(name):
    """Frecuencia de una nota como 'A4' o 'C#5'."""
    steps = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    semis = steps[name[0]] + (1 if "#" in name else 0) + (int(name[-1]) - 4) * 12
    return 440.0 * 2 ** (semis / 12)


def make_sfx():
    save("flap.wav", tone(330, 720, 0.09, "triangle", 0.45))
    # Suena en cada punto: dos notas redondas y flojas, para que no canse
    save("point.wav", tone(note("E5"), note("E5"), 0.06, "sine", 0.2, 0.01, 0.02)
         + tone(note("A5"), note("A5"), 0.14, "sine", 0.2, 0.01, 0.12))
    # Golpe sordo y suave: ruido grave y flojo más un tono redondo que baja
    save("hit.wav", mix(noise(0.14, 0.3, 0.88, 0.006), tone(170, 70, 0.2, "sine", 0.34, 0.008)))
    fall = []
    for n in ["E5", "C5", "A4"]:
        fall += tone(note(n), note(n) * 0.97, 0.13, "square", 0.17)
    save("game_over.wav", fall + tone(note("E4"), note("D4"), 0.45, "triangle", 0.4))
    save("click.wav", tone(880, 660, 0.05, "square", 0.15))
    up = []
    for n in ["C5", "E5", "G5"]:
        up += tone(note(n), note(n), 0.08, "square", 0.17)
    save("unlock.wav", up + tone(note("C6"), note("C6"), 0.35, "square", 0.17))


def make_music():
    """Nana nocturna en bucle: 8 compases, bajo + arpegio + melodía."""
    beat = 60.0 / 92.0
    chords = [("A2", "A3 C4 E4"), ("F2", "F3 A3 C4"), ("C3", "G3 C4 E4"), ("G2", "G3 B3 D4"),
              ("A2", "A3 C4 E4"), ("F2", "F3 A3 C4"), ("D3", "F3 A3 D4"), ("E2", "G#3 B3 E4")]
    melody = [
        "E5:1.5 D5:0.5 C5:1 A4:1", "C5:2 A4:1 -:1", "G4:1 C5:1 E5:1.5 D5:0.5", "D5:3 -:1",
        "E5:1 A5:1 G5:1 E5:1", "F5:1.5 E5:0.5 C5:2", "D5:1 F5:1 A4:1 D5:1", "B4:3 -:1",
    ]
    bar = int(RATE * beat * 4)
    out = [0.0] * (bar * len(chords))

    def add(samples, at):
        for i, s in enumerate(samples):
            out[(at + i) % len(out)] += s

    for b, (bass, chord) in enumerate(chords):
        start = b * bar
        for half in (0, 2):
            add(tone(note(bass), note(bass), beat * 1.8, "triangle", 0.28, 0.02), start + int(half * beat * RATE))
        notes = chord.split()
        order = [0, 1, 2, 1, 0, 1, 2, 1]
        for i, idx in enumerate(order):
            f = note(notes[idx])
            add(tone(f, f, beat * 0.45, "square", 0.045), start + int(i * beat * 0.5 * RATE))
        pos = 0.0
        for item in melody[b].split():
            name, length = item.split(":")
            length = float(length)
            if name != "-":
                f = note(name)
                add(tone(f, f, beat * length * 0.95, "sine", 0.2, 0.03), start + int(pos * beat * RATE))
            pos += length
    save("music.wav", out)


if __name__ == "__main__":
    os.makedirs(ROOT, exist_ok=True)
    make_sfx()
    make_music()
    print("Audio generado en", os.path.normpath(ROOT))
