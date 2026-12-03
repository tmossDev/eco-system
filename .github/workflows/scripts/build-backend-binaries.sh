#!/usr/bin/env bash
set -euo pipefail

mkdir -p build/bin
built_bins=()

if [[ "${BUILD_USER_MANAGEMENT:-false}" == "true" ]]; then
  go test ./capabilities/user-management/presentation/user-gateway/routes -run 'TestGatewayFunctional'
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o build/bin/user-service ./capabilities/user-management/application/user-service/cmd
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o build/bin/user-gateway ./capabilities/user-management/presentation/user-gateway/cmd
  built_bins+=(build/bin/user-service build/bin/user-gateway)
fi

if [[ "${BUILD_PRODUCT_MANAGEMENT:-false}" == "true" ]]; then
  go test ./capabilities/product-management/presentation/product-gateway/routes -run 'TestProductGatewayFunctional'
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o build/bin/product-service ./capabilities/product-management/application/product-service/cmd
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o build/bin/product-gateway ./capabilities/product-management/presentation/product-gateway/cmd
  built_bins+=(build/bin/product-service build/bin/product-gateway)
fi

if [[ "${BUILD_ORDER_MANAGEMENT:-false}" == "true" ]]; then
  go test ./capabilities/order-management/presentation/order-gateway/routes
  go test ./capabilities/order-management/application/order-service/routes
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o build/bin/order-service ./capabilities/order-management/application/order-service/cmd
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o build/bin/order-gateway ./capabilities/order-management/presentation/order-gateway/cmd
  built_bins+=(build/bin/order-service build/bin/order-gateway)
fi

if [[ "${BUILD_ONLINE_STOREFRONT:-false}" == "true" ]]; then
  go test ./capabilities/online-storefront/presentation/cart-gateway/routes
  go test ./capabilities/online-storefront/presentation/storefront-gateway/routes
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o build/bin/cart-gateway ./capabilities/online-storefront/presentation/cart-gateway/cmd
  CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o build/bin/storefront-gateway ./capabilities/online-storefront/presentation/storefront-gateway/cmd
  built_bins+=(build/bin/cart-gateway build/bin/storefront-gateway)
fi

if [[ "${#built_bins[@]}" -eq 0 ]]; then
  echo "No backend binaries selected."
  exit 0
fi

file "${built_bins[@]}"
