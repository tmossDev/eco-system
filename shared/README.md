# Shared code

`shared/` contains reusable technical libraries and intentionally small
cross-capability contracts. It must not contain business rules owned by one
capability.

- `backend/` contains configuration, transport, persistence helpers, and
  public API contracts such as the catalog read model.
- `frontend/` contains Angular feature libraries, design-system packages, and
  Storybook.
