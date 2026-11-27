"""Synthesise the game's placeholder sound effects as 16-bit mono WAVs."""
import os, wave, sys
import numpy as np

SR = 44100
OUT = sys.argv[1] if len(sys.argv) > 1 else "../sfx"
rng = np.random.default_rng(7)

def t(d): return np.linspace(0, d, int(SR * d), endpoint=False)
def env(d, a=0.005, curve=4.0):
    x = t(d); return np.minimum(x / a, 1.0) * np.exp(-curve * x / d)
def noise(d): return rng.uniform(-1, 1, int(SR * d))
def lowpass(x, k):
    y = np.empty_like(x); acc = 0.0
    ks = np.broadcast_to(k, x.shape)
    for i in range(len(x)):
        acc += ks[i] * (x[i] - acc); y[i] = acc
    return y
def sweep(d, f0, f1):
    x = t(d); f = f0 * (f1 / f0) ** (x / d); return np.sin(2 * np.pi * np.cumsum(f) / SR)
def save(name, x, gain=0.8):
    x = x / (np.max(np.abs(x)) + 1e-9) * gain
    w = wave.open(os.path.join(OUT, name + ".wav"), "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x * 32767).astype(np.int16).tobytes()); w.close(); print(name, len(x) / SR)

os.makedirs(OUT, exist_ok=True)
# draw: airy whoosh, filter opening then closing
d = 0.42; x = t(d); k = 0.02 + 0.25 * np.sin(np.pi * x / d) ** 2
save("draw", lowpass(noise(d), k) * np.sin(np.pi * x / d) ** 1.5, 0.5)
# hover tick
save("hover", sweep(0.05, 1800, 1200) * env(0.05, 0.002, 6), 0.25)
# card lands
d = 0.3; save("land", sweep(d, 150, 55) * env(d, 0.002, 6) + 0.5 * lowpass(noise(d), 0.25) * env(d, 0.001, 14), 0.8)
# heavy slam with rumble
d = 1.1; save("slam", sweep(d, 110, 32) * env(d, 0.002, 4.5) * 1.2 + 0.6 * lowpass(noise(d), 0.12) * env(d, 0.001, 7) + 0.25 * lowpass(noise(d), 0.02) * env(d, 0.05, 2.5), 0.95)
# tap a shard: glassy chime
d = 0.45; x = t(d); save("tap", (np.sin(2*np.pi*1320*x) + 0.5*np.sin(2*np.pi*1980*x) + 0.25*np.sin(2*np.pi*2640*x)) * env(d, 0.002, 7), 0.35)
# cast: rising shimmer
d = 0.5; x = t(d); save("cast", (sweep(d, 300, 900) * 0.6 + lowpass(noise(d), 0.3) * 0.3) * np.sin(np.pi * x / d) ** 0.7 * (0.7 + 0.3 * np.sin(2*np.pi*18*x)), 0.5)
# hit: punchy
d = 0.28; save("hit", sweep(d, 220, 60) * env(d, 0.001, 9) + 0.9 * lowpass(noise(d), 0.5) * env(d, 0.001, 16), 0.9)
# spell impact: brighter
d = 0.5; save("blast", sweep(d, 500, 70) * env(d, 0.001, 6) + lowpass(noise(d), 0.6) * env(d, 0.001, 9), 0.9)
# death: crackling dissolve
d = 0.9; x = t(d); crackle = noise(d) * (rng.uniform(0, 1, len(x)) > 0.93); save("die", (lowpass(noise(d), 0.08) * 0.8 + crackle * 0.6 + sweep(d, 400, 90) * 0.3) * env(d, 0.02, 3.5), 0.6)
# turn chime
d = 0.9; x = t(d); save("turn", (np.sin(2*np.pi*523*x) + np.sin(2*np.pi*784*x) * (x > 0.12) + 0.4*np.sin(2*np.pi*1046*x)) * env(d, 0.004, 4), 0.4)
# attack swoosh
d = 0.22; x = t(d); save("swing", lowpass(noise(d), 0.05 + 0.5 * (x / d) ** 2) * (x / d) ** 1.5, 0.5)
# face hit: big thud
d = 0.6; save("face", sweep(d, 90, 38) * env(d, 0.002, 5) * 1.3 + 0.5 * lowpass(noise(d), 0.2) * env(d, 0.001, 12), 0.95)
