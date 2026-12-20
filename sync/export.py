#!/usr/bin/python3
import pwd, os, sys, json, re, tempfile, subprocess, time
from pathlib import Path

home = Path.home()
state = Path(os.getenv("XDG_STATE_HOME", home / ".local/state")) / "caelestia"
dest = Path("/var/lib/vesper")
dest.mkdir(exist_ok=True, mode=0o755)


def publish(name, data):
    with tempfile.NamedTemporaryFile(dir=dest, delete=False) as f:
        f.write(data)
    os.chmod(f.name, 0o644)
    os.replace(f.name, dest / name)


def stamp(p):
    try:
        s = p.stat()
        return p, s.st_ino, s.st_mtime_ns, s.st_size
    except OSError:
        return p, None


def update(name, path):
    if name == "live.mp4":
        # Drop the old clip first so it never plays over a different still.
        (dest / "live.ini").unlink(missing_ok=True)
        (dest / name).unlink(missing_ok=True)
        if "--no-live" in sys.argv:
            return
        script = Path(__file__).with_name("live.sh")
        subprocess.run(["/bin/sh", str(script), str(path), str(dest / name)], check=True)
        if (dest / name).exists():
            publish("live.ini", b"[General]\nlive=true\n")
        return
    if name == "palette.ini":
        colours = json.loads(path.read_text())["colours"]
        lines = ["[General]"]
        if "--avatar" in sys.argv:
            lines.append("avatarUser=" + pwd.getpwuid(os.getuid()).pw_name)
        for key in [
            "primary",
            "onPrimary",
            "surfaceContainerHighest",
            "onSurface",
            "background",
            "error",
        ]:
            value = colours[key]
            if not re.fullmatch("[a-fA-F0-9]{6}", value):
                raise ValueError(key)
            lines.append(f"{key}={value}")
        publish(name, ("\n".join(lines) + "\n").encode())
    elif name == "avatar.png" and ("--avatar" not in sys.argv or not path.exists()):
        (dest / name).unlink(missing_ok=True)
    else:
        subprocess.run(
            [
                "/bin/sh",
                str(Path(__file__).with_name("still.sh")),
                str(path),
                str(dest / name),
            ],
            check=True,
        )


seen = {}
while True:
    wall = state / "wallpaper/current"
    try:
        selected = Path((state / "wallpaper/path.txt").read_text().strip())
        if selected.is_absolute() and selected.is_file():
            wall = selected
    except OSError:
        pass
    for name, path in [
        ("palette.ini", state / "scheme.json"),
        ("avatar.png", home / ".face"),
        ("wall.png", wall),
        ("live.mp4", wall),
    ]:
        key = stamp(path)
        if seen.get(name) == key:
            continue
        try:
            update(name, path)
        except (
            OSError,
            ValueError,
            TypeError,
            KeyError,
            subprocess.SubprocessError,
        ) as exc:
            print(name, exc, flush=True)
        seen[name] = key
    if "--once" in sys.argv:
        break
    time.sleep(2)
