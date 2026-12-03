#!/usr/bin/env bash
set -Eeuo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$root"

required_paths=(
  capabilities/user-management/presentation
  capabilities/user-management/application
  capabilities/user-management/domain
  capabilities/user-management/infrastructure
  capabilities/user-management/tests
  capabilities/product-management/presentation
  capabilities/product-management/application
  capabilities/product-management/domain
  capabilities/product-management/infrastructure
  capabilities/order-management/presentation
  capabilities/order-management/application
  capabilities/order-management/domain
  capabilities/order-management/infrastructure
  capabilities/online-storefront/presentation
  capabilities/online-storefront/domain
  capabilities/online-storefront/infrastructure
  shared/backend
  shared/frontend
  platform/foundation
  platform/ci-cd
  deployments/charts/app
  deployments/helm
)

status=0
for path in "${required_paths[@]}"; do
  if [[ -d "$path" ]]; then
    printf 'PASS: %s exists\n' "$path"
  else
    printf 'FAIL: missing %s\n' "$path" >&2
    status=1
  fi
done

forbidden_imports=(
  'capabilities/product-management/domain/'
  'capabilities/product-management/infrastructure/'
  'capabilities/user-management/domain/'
  'capabilities/order-management/domain/'
)

storefront_files=$(find capabilities/online-storefront -type f -name '*.go' -print)
for import_path in "${forbidden_imports[@]}"; do
  if [[ -n "$storefront_files" ]] && grep -nH -- "$import_path" $storefront_files; then
    printf 'FAIL: storefront imports capability internals: %s\n' "$import_path" >&2
    status=1
  fi
done

if grep -RIn --include='*.go' --include='*.json' --include='*.yaml' --include='*.yml' \
  -E '(^|[^/A-Za-z0-9_-])(user-management|product-management|order-management|online-storefront|shared-components|foundation|ci-cd)/' \
  capabilities shared platform deployments >/dev/null; then
  printf 'FAIL: found a legacy repository-root path reference\n' >&2
  status=1
else
  printf 'PASS: no legacy repository-root path references\n'
fi

exit "$status"
