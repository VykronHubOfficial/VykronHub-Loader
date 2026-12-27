#!/usr/bin/env python3
"""Pin and install an Arise TEST285 protected build in the local executor.

Run after the modular protected build and before committing/pushing the loader.
The active runtime and settings are never touched.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import sys


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_ARTIFACT = ROOT.parent / "arise" / "dist" / "script-ofuscado.lua"
DEFAULT_REPORT = ROOT.parent / "arise" / "dist" / "PROTECTION.json"
DEFAULT_WORKSPACE = Path(os.environ.get("LOCALAPPDATA", "")) / "Potassium" / "workspace"
BRANCH = "test/arise-modes285"


def install(artifact: Path, report: Path, loader: Path, workspace: Path) -> tuple[int, str]:
    data = artifact.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    metadata = json.loads(report.read_text(encoding="utf-8"))
    if metadata.get("ok") is not True or metadata.get("artifactBytes") != len(data) or metadata.get("artifactSHA256") != digest:
        raise ValueError("The protected artifact does not match its successful build report")
    if not data.startswith(b"-- VYKRON-ARISE-MODES-TEST285\n-- STUDYHUB-LICENSED-1\n"):
        raise ValueError("The artifact is not the licensed Arise TEST285 build")
    if not re.fullmatch(r"loader-modes285-r[0-9]+-test\.lua", loader.name):
        raise ValueError("Choose a versioned TEST285 loader entry")
    source = loader.read_text(encoding="utf-8")
    pin = re.search(r"assert\(#source==([0-9]+) and source:find\('VYKRON-ARISE-MODES-TEST285'", source)
    message = re.search(r"expected TEST285 / ([0-9]+) bytes", source)
    if not pin or not message or pin.group(1) != message.group(1):
        raise ValueError("The loader does not contain one consistent TEST285 package pin")
    updated = source.replace("assert(#source==" + pin.group(1), "assert(#source==" + str(len(data)), 1)
    updated = updated.replace("expected TEST285 / " + message.group(1) + " bytes", "expected TEST285 / " + str(len(data)) + " bytes", 1)
    url = f"https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/{BRANCH}/{loader.name}"
    if url not in updated:
        raise ValueError("The loader's Auto Execute entry points to another release")
    entry = "loadstring(game:HttpGet('" + url + "'..'?resume='..tostring(os.time()),false))()\n"

    target = workspace / "VykronHub" / "Modes285-test"
    target.mkdir(parents=True, exist_ok=True)
    local_artifact = target / "Arise.lua"
    local_entry = target / "Hub.luau"
    backup = target / "Arise-previous-backup.lua"
    if local_artifact.exists() and local_artifact.read_bytes() != data:
        shutil.copy2(local_artifact, backup)
    # Replace only after all artifact, report, and loader checks have passed.
    temp_artifact = target / "Arise.lua.new"
    temp_entry = target / "Hub.luau.new"
    temp_artifact.write_bytes(data)
    temp_entry.write_text(entry, encoding="utf-8", newline="")
    if hashlib.sha256(temp_artifact.read_bytes()).hexdigest() != digest:
        raise OSError("Local artifact write was not verified")
    temp_artifact.replace(local_artifact)
    temp_entry.replace(local_entry)
    if updated != source:
        loader.write_text(updated, encoding="utf-8", newline="")
    if hashlib.sha256(local_artifact.read_bytes()).hexdigest() != digest:
        raise OSError("Local executor package did not retain the expected hash")
    return len(data), digest


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--artifact", type=Path, default=DEFAULT_ARTIFACT)
    parser.add_argument("--report", type=Path, default=DEFAULT_REPORT)
    parser.add_argument("--loader", type=Path, default=ROOT / "loader-modes285-r7-test.lua")
    parser.add_argument("--workspace", type=Path, default=DEFAULT_WORKSPACE)
    args = parser.parse_args()
    try:
        size, digest = install(args.artifact, args.report, args.loader, args.workspace)
    except (OSError, ValueError, json.JSONDecodeError) as error:
        print(f"TEST285 sync failed: {error}", file=sys.stderr)
        return 1
    print(f"TEST285 synchronized: {size} bytes, sha256 {digest}")
    print(f"Executor path: {args.workspace / 'VykronHub' / 'Modes285-test'}")
    print("Commit and push the loader pin and protected runtime together.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
