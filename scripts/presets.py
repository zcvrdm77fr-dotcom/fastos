import json, os, sys
dirs = sys.argv[1:]
freqs = [31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]
presets = {
  "FASTOS Flat":      [ 0,  0,  0,  0,  0,  0,  0,  0,  0,  0],
  "FASTOS Bass":      [ 6,  5,  4,  2,  0,  0,  0,  0,  0,  0],
  "FASTOS Treble":    [ 0,  0,  0,  0,  0,  2,  3,  5,  6,  6],
  "FASTOS Vocal":     [-2, -3, -3,  1,  3,  3,  3,  2,  0, -1],
  "FASTOS Pop":       [-1,  2,  4,  5,  3,  0, -1, -1, -2, -2],
  "FASTOS Rock":      [ 5,  3,  2, -1, -2, -1,  1,  3,  4,  5],
  "FASTOS Jazz":      [ 3,  2,  1,  2, -2, -2,  0,  1,  2,  3],
  "FASTOS Classical": [ 0,  0,  0,  0,  0,  0, -2, -3, -3, -4],
}
def chan(g):
    return {f"band{i}": {"type": "Bell", "mode": "RLC (BT)", "slope": "x1",
                         "solo": False, "mute": False, "gain": float(x),
                         "frequency": float(f), "q": 1.41, "width": 4.0}
            for i, (f, x) in enumerate(zip(freqs, g))}
for name, g in presets.items():
    eq = {"bypass": False, "input-gain": 0.0,
          "output-gain": 0.0 - round(max(max(g), 0) * 1.0, 1),
          "mode": "IIR", "split-channels": False, "balance": 0.0,
          "pitch-left": 0.0, "pitch-right": 0.0, "num-bands": 10,
          "left": chan(g), "right": chan(g)}
    data = {"output": {"blocklist": [], "equalizer#0": eq,
                       "plugins_order": ["equalizer#0"]}}
    for d in dirs:
        with open(os.path.join(d, name + ".json"), "w") as fh:
            json.dump(data, fh, indent=2)
print("  8 presetiä")
