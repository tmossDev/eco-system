# Eco System Change Log

## v2.0.0 - 2026-12-04

### Breaking Changes
- Reorganized the repository from a feature-oriented layout into a capability-first monorepo.
- Moved business code under capability domains, applications, infrastructure, and presentation layers.
- Separated reusable code into `shared/`, runtime platform services into `platform/`, and Helm releases into `deployments/`.
- Replaced implicit cross-component dependencies with explicit shared contracts and capability boundaries.

### Added
- Domain-Driven Design structure for user, product, order, and online-storefront capabilities.
- Nx project metadata, scope tags, and affected-project detection for targeted builds and deployments.
- Architecture boundary validation through `pnpm check:architecture`.
- Shared frontend packages for authentication and cross-capability administration features.
- Consolidated technical documentation and repository-level getting-started guidance.

### Changed
- Updated GitHub Actions workflows to build, test, and deploy only affected capabilities.
- Standardized backend, frontend, Storybook, and infrastructure packaging around reusable Helm charts.
- Expanded foundation and application deployment configuration across main and feature namespaces.

### Previous Releases
- Historical `1.x` releases are preserved in [CHANGELOG-v1.md](CHANGELOG-v1.md).
