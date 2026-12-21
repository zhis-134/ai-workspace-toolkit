#!/usr/bin/env python3
import json, os, glob, subprocess, sys, math

BASE = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.getcwd())
FR = 25
GAP = 0.35

def get_ffmpeg():
    try:
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except Exception:
        return "ffmpeg"

FFMPEG = get_ffmpeg()

def glob_image(keyword, item_id):
    pattern = os.path.join(BASE, "img*", "*.png")
    for p in glob.glob(pattern):
        if keyword in os.path.basename(p):
            return p
    # fallback: any image in numbered img folder
    folder = os.path.join(BASE, f"img{item_id}")
    if os.path.isdir(folder):
        files = glob.glob(os.path.join(folder, "*.png")) + glob.glob(os.path.join(folder, "*.jpg"))
        if files:
            return files[0]
    raise FileNotFoundError(f"image not found for keyword: {keyword}")

with open(os.path.join(BASE, "timeline.json"), encoding="utf-8") as f:
    timeline = json.load(f)

with open(os.path.join(BASE, "narration.json"), encoding="utf-8") as f:
    narration = json.load(f)

# Extract keywords from image prompts for matching
keywords = []
for item in narration:
    prompt = item.get("image_prompt", "")
    # Use first meaningful noun phrase (simple heuristic: first 8-12 Chinese chars)
    m = __import__('re').search(r'[\u4e00-\u9fff\u3000-\u303f]{8,12}', prompt)
    keywords.append(m.group(0) if m else str(item["id"]))

image_paths = [glob_image(kw, item["id"]) for kw, item in zip(keywords, narration)]

def split_caption(text, max_len=22):
    chunks = []
    while text:
        if len(text) <= max_len:
            chunks.append(text)
            break
        cut = max_len
        for i in range(max_len-5, max_len+1):
            if i < len(text) and text[i] in "，。；：？！、":
                cut = i+1
                break
        chunks.append(text[:cut])
        text = text[cut:]
    return chunks

ass_header = """[Script Info]
Title: douyin explain video
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Default,Microsoft YaHei,54,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,-1,0,0,0,100,100,0,0,1,3,0,2,40,40,120,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""

def fmt_time(t):
    h = int(t // 3600)
    t %= 3600
    m = int(t // 60)
    s = t % 60
    return f"{h}:{m:02d}:{s:05.2f}"

ass_lines = []
local_lines = {}
for item in timeline:
    local_lines[item["id"]] = []
    chunks = split_caption(item["text"], max_len=24)
    n = len(chunks)
    for i, chunk in enumerate(chunks):
        s = item["start"] + item["dur"] * (i / n)
        e = item["start"] + item["dur"] * ((i + 1) / n)
        local_lines[item["id"]].append(
            f"Dialogue: 0,{fmt_time(s-item['start'])},{fmt_time(e-item['start'])},Default,,0,0,0,,{chunk}"
        )
        ass_lines.append(f"Dialogue: 0,{fmt_time(s)},{fmt_time(e)},Default,,0,0,0,,{chunk}")

ass_path = os.path.join(BASE, "subs.ass")
with open(ass_path, "w", encoding="utf-8") as f:
    f.write(ass_header + "\n".join(ass_lines) + "\n")

segments = []
for item in timeline:
    idx = item["id"]
    img = image_paths[idx-1]
    audio = os.path.join(BASE, f"voice_{idx}.mp3")
    seg_dur = item["dur"] + (GAP if idx < len(timeline) else 0.0)
    frames = max(int(round(seg_dur * FR)), 10)
    seg_out = os.path.join(BASE, f"seg_{idx}.mp4")
    segments.append(seg_out)

    with open(os.path.join(BASE, f"subs_{idx}.ass"), "w", encoding="utf-8") as f:
        f.write(ass_header + "\n".join(local_lines[idx]) + "\n")
    vf = (
        f"scale=1080:1920:force_original_aspect_ratio=decrease,setsar=1,pad=1080:1920:(ow-iw)/2:(oh-ih)/2:black,"
        f"zoompan=z='min(zoom+0.0012,1.25)':d={frames}:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1080x1920,"
        f"subtitles=subs_{idx}.ass:charenc=UTF-8,format=yuv420p"
    )
    cmd = [
        FFMPEG, "-y", "-loop", "1", "-framerate", str(FR), "-i", img,
        "-i", audio,
        "-vf", vf, "-af", f"apad=pad_dur={GAP if idx < len(timeline) else 0}",
        "-t", str(seg_dur),
        "-c:v", "libx264", "-preset", "fast", "-crf", "22", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "128k",
        "-shortest", seg_out
    ]
    print(f"rendering segment {idx} ...")
    r = subprocess.run(cmd, cwd=BASE, capture_output=True, text=True, encoding="utf8", errors="replace")
    if r.returncode != 0:
        print(r.stderr[-2000:])
        raise RuntimeError(f"segment {idx} failed")

list_path = os.path.join(BASE, "concat.txt")
with open(list_path, "w", encoding="utf-8") as f:
    for s in segments:
        f.write(f"file '{s.replace(chr(92),'/')}'\n")

final_path = os.path.join(BASE, "douyin_video_final.mp4")
cmd = [FFMPEG, "-y", "-f", "concat", "-safe", "0", "-i", list_path, "-c", "copy", final_path]
r = subprocess.run(cmd, cwd=BASE, capture_output=True, text=True, encoding="utf8", errors="replace")
if r.returncode != 0:
    print(r.stderr[-2000:])
    raise RuntimeError("concat failed")
print("FINAL:", final_path)
