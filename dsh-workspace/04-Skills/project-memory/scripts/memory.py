import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import uuid
import zipfile
from datetime import datetime, timezone
from pathlib import Path, PureWindowsPath

TITLES = "START-HERE PROJECT-OVERVIEW REQUIREMENTS CURRENT-STATE ARCHITECTURE DECISIONS FAILED-ATTEMPTS BUGS NEXT-STEPS ENVIRONMENT TEST-REPORT USER-PREFERENCES CONVERSATION-INDEX".split()
PAGES = [f"{index:02}-{name}.md" for index, name in enumerate(TITLES)]
HINTS = ["先读清单和 01、03、08，再核对 Git 和基线。", "目标与范围", "REQ-001 需求与验收", "已完成、变更、阻塞", "入口、模块、数据流", "ADR-001 背景、备选、理由、后果", "失败方案、原因与复现", "BUG-001 状态与回归", "TASK-001 下一步", "版本、依赖、运行命令", "命令、结果、未测项", "约束、授权、禁区", "历史缺失；不包含原始聊天"]
DOCS = "docs/handoff/"
MANIFEST = DOCS + "MANIFEST.json"
BLOCK = {".git", ".ssh", ".aws", ".codex", ".dsh", ".venv", "node_modules", "__pycache__", ".cache", "dist", "build", ".npmrc", ".pypirc", "auth.json", "credentials.json", "id_rsa", "id_ed25519"}
SECRET = re.compile(rb"-----BEGIN [^-]*PRIVATE KEY|(?:sk-|ghp_|github_pat_)[\w-]{16,}|(?:password|token|secret|api[_-]?key)[\x22']?\s*[:=]\s*[\x22']?[^\s\x22']{6,}", re.I)
LIMIT = 200 * 1024**2


def require(condition, message):
    if not condition:
        raise ValueError(message)


def safe(name):
    require(name and "\\" not in name and ":" not in name and len(name) < 512, "unsafe path")
    for part in name.lower().split("/"):
        reserved = os.path.isreserved(part) if hasattr(os.path, "isreserved") else PureWindowsPath(part).is_reserved()
        require(part not in BLOCK and part and part == part.rstrip(". ") and not reserved, "blocked path")
        require(not part.startswith(".env") or part == ".env.example", "environment file")
        require(not part.endswith((".pem", ".key", ".pfx", ".p12", ".sqlite", ".jsonl", ".zip")), "blocked file")
    return name


def local(root, name):
    path = root / safe(name)
    require(path.resolve() == path and path.is_relative_to(root), "link or traversal")
    return path


def check(data):
    require(not SECRET.search(data), "possible secret: inspect locally")
    return data


def digest(data):
    return hashlib.sha256(data).hexdigest()


def git(root):
    def read(*args):
        result = subprocess.run(["git", "--no-optional-locks", "-C", root, *args], capture_output=True, encoding="utf-8", errors="replace")
        return result.stdout.rstrip() if not result.returncode else None
    if not shutil.which("git") or read("rev-parse", "--show-prefix") != "":
        return {"commit": None, "branch": None, "changes": None}
    return {"commit": read("rev-parse", "--verify", "HEAD"), "branch": read("branch", "--show-current"),
            "changes": read("-c", "core.quotepath=false", "status", "--porcelain", "-uall", "--", ".", ":(exclude)docs/handoff/MANIFEST.json")}


def encode(value):
    return check(json.dumps(value, ensure_ascii=False, indent=2).encode())


def hashes(files):
    return {name: digest(check(data)) for name, data in files.items()}


def verify(files):
    meta = json.loads(files.pop(MANIFEST))
    require(meta["files"] == hashes(files), "checksum mismatch")
    require(DOCS + PAGES[0] in files, "missing navigation")
    return meta


def read_archive(path):
    with zipfile.ZipFile(path) as archive:
        entries = archive.infolist()
        require(len(entries) <= 5000 and sum(item.file_size for item in entries) <= LIMIT, "archive limit")
        require(len({safe(item.filename).casefold() for item in entries}) == len(entries), "duplicate name")
        files = {item.filename: check(archive.read(item)) for item in entries}
    return files, verify(files)


