"""Check that TEST285 packaging updates the executor and loader as one release."""
from pathlib import Path
import hashlib
import importlib.util
import json
import tempfile

root = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("sync_modes285_test", root / "tools" / "sync_modes285_test.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

with tempfile.TemporaryDirectory() as name:
    folder = Path(name)
    artifact = folder / "Arise.lua"
    report = folder / "PROTECTION.json"
    loader = folder / "loader-modes285-r6-test.lua"
    workspace = folder / "workspace"
    original = b"-- VYKRON-ARISE-MODES-TEST285\n-- STUDYHUB-LICENSED-1\nprotected test"
    artifact.write_bytes(original)
    report.write_text(json.dumps({"ok": True, "artifactBytes": len(original), "artifactSHA256": hashlib.sha256(original).hexdigest()}), encoding="utf-8")
    url = "https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-modes285/loader-modes285-r6-test.lua"
    loader.write_text(f"assert(#source==1 and source:find('VYKRON-ARISE-MODES-TEST285',1,true),'expected TEST285 / 1 bytes')\nlocal entry='{url}'\n", encoding="utf-8")
    target = workspace / "VykronHub" / "Modes285-test"
    target.mkdir(parents=True)
    (target / "Arise.lua").write_bytes(b"old package")
    size, digest = module.install(artifact, report, loader, workspace)
    assert size == len(original) and digest == hashlib.sha256(original).hexdigest()
    assert (target / "Arise.lua").read_bytes() == original
    assert (target / "Arise-previous-backup.lua").read_bytes() == b"old package"
    assert url in (target / "Hub.luau").read_text(encoding="utf-8")
    assert f"assert(#source=={size}" in loader.read_text(encoding="utf-8")
    assert f"expected TEST285 / {size} bytes" in loader.read_text(encoding="utf-8")
    artifact.write_bytes(b"corrupt")
    try:
        module.install(artifact, report, loader, workspace)
    except ValueError:
        pass
    else:
        raise AssertionError("invalid artifact was accepted")
    assert (target / "Arise.lua").read_bytes() == original

print("MODES285_SYNC_PASS")
