from pathlib import Path
import json,re
r=Path(__file__).resolve().parent.parent
m=json.loads((r/"RELEASE-UI-TEST228.json").read_text())
s=(r/"loader-ui-test.lua").read_text()
expected=re.search(r'meta.revision=="([^"]+)"',s).group(1)
assert expected==m["revision"],(expected,m["revision"])
assert m["licensed"] is True
print("PASS test loader manifest revision contract")
