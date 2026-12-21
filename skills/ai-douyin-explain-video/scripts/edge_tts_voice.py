#!/usr/bin/env python3
import json, subprocess, re, sys, os

BASE = sys.argv[1] if len(sys.argv) > 1 else os.getcwd()

def get_ffmpeg():
    try:
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except Exception:
        return "ffmpeg"

FFMPEG = get_ffmpeg()
VOICE = "zh-CN-YunxiNeural"

with open(os.path.join(BASE, "narration.json"), encoding="utf-8") as f:
    parts = json.load(f)

def dur(path):
    r = subprocess.run([FFMPEG, "-i", path], capture_output=True, text=True)
    m = re.search(r"Duration: (\d+):(\d+):(\d+\.(\d+))", r.stderr)
    if not m:
        raise RuntimeError("could not read duration: " + r.stderr[-500:])
    h, mnt, s = int(m.group(1)), int(m.group(2)), float(m.group(3))
    return h*3600 + mnt*60 + s

GAP = 0.35
timeline = []
t = 0.0
for p in parts:
    mp3 = os.path.join(BASE, f"voice_{p['id']}.mp3")
    r = subprocess.run([sys.executable, "-m", "edge_tts", "--voice", VOICE,
                        "--rate=-8%", "--text", p["text"], "--write-media", mp3],
                       capture_output=True, text=True)
    if r.returncode != 0:
        print("TTS FAIL", p["id"], r.stderr[-500:]); sys.exit(1)
    d = dur(mp3)
    timeline.append({"id": p["id"], "start": round(t, 2), "dur": round(d, 2),
                     "end": round(t + d, 2), "text": p["text"]})
    t += d + GAP

with open(os.path.join(BASE, "timeline.json"), "w", encoding="utf-8") as f:
    json.dump(timeline, f, ensure_ascii=False, indent=1)

print(f"TOTAL: {t:.1f}s")
for x in timeline:
    print(x["id"], x["start"], "->", x["end"])
