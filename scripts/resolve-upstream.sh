#!/usr/bin/env bash
# Resolves the current HEAD commit of every upstream repository listed in
# scripts/repos.sh and prints a JSON object {repo: sha256, ...}.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/repos.sh
source "$script_dir/repos.sh"

for repo in "${UPSTREAM_REPOS[@]}"; do
    sha="$(git ls-remote "https://github.com/$UPSTREAM_ORG/$repo.git" HEAD | cut -f1)"
    [ -n "$sha" ] || { echo "could not resolve HEAD of $repo" >&2; exit 1; }
    echo "$repo $sha"
done | python3 -c '
import json, sys
print(json.dumps(dict(line.split() for line in sys.stdin if line.strip()), sort_keys=True, indent=2))
'
