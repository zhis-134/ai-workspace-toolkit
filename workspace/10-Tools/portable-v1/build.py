import hashlib
import json
import re
import zipfile
from pathlib import Path

source = Path(__file__).resolve().parent
root = source.parents[1]
pilot = root / "01-Projects/pilot"
video = "07-AI-Videos/05-Projects/001-memory/"
paths = [
    "04-Skills/project-memory/SKILL.md", "04-Skills/project-memory/scripts/memory.py",
    "04-Skills/video-creator/SKILL.md",
    "07-AI-Videos/01-Brand/style.md", "07-AI-Videos/02-Templates/episode.md",
    "07-AI-Videos/07-Analytics/review.md",
    *["10-Tools/" + name for name in ("cache.ps1", "checkpoint.ps1", "storage.ps1", "video-check.py", "memory-test.py")],
    *[video + name for name in ("sample.srt", "remotion/index.jsx", "remotion/package.json", "remotion/package-lock.json", "remotion/voice.ps1")],
    *["01-Projects/pilot/" + name for name in (
        "transfer.files", "capacity.py", "README.md", "AGENTS.md", "ARCHITECTURE.md", "docs/requirements/REQ-001.md",
        "docs/decisions/ADR-001.md", "docs/plans/TASK-002.md", "docs/bugs/BUG-001.md", "tests/test_capacity.py",
        "scripts/check.py", ".github/workflows/check.yml", ".gitignore", ".env.example")]
]
files = {name: (source / name).read_bytes() for name in ("install.py", "GUIDE.md")}
for name in paths:
    path = root / name
    if path.resolve() != path:
        raise ValueError(name)
    files["payload/" + name] = path.read_bytes()
for name, data in files.items():
    content = data.decode("utf8")
    if re.search(r"(?i)wxid_|[A-Z]:[\\/]Users[\\/]|ghp_[a-z0-9]{12}|sk-[a-z0-9]{20}|BEGIN [A-Z ]*PRIVATE KEY|https?://[^/\s]+@", content):
        raise ValueError(name)
files["SHA256.json"] = json.dumps({name:hashlib.sha256(data).hexdigest() for name,data in files.items()}, indent=2).encode()
dest = source.parent / "AI-Workspace-Starter-v1.zip"
with zipfile.ZipFile(dest, "x", zipfile.ZIP_DEFLATED) as archive:
    for name, data in files.items():
        archive.writestr(name, data)
print(dest, len(files), hashlib.sha256(dest.read_bytes()).hexdigest())
