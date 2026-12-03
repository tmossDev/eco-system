# User management capability

Owns authentication, authorization, accounts, sessions, and user administration.

- `presentation/user-gateway` exposes the public and administrative HTTP API.
- `presentation/admin-web-app` is the administration frontend.
- `application/user-service` runs user use cases.
- `domain/user` contains user business rules and repository ports.
- `infrastructure/persistence/user` contains MySQL and PostgreSQL adapters.
- `tests/` records the capability test boundary; Go tests remain close to the
  package they exercise so package-level test isolation is preserved.
