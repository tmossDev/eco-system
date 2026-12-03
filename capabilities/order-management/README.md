# Order management capability

Owns order history, fulfillment status transitions, and the order administration
frontend.

- `presentation/` contains the order gateway and admin web application.
- `application/order-service` runs order use cases.
- `domain/order` contains order models, lifecycle rules, and repository ports.
- `infrastructure/persistence/order` contains the PostgreSQL adapter.
