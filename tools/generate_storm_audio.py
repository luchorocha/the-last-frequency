#!/usr/bin/env python3
"""Render the original weather and foley samples. Requires NumPy, SciPy and SoundFile."""
from pathlib import Path

import numpy as np
import soundfile as sf
from scipy import signal

OUT = Path(__file__).resolve().parents[1] / "assets/audio/storm"
RATE = 32000
RNG = np.random.default_rng(317)


def time(seconds):
    return np.arange(round(RATE * seconds)) / RATE


def noise(t, lo, hi):
    filt = signal.butter(3, (lo, hi), "bandpass", fs=RATE, output="sos")
    band = signal.sosfilt(filt, RNG.normal(size=len(t)))
    return band / band.std()


def pulse(t, onset, decay, attack=.001):
    x = np.maximum(0, t - onset)
    return (1 - np.exp(-x / attack)) * np.exp(-x / decay)


def save(name, samples, level=-20, loop=False):
    if loop:
        # Blend the tail into the head with constant power, then discard the overlap.
        n = RATE
        fade = np.linspace(0, np.pi / 2, n).reshape((n,) + (1,) * (samples.ndim - 1))
        samples[:n] = samples[:n] * np.sin(fade) + samples[-n:] * np.cos(fade)
        samples = samples[:-n]
    else:
        samples[-640:] *= np.linspace(1, 0, 640).reshape((640,) + (1,) * (samples.ndim - 1))
    samples -= samples.mean(axis=0)
    samples *= 10 ** (level / 20) / np.sqrt(np.mean(samples ** 2))
    samples = np.tanh(samples)
    suffix = ".ogg" if len(samples) > RATE * 3 else ".wav"
    sf.write(OUT / (name + suffix), samples, RATE)


def rainfall():
    # Correlated wind gusts under independent, wide stereo fields of fine rain.
    for roof, seconds in [(False, 26), (True, 22)]:
        t = time(seconds)
        gust = .5 + .27 * np.sin(1.12*t) + .14 * np.cos(2.05*t) + .09 * np.sin(3.78*t)
        wind = noise(t, 55, 270) * (.2 + gust)
        channels = []
        for _ in range(2):
            rain = noise(t, 330, 1250 if roof else 5200) * (.37 + .13 * gust)
            rain += noise(t, 1300, 8800) * (.048 if roof else .32)
            rain += .34 * wind + .18 * noise(t, 135, 510)
            # Numerous short individual impacts on the eaves, leaves and ground.
            taps = np.zeros(len(t))
            for _ in range(int(seconds * (115 if roof else 390))):
                taps[RNG.integers(len(t))] += RNG.lognormal(0, .55)
            for low in ([260, 510] if roof else [1320, 3200]):
                band = signal.butter(2, (low, low*1.55), fs=RATE, btype="bandpass", output="sos")
                drops = signal.sosfilt(band, taps)
                rain += (.16 if roof else .22) * drops / drops.std()
            channels.append(rain)
        save("rain_roof" if roof else "rain_yard", np.column_stack(channels), loop=True)

    # Each hit excites the same panel modes, with a different attack and pitch.
    pane = np.zeros(len(time(16)))
    t = time(.126)
    for _ in range(710):
        start = RNG.integers(len(pane) - len(t))
        pitch = RNG.uniform(.93, 1.07)
        tap = noise(t, 1400, 7900) * pulse(t, 0, .0024, .0001)
        for freq, decay, amp in [(391, .028, .19), (776, .017, .33), (1570, .009, .24)]:
            tap += amp * np.sin(2*np.pi*freq*pitch*t) * pulse(t, 0, decay, .0003)
        pane[start:start+len(t)] += tap * RNG.uniform(.11, 1)**2
    save("rain_glass", pane, -27, loop=True)


def thunder(index):
    t = time(7 + index)
    roll = np.zeros_like(t)
    for _ in range(18):
        onset = RNG.exponential(1.05)
        roll += noise(t, 31, RNG.uniform(68, 225)) * pulse(
            t, onset, RNG.uniform(.28, 1.2), .07) * np.exp(-onset*.44)
    roll += noise(t, 42, 350) * pulse(t, .02, .34, .018)
    roll += noise(t, 180, 1600) * pulse(t, .07, .17, .008) * (.42 if index else .12)
    echo = noise(t, 55, 165) * pulse(t, .17, 1.32, .12)
    save(f"thunder_{index}", np.column_stack([roll + echo, roll + np.roll(echo, 1590)]), -18)


def creak(index):
    t = time(1.8)
    wood = np.zeros_like(t)
    # Stick-slip pulses from a flexing joint, followed by a shorter release.
    for start, duration, freq in [(0, .77, 132), (.91, .49, 89)]:
        x = np.clip((t-start) / duration, 0, 1)
        envelope = np.sin(np.pi*x)**1.4
        rate = (17 + 87*x*(1-x)) * (1 + .19 * noise(t, 3, 19))
        clicks = np.diff(np.floor(np.cumsum(rate)/RATE), prepend=0) * envelope
        for ratio, strength in [(1, 1), (2.37, .46), (4.16, .21)]:
            tone = freq * (1 + .21*index + .08*x) * ratio
            phase = 2*np.pi * np.cumsum(tone) / RATE
            resonator = signal.lfilter([1], [1, -np.exp(-45/RATE)], clicks*np.exp(-1j*phase))
            wood += strength * np.imag(resonator*np.exp(1j*phase))
        wood += .04 * noise(t, 420, 1690) * envelope
    save(f"creak_{index}", wood, -20)


def step(surface, index):
    t = time(.32)
    foot = np.zeros_like(t)
    for onset, volume in [(0, 1), (RNG.uniform(.069, .107), .56)]:
        foot += volume * noise(t, 48, 155) * pulse(t, onset, .032)
        if surface == "wood":
            for freq, amp in [(109, 1.4), (237, .68), (429, .22)]:
                ring = np.sin(2*np.pi*freq*RNG.uniform(.91,1.09)*(t-onset))
                foot += volume * amp * pulse(t, onset, .055, .002) * ring
            foot += volume * noise(t, 510, 2400) * pulse(t, onset, .009) * .57
        elif surface == "stone":
            foot += volume * noise(t, 330, 3200) * pulse(t, onset, .012) * .93
            foot += volume * noise(t, 1600, 6900) * pulse(t, onset+.012, .038, .016) * .46
        else:
            for _ in range(10):
                foot += noise(t, 280, RNG.uniform(950, 4200)) * .28 * volume * pulse(
                    t, onset+RNG.uniform(0,.09), .014)
    save(f"step_{surface}_{index}", foot, -19)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    rainfall()
    for i in range(2):
        thunder(i)
        creak(i)
    for material in ["wood", "stone", "earth"]:
        for i in range(4 if material == "wood" else 3):
            step(material, i)
