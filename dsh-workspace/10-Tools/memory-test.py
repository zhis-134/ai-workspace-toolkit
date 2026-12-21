import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

tool = Path(__file__).resolve().parents[1] / "04-Skills/project-memory/scripts/memory.py"


def run(action, path, *args, reject=False):
    result = subprocess.run([sys.executable, tool, action, path, *args], capture_output=True)
    if (result.returncode != 0) != reject:
        raise RuntimeError(result.stderr.decode(errors="replace"))
    print(action, "blocked as expected" if reject else "OK")


with tempfile.TemporaryDirectory() as test:
    root = Path(test)
    project = root / "sample"
    project.mkdir()
    run("init", project)
    pages = project / "docs/handoff"
    (pages / "01-PROJECT-OVERVIEW.md").write_text("handoff test", encoding="utf8")
    run("audit", project, reject=True)
    run("save", project)
    run("pack", project, "--light", "--out", root)
    for name in [".env", "../sample/test.txt", "secret.txt"]:
        (project / "transfer.files").write_text(name)
        (project / "secret.txt").write_text("token=" + "fake" * 8)
        (project / ".env").write_text("dummy")
        (project / "test.txt").write_text("sample")
        run("transfer", project, "--out", root, reject=True)
    (project / "transfer.files").write_text("test.txt")
    run("transfer", project, "--out", root)
    bundle = next(root.glob("*transfer.zip"))
    run("resume", bundle, "--restore", root / "new")
    assert (root / "new/test.txt").read_text() == "sample"
    run("resume", bundle, "--restore", root / "new", reject=True)
    with zipfile.ZipFile(bundle, "a") as archive:
        archive.writestr("extra.txt", "extra")
    run("audit", bundle, reject=True)
    with zipfile.ZipFile(bundle, "a") as archive:
        archive.writestr("../outside", "escape")
    run("audit", bundle, reject=True)
