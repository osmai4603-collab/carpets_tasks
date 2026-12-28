#!/usr/bin/env python3
"""Verify the pinned Execution Plan Engineering v4.1.0 package identity without executing its code."""
from __future__ import annotations
import argparse, hashlib, json, re, stat, sys, zipfile
from pathlib import Path, PurePosixPath

PINNED_VERSION = '4.1.0'
PINNED_ARCHIVE_SHA256 = 'c739b879cdf3d542767fa0a051b4fb689bb85934f0339d8581a070cab6bc9019'
EXPECTED_SCHEMAS = {
 'plan-manifest.schema.json':'urn:execution-plan:manifest:2.1.0',
 'work-package.schema.json':'urn:execution-plan:work-package:1.1.0',
 'execution-contract.schema.json':'urn:tca:execution-contract:1.0.0',
 'verification-contract.schema.json':'urn:tca:verification-contract:1.0.0',
 'execution-record.schema.json':'urn:tca:execution-record:1.0.0',
 'verification-record.schema.json':'urn:tca:verification-record:1.0.0',
 'completion-decision.schema.json':'urn:tca:completion-decision:1.0.0',
}

def sha(path: Path) -> str:
    h=hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda:f.read(1024*1024),b''): h.update(chunk)
    return h.hexdigest()

def verify_tree(root: Path) -> list[str]:
    errors=[]; mf=root/'MANIFEST.sha256'
    if not mf.is_file(): return ['MANIFEST.sha256 is missing']
    entries={}
    for n,line in enumerate(mf.read_text(encoding='utf-8').splitlines(),1):
        if not line.strip(): continue
        try: digest,raw=line.split('  ',1)
        except ValueError: errors.append(f'MANIFEST.sha256 line {n}: invalid format'); continue
        rel=raw.removeprefix('./'); pp=PurePosixPath(rel)
        if pp.is_absolute() or '..' in pp.parts or '\\' in rel:
            errors.append(f'MANIFEST.sha256 line {n}: unsafe path'); continue
        if rel in entries: errors.append(f'MANIFEST.sha256 duplicate path: {rel}')
        entries[rel]=digest.lower(); p=root/rel
        try: p.resolve().relative_to(root.resolve())
        except ValueError: errors.append(f'MANIFEST.sha256 path escapes root: {rel}'); continue
        if not p.is_file(): errors.append(f'MANIFEST.sha256 file missing: {rel}')
        elif sha(p)!=digest.lower(): errors.append(f'MANIFEST.sha256 hash mismatch: {rel}')
    actual={p.relative_to(root).as_posix() for p in root.rglob('*') if p.is_file() and p.name!='MANIFEST.sha256' and '__pycache__' not in p.parts}
    for x in sorted(actual-set(entries)): errors.append(f'unmanifested file: {x}')
    for x in sorted(set(entries)-actual): errors.append(f'missing manifest entry: {x}')
    return errors

