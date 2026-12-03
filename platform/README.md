# Platform

`platform/` contains the infrastructure that capabilities run on. It is not a
business capability.

- `foundation/` provides Postgres, Liquibase migrations, and MinIO.
- `ci-cd/` provides Nexus Repository Manager support.

The Helm release definitions for these components live under
`deployments/helm/platform/`.
