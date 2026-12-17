#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
kit="$work/jam-managed-workspace"
"$root/mixins/jam-managed-workspace-v3/stage.sh" "$kit"
legacy="$root/mixins/jam-managed-workspace"
diff -r "$legacy/files" "$kit/files"
sbx kit validate "$kit" >/dev/null
sbx kit inspect "$kit" --json > "$work/inspection.json"
python3 - "$legacy/spec.yaml" "$work/inspection.json" <<'PY'
import json
import re
import sys
from pathlib import Path

legacy, inspection = map(Path, sys.argv[1:])
kit = json.loads(inspection.read_text())
assert kit["schemaVersion"] == "3" and kit["kind"] == "mixin"
assert kit["name"] == "jam-managed-workspace"
allowed = re.findall(r'^\s*-\s+["\']?([^"\'\s]+:443)["\']?\s*$', legacy.read_text(), re.M)
assert len(allowed) == 34
assert sorted(kit["permissions"]["network"]["allow"]) == sorted(allowed)
[github] = kit["credentials"]
assert github["service"] == "github" and not github.get("required", False)
api_key = github["apiKey"]
assert api_key["name"] == "GITHUB_TOKEN" and api_key["proxyManaged"] is True
assert {(entry["domain"], entry["header"], entry["format"], entry.get("username"))
        for entry in api_key["inject"]} == {
    ("api.github.com", "Authorization", "Bearer %s", None),
    ("raw.githubusercontent.com", "Authorization", "Bearer %s", None),
    ("github.com", "Authorization", "Basic %s", "x-access-token"),
}
[install] = kit["setup"]["install"]
assert install["user"] == "agent"
assert not kit.get("commands") and not kit.get("agentContext")
assert not any(phase != "install" and hooks for phase, hooks in kit["setup"].items())
PY
printf 'managed-workspace-v3: ok\n'
