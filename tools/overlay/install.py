"""VCPDFR offline test overlay. Python 3.9+. Close the game first."""
import argparse
import hashlib
import json
import os
import re
import tempfile
from pathlib import Path

VERSION = "0.2.0-alpha"
DATA = Path(__file__).resolve().parent / "data"
HUD = "scripts/lib/leonida_patrol_hud.luau"
DRAW = "scripts/lib/ui_kit_draw.luau"
ALLOWED = re.compile(r"scripts/(?:leonida_patrol\.luau|lib/(?:leonida_patrol_[a-z]+\.luau|ui_kit_draw\.luau|vcpdfr_[a-z0-9_]+\.luau|leonida_ru_glyphs(?:\.png|_LICENSE\.txt)))")


def sha(b):
    return hashlib.sha256(b).hexdigest() if b is not None else None


def read(p):
    return p.read_bytes() if p.exists() else None


def safe(root, rel):
    if not ALLOWED.fullmatch(rel):
        raise ValueError(rel)
    p = root / rel
    if p.resolve() != p or p.is_symlink():
        raise ValueError(f"Link / Ссылка: {rel}")
    return p


def atomic(p, content):
    if content is None:
        p.unlink()
        return
    with tempfile.NamedTemporaryFile(dir=p.parent, delete=False) as f:
        temp = Path(f.name)
        try:
            f.write(content)
            f.flush()
            os.fsync(f.fileno())
        except Exception:
            f.close()
            temp.unlink()
            raise
    try:
        os.replace(temp, p)
    finally:
        temp.unlink(missing_ok=True)


def normalized(b):
    return b.decode("utf-8-sig").replace("\r\n", "\n")


def prepare(root, mode):
    changes = json.loads((DATA / "changes.json").read_text("utf8"))
    features = json.loads((DATA / "alpha.json").read_text("utf8"))
    preview = changes.pop("preview")
    if set(features) - set(changes):
        raise ValueError("Invalid feature overlay")
    before, after = {}, {}
    for rel, (original, patched, edits) in changes.items():
        p = safe(root, rel)
        raw = before[rel] = p.read_bytes()
        if rel == HUD and sha(raw) == preview:
            raw = Path(str(p) + ".ru-preview.bak").read_bytes()
        if sha(raw) != original:
            raise ValueError(f"Version mismatch / Другая версия: {rel}")
        if mode == "ru" or rel in features:
            combined = edits if mode == "ru" else []
            if rel in features:
                combined = combined + features[rel]["edits"]
                patched = features[rel][mode]
            for i, size, insert in sorted(combined, reverse=True):
                raw = raw[:i] + insert.encode() + raw[i+size:]
            if sha(raw) != patched:
                raise ValueError(rel)
        after[rel] = raw
    if mode == "ru":
        raw = before[DRAW] = safe(root, DRAW).read_bytes()
        text = normalized(raw)
        original, patched, edits = json.loads((DATA / "font.json").read_text("utf8"))
        if sha(text.encode()) == original:
            for i, size, insert in sorted(edits, reverse=True):
                text = text[:i] + insert + text[i+size:]
            crlf = b"\r\n" in raw
            encoding = "utf-8-sig" if raw.startswith(b"\xef\xbb\xbf") else "utf8"
            raw = (text.replace("\n","\r\n") if crlf else text).encode(encoding)
        if sha(normalized(raw).encode()) != patched:
            raise ValueError("VISE 0.9.1: " + DRAW)
        after[DRAW] = raw
        for name in ("vcpdfr_dict.luau", "vcpdfr_ru.luau", "leonida_ru_glyphs.png",
                     "leonida_ru_glyphs_LICENSE.txt"):
            p = DATA / name
            rel = "scripts/lib/" + p.name
            before[rel] = read(safe(root, rel))
            after[rel] = p.read_bytes()
            if before[rel] not in (None, after[rel]):
                raise ValueError(f"Conflict / Конфликт: {rel}")
    rel = "scripts/lib/vcpdfr_alpha.luau"
    before[rel] = read(safe(root, rel))
    after[rel] = (DATA / "vcpdfr_alpha.luau").read_bytes()
    if before[rel] not in (None, after[rel]):
        raise ValueError(f"Conflict / Конфликт: {rel}")
    return before, after


def run(root, mode, check=False):
    root = root.resolve(strict=True)
    backup = root / ".vcpdfr-test-01"
    if backup.resolve() != backup or backup.is_symlink():
        raise ValueError(backup)
    if mode != "restore":
        manifest = json.loads((DATA / "manifest.json").read_text("utf8"))
        for name in ("alpha.json", "vcpdfr_alpha.luau", "changes.json", "font.json", "vcpdfr_dict.luau", "vcpdfr_ru.luau",
                     "leonida_ru_glyphs.png", "leonida_ru_glyphs_LICENSE.txt"):
            if sha((DATA / name).read_bytes()) != manifest[name]:
                raise ValueError(name)
    if backup.exists():
        info = json.loads((backup / "state.json").read_text("utf8"))
        before, after = {}, {}
        for rel, (old, new) in info["files"].items():
            current = read(safe(root, rel))
            if sha(current) not in (old, new):
                raise ValueError(f"Modified / Изменён: {rel}")
            before[rel] = current
            after[rel] = None if old is None else (backup / rel).read_bytes()
            if sha(after[rel]) != old:
                raise ValueError(f"Backup / Копия: {rel}")
        if mode != "restore":
            if info.get("version") == VERSION and mode == info["mode"] and all(sha(before[k]) == v[1] for k,v in info["files"].items()):
                return "Already installed / Уже установлено"
            raise ValueError("Run restore first / Сначала выполните restore")
    else:
        if mode == "restore":
            return "No active backup / Нет активной копии"
        before, after = prepare(root, mode)
    files = [k for k in after if before[k] != after[k]]
    if check:
        return f"OK: {len(files)}"
    if mode != "restore":
        stage = Path(tempfile.mkdtemp(dir=root, prefix=".vcpdfr-stage-"))
        info = {"version":VERSION, "mode":mode, "files":{}}
        for rel in before:
            info["files"][rel] = [sha(before[rel]), sha(after[rel])]
            if before[rel] is not None:
                p = stage / rel
                p.parent.mkdir(parents=True, exist_ok=True)
                atomic(p, before[rel])
                if read(p) != before[rel]:
                    raise OSError(rel)
        atomic(stage / "state.json", json.dumps(info).encode())
        stage.rename(backup)
    done = []
    try:
        for rel in files:
            p = safe(root, rel)
            if read(p) != before[rel]:
                raise ValueError(rel)
            atomic(p, after[rel])
            done.append(rel)
            if read(p) != after[rel]:
                raise OSError(rel)
        if mode == "restore":
            backup.rename(Path(tempfile.mkdtemp(dir=root, prefix=".vcpdfr-history-")) / "original")
    except Exception:
        for rel in reversed(done):
            atomic(safe(root, rel), before[rel])
        raise
    return f"OK: {mode} ({len(files)})"


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("mode", choices=["ru","en","restore"])
    cli.add_argument("root", type=Path)
    cli.add_argument("--check", action="store_true")
    args = cli.parse_args()
    try:
        print(run(args.root, args.mode, args.check))
    except (OSError, ValueError, KeyError) as error:
        cli.exit(1, f"Error / Ошибка: {error}\n")
