#!/usr/bin/env bash
set -euo pipefail

[[ $# == 2 ]] || { echo 'Usage: ensure-feature-namespace.sh NAMESPACE BRANCH' >&2; exit 2; }
namespace=$1
branch=$2
script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
expected=$($script_dir/feature-namespace.sh "$branch")
[[ "$namespace" == "$expected" ]] || { echo "Namespace does not match branch mapping." >&2; exit 1; }

# A missing or unrelated namespace is never adopted. Existing legacy feature
# namespaces may be adopted only by their original short branch name.
existing=$(kubectl get namespace "$namespace" --ignore-not-found -o json)
if [[ -z "$existing" ]]; then
  python3 - "$namespace" "$branch" <<'PY' | kubectl create -f -
import json, sys
print(json.dumps({"apiVersion":"v1", "kind":"Namespace", "metadata": {
    "name": sys.argv[1],
    "labels": {"eco-system-managed-by":"github-actions", "eco-system-deployment":"feature"},
    "annotations": {"eco-system.dev/feature-branch":sys.argv[2]}
}}))
PY
else
  python3 - "$namespace" "$branch" "$existing" <<'PY'
import json, sys
name, branch, raw = sys.argv[1:]
metadata = json.loads(raw).get('metadata', {})
labels = metadata.get('labels', {})
owner = metadata.get('annotations', {}).get('eco-system.dev/feature-branch')
if labels.get('eco-system-managed-by') != 'github-actions' or labels.get('eco-system-deployment') != 'feature':
    raise SystemExit(f'Refusing to use unrelated namespace {name}.')
if owner != branch and not (not owner and branch == f'feature/{name}'):
    raise SystemExit(f'Refusing to use namespace {name}: owned by another or unknown feature.')
PY
  kubectl annotate namespace "$namespace" "eco-system.dev/feature-branch=$branch" --overwrite >/dev/null
fi
