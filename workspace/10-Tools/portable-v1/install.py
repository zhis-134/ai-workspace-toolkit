import argparse
import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path

base = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description="Install a new AI workspace without overwriting an existing directory.")
parser.add_argument("root", type=Path)
parser.add_argument("--skills", action="store_true", help="Install two user skills for this Windows account")
parser.add_argument("--apply", action="store_true", help="Actually install (default is preflight only)")
args = parser.parse_args()
if sys.version_info < (3, 11):
    sys.exit("Python 3.11+ required")
root = args.root.expanduser().resolve()
if root == Path(root.anchor) or root.is_relative_to(base) or any(char in root.as_posix() for char in "\"'$\x60\n\r"):
    sys.exit("Choose a separate new folder using a simple name")
if not Path(root.anchor).exists():
    sys.exit("Drive unavailable")
targets = [root]
skills = Path.home() / ".agents/skills"
if args.skills:
    targets.extend(skills / name for name in ("project-memory", "video-creator"))
for target in targets:
    if target.exists() or target.is_symlink():
        sys.exit("Already exists, no changes: " + str(target))
manifest = json.loads((base / "SHA256.json").read_text(encoding="utf8"))
actual = {item.relative_to(base).as_posix(): hashlib.sha256(item.read_bytes()).hexdigest()
          for item in base.rglob("*") if item.is_file() and item != base / "SHA256.json"}
if actual != manifest:
    sys.exit("Integrity check failed. Extract a clean copy and verify the ZIP hash.")
print("Targets:", *targets, sep="\n")
for command in ("git", "node", "npm"):
    print(command, shutil.which(command) or "not found")
if not args.apply:
    print("Preflight OK. Use --apply to install.")
    sys.exit(0)
root.mkdir(parents=True, exist_ok=False)
for folder in ("01-Projects", "02-AI-Data", "03-Project-Memory", "04-Skills", "05-Cache/npm", "05-Cache/pip",
               "06-Backups", "07-AI-Videos/03-Assets", "07-AI-Videos/04-Topics", "07-AI-Videos/05-Projects/001-memory/output",
               "07-AI-Videos/05-Projects/001-memory/remotion/public", "07-AI-Videos/06-Published",
               "07-AI-Videos/07-Analytics", "08-Experiments", "09-Chat-Archives", "10-Tools"):
    (root / folder).mkdir(parents=True, exist_ok=True)
for name in manifest:
    if not name.startswith("payload/"):
        continue
    relative = Path(name).relative_to("payload")
    if ".." in relative.parts or "\\" in name or ":" in name:
        sys.exit("Invalid path")
    dest = root / relative
    dest.parent.mkdir(parents=True, exist_ok=True)
    data = (base / name).read_bytes()
    if dest.name in ("memory.py", "SKILL.md"):
        data = data.replace(b"E:/AI-Workspace", root.as_posix().encode())
    if dest.suffix == ".ps1":
        data = data.replace(b"Get-PSDrive C,E |", b"Get-PSDrive -PSProvider FileSystem |")
    with dest.open("xb") as stream:
        stream.write(data)
shutil.copyfile(base / "GUIDE.md", root / "10-Tools/GUIDE.md")
for script in ("10-Tools/memory-test.py", "01-Projects/pilot/scripts/check.py"):
    subprocess.run([sys.executable, "-B", root / script], check=True)
if args.skills:
    for dest in targets[1:]:
        shutil.copytree(root / "04-Skills" / dest.name, dest)
print("Installed. Read:", root / "10-Tools/GUIDE.md")
