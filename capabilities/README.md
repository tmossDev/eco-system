# Capabilities

Each directory represents a business responsibility. A capability owns its
business rules, use cases, adapters, and deployable applications.

The standard shape is:

```text
capability/
├── presentation/       # HTTP gateways and frontend applications
├── application/        # use-case services and orchestration
├── domain/             # framework-independent business rules
├── infrastructure/     # persistence and external-system adapters
└── tests/              # capability-level test documentation and fixtures
```

Capabilities communicate through APIs, events, or contracts in `shared/`.
They must not import another capability's internal domain or infrastructure
packages.
