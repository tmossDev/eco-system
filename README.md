# Eco System

Eco System is a capability-first monorepo for an online store platform. It
contains customer storefronts and administration apps for users, products, and
orders.

## Repository layout

```text
capabilities/  Business capabilities and deployable applications
shared/        Reusable Go packages and Angular libraries
platform/      Postgres, Liquibase, MinIO, and Nexus
deployments/   Shared Helm chart and umbrella releases
docs/          Architecture and manual deployment notes
scripts/       Repository validation and local ingress tools
```

Backend services are written in Go. Frontends are Angular applications managed
by pnpm and Nx. Kubernetes releases are assembled with Helm.

Each capability owns its domain, application, infrastructure, presentation,
and tests. Architecture dependencies flow inward:

```text
presentation -> application -> domain <- infrastructure
```

Shared code must remain generic and must not own another capability's business
rules. See [Architecture conventions](docs/architecture/README.md).

## Getting started

Use Node.js 24 and pnpm 11.

```sh
corepack pnpm install --frozen-lockfile
```

Run frontend development projects:

```sh
corepack pnpm dev
```

Run the complete test suite:

```sh
corepack pnpm test
```

Run focused checks:

```sh
corepack pnpm test:go
corepack pnpm test:frontend
corepack pnpm check:architecture
corepack pnpm build
```

The Docker Compose file is only a partial local setup for the user service and
gateway. The primary deployment environment is Kubernetes.

## Platform

The deployed platform uses four namespace-level areas:

- `eco-cicd`: Nexus container registry.
- `eco-foundation`: Postgres, Liquibase migrations, and MinIO.
- `eco-test`: the main application deployment.
- Feature PR namespaces: isolated application deployments derived from branch
  names.

Hostnames follow this pattern:

```text
<namespace>.<application>.<base-domain>
```

The homelab values live in
[config/hp-prodesk-homelab.txt](config/hp-prodesk-homelab.txt).

## Deploying

The GitHub Actions deployment workflow supports:

- `all`: deploy CI/CD, foundation, and applications.
- `ci-cd`: deploy or update Nexus.
- `foundation`: deploy shared infrastructure.
- `application`: build and deploy application workloads.

Pushes to `main` deploy affected application capabilities. Pull requests create
changed-feature deployments in a branch-derived namespace. Add the
`deploy:full-feature` label to deploy the complete application set and foundation
when required.

Deployments require a self-hosted Linux runner with Go, Node.js 24, pnpm,
Docker, Helm, kubectl, and access to a Kubernetes cluster. The repository
configuration uses GitHub secrets such as `KUBE_CONFIG_B64`,
`POSTGRES_PASSWORD`, `LIQUIBASE_PASSWORD`, `APP_PASSWORD`, and optional Nexus
and TLS secrets.

For local ingress, use the repository proxy:

```sh
scripts/local-ingress-proxy.py
```

See [docs/repo/README.md](docs/repo/README.md) for Helm rendering and manual
deployment instructions.

## Maintenance

- [CHANGELOG.md](CHANGELOG.md): current release history.
- [CHANGELOG-v1.md](CHANGELOG-v1.md): previous `1.x` releases.
- [deployments/README.md](deployments/README.md): Helm release organization.
- [platform/README.md](platform/README.md): platform infrastructure.
- [docs/repo/README.md](docs/repo/README.md): detailed deployment procedures.
