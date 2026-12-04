#!/usr/bin/env bash
# Generates a complete PKGBUILD from packaging/PKGBUILD.in with every
# component pinned to the commits recorded in the state file.
#   usage: gen-pkgbuild.sh <state.json> <version> [template] [output]
set -euo pipefail
state="${1:?usage: gen-pkgbuild.sh <state.json> <version> [template] [output]}"
version="${2:?usage: gen-pkgbuild.sh <state.json> <version> [template] [output]}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
template="${3:-$script_dir/PKGBUILD.in}"
output="${4:-PKGBUILD}"

python3 - "$state" "$version" "$template" "$output" <<'EOF'
import json, re, sys

state, version, template, output = sys.argv[1:5]
with open(state) as f:
    commits = json.load(f)
with open(template) as f:
    text = f.read()

text = text.replace("@VERSION@", version)
for repo, sha in commits.items():
    placeholder = "@COMMIT_%s@" % repo.upper().replace("-", "_")
    if placeholder not in text:
        sys.exit("template has no placeholder for repo %s" % repo)
    text = text.replace(placeholder, sha)

leftover = re.findall(r"@[A-Z0-9_]+@", text)
if leftover:
    sys.exit("unresolved placeholders: %s" % ", ".join(sorted(set(leftover))))

with open(output, "w") as f:
    f.write(text)
print("wrote %s (version %s, %d pinned commits)" % (output, version, len(commits)))
EOF
