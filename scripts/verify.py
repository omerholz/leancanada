#!/usr/bin/env python3
"""Build each Lake package, audit compiled declarations and check generated files."""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
AUDIT = ROOT / "scripts" / "Audit.lean"
LAKEFILES = {"lakefile.lean", "lakefile.toml"}


def directories(root, *, within_package=False):
    """Prune build outputs and downloaded dependencies before walking them."""
    for path, dirs, files in os.walk(root):
        if within_package and Path(path) != root and LAKEFILES.intersection(files):
            dirs.clear()
            continue
        dirs[:] = sorted(d for d in dirs if not d.startswith(".") and
                         d not in {"build", "node_modules", "scripts"})
        yield Path(path), files


def modules(package):
    """Package modules use the standard layout (Foo/Bar.lean is Foo.Bar)."""
    result = {}
    for directory, files in directories(package, within_package=True):
        for file in sorted(files):
            if file.endswith(".lean") and file != "lakefile.lean":
                source = (directory / file).relative_to(package)
                result[".".join(source.with_suffix("").parts)] = source.as_posix()
    if not result:
        raise SystemExit(f"No Lean modules found in {package}")
    return result


def index(entries, sources):
    """Use Lean's source positions so comments and generated helpers do not become rows."""
    rows = []
    for entry in entries:
        name = entry["name"]
        short = name.rsplit(".", 1)[-1]
        match = re.match(r"issue_(\d+)_", short)
        case = int(match[1]) if match else 0
        label = str(case) if case else ("Invariant" if short.startswith("positive_") else "—")
        source = sources[entry["module"]]
        line = entry["line"]
        axioms = ", ".join(f"`{a}`" for a in sorted(entry["axioms"])) or "None"
        link = f"[`{name}`]({source}#L{line})"
        row = f"| {label} | {link} | {axioms} |"
        group = 0 if label == "Invariant" else 1 if case else 2
        rows.append(((group, case, source, line), row))

    return "\n".join([
        "# Theorem index", "",
        f"{len(rows)} named theorems with source locations. Each link opens the declaration.",
        "Axiom dependencies include those inherited through other declarations.", "",
        "Generated from compiled Lean modules by `python3 scripts/verify.py --write` "
        "at the repository root.", "",
        "| Case | Theorem | Axioms |", "|---|---|---|",
        *(row for _, row in sorted(rows)), "",
    ])


def verify(package, write):
    print(f"Verifying {package.relative_to(ROOT)}", flush=True)

    def run_script(name):
        script = package / "scripts" / name
        if script.is_file():
            subprocess.run([sys.executable, script] + (["--write"] if write else []),
                           cwd=package, check=True)

    run_script("sources.py")
    sources = modules(package)
    # Build default targets and also check modules omitted from umbrella imports.
    subprocess.run(["lake", "--wfail", "build"], cwd=package, check=True)
    subprocess.run(["lake", "--wfail", "build", *sources.values()], cwd=package, check=True)
    cmd = ["lake", "env", "lean", "-DwarningAsError=true", "--run", AUDIT, *sources]
    result = subprocess.run(cmd, cwd=package, text=True, stdout=subprocess.PIPE)
    if result.returncode:
        sys.exit(result.stdout or f"Audit failed for {package}")
    entries = json.loads(result.stdout)
    print(f"Audited {len(sources)} modules, indexed {len(entries)} theorems", flush=True)
    target = package / "THEOREMS.md"
    expected = index(entries, sources).encode("utf-8")
    if write:
        target.write_bytes(expected)
    elif not target.is_file() or target.read_bytes() != expected:
        sys.exit(f"Stale {target.relative_to(ROOT)}. Run python3 scripts/verify.py --write")
    run_script("explorer.py")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="refresh generated files")
    args = parser.parse_args()
    packages = [p for p, files in directories(ROOT) if LAKEFILES.intersection(files)]
    if not packages:
        sys.exit("No Lake packages found")
    for package in packages:
        if not (package / "lean-toolchain").is_file():
            sys.exit(f"Missing lean-toolchain in {package}")
        verify(package, args.write)


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as error:
        sys.exit(error.returncode)