def verify_archive_tree(archive: Path, root: Path) -> list[str]:
    """Prove the supplied directory is byte-for-byte the content of the pinned ZIP."""
    errors=[]
    try:
        with zipfile.ZipFile(archive, 'r') as zf:
            infos=[info for info in zf.infolist() if not info.is_dir() and '__pycache__' not in PurePosixPath(info.filename).parts]
            names=[PurePosixPath(info.filename) for info in infos]
            if not names:
                return ['planner archive contains no files']
            if any(p.is_absolute() or '..' in p.parts or '\\' in info.filename for p,info in zip(names,infos)):
                return ['planner archive contains an unsafe member path']
            roots={p.parts[0] for p in names if len(p.parts)>1}
            if len(roots)!=1:
                return ['planner archive must contain exactly one package-root directory']
            prefix=next(iter(roots))
            archive_paths={}
            for info,pp in zip(infos,names):
                mode=(info.external_attr >> 16) & 0o170000
                if mode==stat.S_IFLNK:
                    errors.append(f'planner archive contains a symbolic link: {info.filename}')
                    continue
                if not pp.parts or pp.parts[0]!=prefix or len(pp.parts)<2:
                    errors.append(f'planner archive member is outside its package root: {info.filename}')
                    continue
                rel=PurePosixPath(*pp.parts[1:]).as_posix()
                if rel in archive_paths:
                    errors.append(f'planner archive has duplicate member: {rel}')
                    continue
                archive_paths[rel]=info
            actual={p.relative_to(root).as_posix() for p in root.rglob('*') if p.is_file() and '__pycache__' not in p.parts}
            for rel in sorted(set(archive_paths)-actual):
                errors.append(f'package-root is missing archive member: {rel}')
            for rel in sorted(actual-set(archive_paths)):
                errors.append(f'package-root has file not present in archive: {rel}')
            for rel,info in archive_paths.items():
                target=root/rel
                if not target.is_file():
                    continue
                h=hashlib.sha256()
                with zf.open(info,'r') as stream:
                    for chunk in iter(lambda:stream.read(1024*1024),b''):
                        h.update(chunk)
                if h.hexdigest()!=sha(target):
                    errors.append(f'package-root bytes differ from exact archive member: {rel}')
    except (OSError, zipfile.BadZipFile, RuntimeError, ValueError) as exc:
        errors.append(f'cannot compare archive contents with package-root: {exc}')
    return errors

def version_from_skill(root: Path) -> str | None:
    p=root/'execution-plan-engineering'/'SKILL.md'
    if not p.is_file(): return None
    m=re.search(r'^version:\s*["\']?([^"\'\s]+)',p.read_text(encoding='utf-8'),re.M)
    return m.group(1) if m else None

def validate_schemas(root: Path) -> list[str]:
    errors=[]; base=root/'execution-plan-engineering'/'contracts'/'schemas'
    for name,expected in EXPECTED_SCHEMAS.items():
        p=base/name
        if not p.is_file(): errors.append(f'missing required schema: {name}'); continue
        try: doc=json.loads(p.read_text(encoding='utf-8'))
        except Exception as exc: errors.append(f'invalid schema JSON {name}: {exc}'); continue
        if doc.get('$schema')!='https://json-schema.org/draft/2020-12/schema': errors.append(f'{name}: unexpected JSON Schema dialect')
        if doc.get('$id')!=expected: errors.append(f'{name}: expected $id {expected}, got {doc.get("$id")}')
    return errors

def main() -> int:
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--archive',type=Path,required=True,help='Exact planner ZIP archive')
    ap.add_argument('--package-root',type=Path,help='Extracted planner package root (containing MANIFEST.sha256)')
    args=ap.parse_args(); errors=[]; archive=args.archive.resolve()
    if not archive.is_file(): print('BLOCKED: archive not found'); return 2
    digest=sha(archive)
    if digest!=PINNED_ARCHIVE_SHA256: errors.append(f'archive SHA-256 mismatch: expected {PINNED_ARCHIVE_SHA256}, got {digest}')
    if args.package_root:
        root=args.package_root.resolve()
    else:
        print('BLOCKED: --package-root is required; this verifier does not extract archives for safety'); return 2
    if not root.is_dir(): errors.append('package root does not exist')
    else:
        errors.extend(verify_archive_tree(archive, root))
        if version_from_skill(root)!=PINNED_VERSION: errors.append(f'planner skill version mismatch; expected {PINNED_VERSION}, got {version_from_skill(root)}')
        errors.extend(verify_tree(root))
        errors.extend(validate_schemas(root))
    if errors:
        for e in errors: print('ERROR: '+e)
        print(f'FAIL: {len(errors)} planner package identity/integrity issue(s)'); return 1
    print(f'PASS: exact planner archive SHA-256 {digest} and extracted package-root bytes match')
    print('PASS: planner skill version 4.1.0, internal manifest and all seven TCA/manifest schema identities verified')
    print('NOTE: this verifies package identity and artifact integrity only; it does not qualify planner behavior or validate a plan.')
    return 0
if __name__=='__main__': raise SystemExit(main())
