#!/usr/bin/env python3
"""Build a runtime-only ZIP with a manifest scoped to the runtime inventory."""
from __future__ import annotations
import argparse
import hashlib
from pathlib import Path, PurePosixPath
import zipfile

ROOT = Path(__file__).resolve().parents[1]
PACKAGE_NAME = "execution-plan-auditor-v2.2.0"
FORBIDDEN_PARTS = {"evaluation", "tests", "docs", "deployment", "__pycache__"}


def sha256_bytes(content: bytes) -> str:
    return hashlib.sha256(content).hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    output = args.output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)

    entries = [
        line.strip()
        for line in (ROOT / "deployment/runtime-files.txt").read_text(encoding="utf-8").splitlines()
        if line.strip() and not line.lstrip().startswith("#")
    ]
    files: set[Path] = set()
    for entry in entries:
        pp = PurePosixPath(entry)
        if pp.is_absolute() or ".." in pp.parts or "\\" in entry:
            raise ValueError(f"Unsafe Runtime allowlist path: {entry}")
        candidate = (ROOT / Path(*pp.parts)).resolve()
        try:
            candidate.relative_to(ROOT.resolve())
        except ValueError as exc:
            raise ValueError(f"Runtime path escapes package root: {entry}") from exc
        if candidate.is_dir():
            files.update(path for path in candidate.rglob("*") if path.is_file())
        elif candidate.is_file():
            files.add(candidate)
        else:
            raise FileNotFoundError(f"Runtime entry not found: {entry}")

    # The Development manifest covers the whole Development package and must not
    # be copied to a smaller Runtime archive. Rebuild a manifest for the exact
    # Runtime file set, excluding the manifest itself.
    files = {
        path for path in files
        if path.name != "MANIFEST.sha256"
        and "__pycache__" not in path.parts
        and path.suffix not in {".pyc", ".pyo"}
    }
    for path in files:
        rel_parts = path.relative_to(ROOT).parts
        if any(part in FORBIDDEN_PARTS for part in rel_parts):
            raise RuntimeError(f"Runtime allowlist includes evaluator/development material: {path}")

    manifest_lines = []
    for path in sorted(files, key=lambda p: p.relative_to(ROOT).as_posix()):
        rel = path.relative_to(ROOT).as_posix()
        manifest_lines.append(f"{sha256_bytes(path.read_bytes())}  ./{rel}")
    manifest = ("\n".join(manifest_lines) + "\n").encode("utf-8")

    if output == ROOT or ROOT in output.parents:
        raise RuntimeError("Output ZIP must be outside the package root")
    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in sorted(files, key=lambda p: p.relative_to(ROOT).as_posix()):
            archive.write(path, Path(PACKAGE_NAME) / path.relative_to(ROOT))
        archive.writestr((Path(PACKAGE_NAME) / "MANIFEST.sha256").as_posix(), manifest)
    print(f"Created {output} with {len(files)} runtime files plus a Runtime-scoped manifest")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
