import re
import subprocess
import sys
from pathlib import Path

import imageio_ffmpeg

target = Path(sys.argv[1])
seconds = float(sys.argv[2])
ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
result = subprocess.run([ffmpeg, "-nostdin", "-xerror", "-i", target, "-af", "volumedetect", "-f", "null", "-"], capture_output=True, text=True, errors="replace", check=True)
log = result.stderr
for line in log.splitlines():
    if any(key in line for key in ("Duration:", "Video:", "Audio:", "max_volume:", "mean_volume:")):
        print(line.strip())
peak = re.search(r"max_volume: (-?[\d.]+) dB", log)
frames = re.findall(r"frame=\s*(\d+)", log)
if not (peak and -45 < float(peak[1]) < 0 and re.search(r"Video: h264.*1080x1920.*30 fps", log) and "Audio: aac" in log and frames and int(frames[-1]) == round(seconds * 30)):
    raise SystemExit("check failed: inspect streams/peak/frames")
print("full decode OK", frames[-1], "frames")
