import hashlib
import os
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

base = Path(__file__).resolve().parents[1]
archive = base / "AI-Workspace-Starter-v1.zip"


def run(*args, blocked=False):
    result = subprocess.run([sys.executable, "-B", "-X", "utf8", *args], capture_output=True)
    if (result.returncode != 0) != blocked:
        raise RuntimeError(result.stderr.decode("utf8", errors="replace"))
    if blocked and b"Already exists" not in result.stderr:
        raise RuntimeError("Unexpected refusal")
    return result.stdout


with tempfile.TemporaryDirectory(prefix="AI-Test-") as temp:
    test = Path(temp)
    home = test / "profile"
    home.mkdir()
    os.environ["USERPROFILE"] = os.environ["HOME"] = str(home)
    assert Path.home() == home
    package = test / "starter"
    with zipfile.ZipFile(archive) as bundle:
        assert not bundle.testzip()
        bundle.extractall(package)
    install = package / "install.py"
    dest = test / "新机器 AI"
    run(install, dest, "--skills")
    assert not dest.exists()
    print("Dry run: OK")
    run(install, dest, "--skills", "--apply")
    assert len(list(dest.iterdir())) == 10
    print("Fresh custom path, memory safety tests, pilot regression: OK")
    run(install, dest, "--apply", blocked=True)
    run(install, test / "other", "--skills", "--apply", blocked=True)
    assert not (test / "other").exists()
    print("Workspace + skill conflicts rejected: OK")
    skills = home / ".agents/skills"
    assert (skills / "video-creator/SKILL.md").exists()
    tool = skills / "project-memory/scripts/memory.py"
    pilot = dest / "01-Projects/pilot"
    for action in ("init", "save", "pack", "transfer"):
        run(tool, action, pilot)
    snapshots = dest / "03-Project-Memory"
    assert len(list(snapshots.glob("*standard.zip"))) == 1
    transfer = next(snapshots.glob("*transfer.zip"))
    target = dest / "08-Experiments/恢复"
    run(tool, "resume", transfer, "--restore", target)
    run(tool, "audit", target)
    run(target / "scripts/check.py")
    for name in (pilot / "transfer.files").read_text().splitlines():
        assert (pilot / name).read_bytes() == (target / name).read_bytes()
    print("2 skills, standard snapshot, transfer, restore, byte comparison + recovered tests: OK")
    print("Local isolated simulation only. No separate machine or video reinstall.")
    print("SHA256", hashlib.sha256(archive.read_bytes()).hexdigest())
