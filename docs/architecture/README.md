# Architecture conventions

Eco System follows a capability-first monorepo structure inspired by
Domain-Driven Design and Clean Architecture.

```text
capabilities/   business responsibilities
shared/         reusable libraries and public contracts
platform/       databases, storage, CI/CD, and other runtime dependencies
deployments/    Helm releases and environment composition
```

Inside a capability, dependencies point inward:

```text
presentation → application → domain ← infrastructure
```

Presentation code translates external requests. Application code orchestrates
use cases. Domain code stays independent of frameworks and storage.
Infrastructure implements domain ports. Shared code stays generic and cannot
own a capability's business decisions.

Helm dependency archives under `*/charts/*.tgz` are generated build output and
are intentionally not part of the repository. Regenerate them with
`helm dependency build <chart-directory>` when rendering or deploying charts.
