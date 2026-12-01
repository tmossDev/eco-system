#!/usr/bin/env bash
set -euo pipefail

# Preserve existing short namespaces. Longer or descriptive branch names use
# a stable DNS-safe hash so deployment, image tags and cleanup agree.
[[ $# == 1 && "$1" == feature/* && "$1" != feature/ ]] || {
  echo 'Expected a non-empty feature/ branch name.' >&2
  exit 2
}
branch=$1
suffix=${branch#feature/}
if [[ "$suffix" =~ ^[a-z0-9]{1,10}$ && "$suffix" != default ]]; then
  printf '%s\n' "$suffix"
else
  digest=$(printf '%s' "$branch" | sha256sum)
  printf 'f-%s\n' "${digest:0:12}"
fi