def report(meta, files):
    print(json.dumps(meta, ensure_ascii=False, indent=2))
    for name in PAGES:
        if DOCS + name in files:
            print(files[DOCS + name].decode())


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices="init save pack resume transfer audit".split())
    parser.add_argument("project", type=Path)
    parser.add_argument("--out", type=Path, default=Path("E:/AI-WorkspaceDSH/03-Project-Memory"))
    parser.add_argument("--restore", type=Path)
    parser.add_argument("--light", action="store_true")
    args = parser.parse_args()
    root = args.project.resolve(strict=True)
    action = args.action
    if root.is_file():
        require(action in ("resume", "audit"), "expected directory")
        files, meta = read_archive(root)
        if args.restore:
            require(action == "resume" and meta["kind"] == "transfer", "transfer only")
            target = args.restore.absolute()
            target.mkdir(exist_ok=False)
            for name, data in files.items():
                path = local(target, name)
                path.parent.mkdir(parents=True, exist_ok=True)
                with path.open("xb") as stream:
                    stream.write(data)
            docs = {key: value for key, value in files.items() if key.startswith(DOCS)}
            local(target, MANIFEST).write_bytes(encode(dict(meta, kind="standard", files=hashes(docs))))
        report(meta, files)
        return
    manifest = local(root, MANIFEST)
    if action == "init":
        require(not manifest.exists(), "already initialized")
        manifest.parent.mkdir(parents=True, exist_ok=True)
        for name, hint in zip(PAGES, HINTS):
            path = local(root, DOCS + name)
            if not path.exists():
                path.write_text(f"# {name[:-3]}\n\n未验证：{hint}\n", encoding="utf-8")
    previous = json.loads(manifest.read_bytes()) if manifest.exists() else {}
    require(previous or action == "init", "init first")
    files = {DOCS + name: local(root, DOCS + name).read_bytes() for name in PAGES}
    state = git(root)
    if action in ("resume", "audit"):
        hashes(files)
        report(previous, files)
        print("live git:", state)
        require(previous["files"] == hashes(files), "handoff drift")
        print("git changed:", previous["git"] != state)
        return
    now = datetime.now(timezone.utc)
    meta = dict(project=previous.get("project", str(uuid.uuid4())), utc=now.isoformat(), git=state, kind="standard")
    if action == "transfer":
        meta["kind"] = "transfer"
        for line in local(root, "transfer.files").read_text(encoding="utf-8-sig").splitlines() + ["transfer.files"]:
            if not line or line.startswith("#"):
                continue
            require(not line.lower().startswith(DOCS), "handoff already included")
            path = local(root, line)
            require(path.is_file() and path.stat().st_size <= LIMIT, "invalid file")
            files[line] = path.read_bytes()
            require(sum(map(len, files.values())) < LIMIT, "transfer too large")
    elif args.light and action == "pack":
        meta["kind"] = "light"
        files = {DOCS + PAGES[index]: files[DOCS + PAGES[index]] for index in (0, 1, 3, 8)}
    meta["files"] = hashes(files)
    if action in ("init", "save"):
        temp = manifest.with_name(uuid.uuid4().hex + ".tmp")
        temp.write_bytes(encode(meta))
        os.replace(temp, manifest)
        print(manifest)
        return
    require(previous["files"] == hashes({DOCS + name: local(root, DOCS + name).read_bytes() for name in PAGES}), "save first")
    destination = args.out.resolve()
    require(not destination.is_relative_to(root), "choose output outside project")
    destination.mkdir(parents=True, exist_ok=True)
    revision = (state["commit"] or "no-head")[:12]
    file_id = str(uuid.UUID(meta["project"]))
    archive = destination / f"{file_id}-{now:%Y%m%dT%H%M%S%fZ}-{revision}-{meta['kind']}.zip"
    with zipfile.ZipFile(archive, "x", zipfile.ZIP_DEFLATED) as bundle:
        bundle.writestr(MANIFEST, encode(meta))
        for name, data in files.items():
            bundle.writestr(name, data)
    read_archive(archive)
    print(archive, digest(archive.read_bytes()))


if __name__ == "__main__":
    main()
