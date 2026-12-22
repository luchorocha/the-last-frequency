#!/usr/bin/env python3
"""Render short mechanical control sounds with the Python standard library."""
from math import exp, pi, sin, tau
from pathlib import Path
from random import Random
from struct import pack
import wave

RATE = 32000
OUT = Path(__file__).resolve().parents[1] / "assets/audio/controls"


def contact(t, pitch, noise):
    """An initial contact followed by the housing resonating."""
    if t < 0:
        return 0
    clack = noise * exp(-410*t) + .45 * sin(tau*pitch*3.3*t) * exp(-230*t)
    wood = sin(tau*pitch*t) * exp(-89*t) + .35 * sin(tau*pitch*1.73*t) * exp(-115*t)
    return (1 - exp(-5800*t)) * (clack + wood)


def render(name, duration, sample, peak):
    rng = Random(317)
    size = round(RATE * duration)
    values = []
    for i in range(size):
        fade = sin(.5*pi * min(1, (size-1-i)/(.012*RATE))) ** 2
        values.append(sample(i/RATE, rng.uniform(-1, 1)) * fade)
    scale = 32767 * peak / max(map(abs, values))
    with wave.open(str(OUT / f"{name}.wav"), "wb") as wav:
        wav.setparams((1, 2, RATE, size, "NONE", "not compressed"))
        wav.writeframes(b"".join(pack("<h", round(x*scale)) for x in values))


def select(t, noise):
    return contact(t, 385, noise) + .72 * contact(t-.044, 770, noise)


def dial(t, noise):
    # Short contact, then a fading sweep through interference.
    sweep = sin(tau * (1250*t - 1780*t*t) + .42 * sin(tau*33*t))
    hiss = noise * (.86 + .14*sin(tau*64*t))
    envelope = (1 - exp(-240*t)) * exp(-13*t)
    return .54 * contact(t, 570, noise) + envelope * (.48*hiss + .14*sweep)


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    render("menu_move", .068, lambda t, n: contact(t, 840, n), .28)
    render("menu_select", .134, select, .42)
    render("dial", .245, dial, .50)
