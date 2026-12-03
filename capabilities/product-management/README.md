# Product management capability

Owns catalog, product media, promotion, discount, and pricing administration.

- `presentation/` contains the product gateway and admin web application.
- `application/product-service` runs product and promotion use cases.
- `domain/` contains catalog and promotion rules and ports.
- `infrastructure/persistence/` contains PostgreSQL adapters.
- Public catalog read responses cross the capability boundary through
  `shared/backend/package/product/model`.
