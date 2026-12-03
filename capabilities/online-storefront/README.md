# Online storefront capability

Owns the customer-facing storefront, cart, checkout, and order history flows.

- `presentation/` contains the storefront web app and HTTP gateways.
- `domain/` contains cart and customer-order rules.
- `infrastructure/persistence/` contains cart and order PostgreSQL adapters.
- Product data is consumed through the shared catalog API contract rather than
  importing product-management internals.
