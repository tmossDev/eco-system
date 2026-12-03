# Eco System

Eco System is a capability-first monorepo for a simple online store platform.
It includes a customer storefront plus administration applications for users,
products, and orders.

Each business capability owns its domain and application code. Reusable
technical code lives in `shared/`, cluster dependencies live in `platform/`,
and Helm release definitions live in `deployments/`. Backend services are
written in Go, frontend applications are Angular apps managed with pnpm, and
Kubernetes releases are packaged with Helm.

See [CHANGELOG.md](CHANGELOG.md) for the project change log. The previous
detailed deployment README has been preserved at
[docs/repo/README.md](docs/repo/README.md).

## What Is Deployed

The deployed system is a small store platform:

- `online-storefront` provides the customer-facing web app, product catalog,
  authentication-aware cart, checkout, and order history.
- `user-management` provides user-service, user-gateway, and the admin web app
  for authentication and user administration.
- `product-management` provides product-service, product-gateway, and the
  product admin web app for catalog and promotion management.
- `order-management` provides order-service, order-gateway, and the order admin
  web app for order lifecycle and fulfillment workflows.
- `shared` provides reusable Go packages, Angular libraries, and Storybook.
- `platform/foundation` provides the shared database, migrations, and object
  storage.
- `platform/ci-cd` provides Nexus Repository Manager for container images built
  by the GitHub Actions pipeline.

## Repository Structure

```text
.
├── capabilities/
│   ├── user-management/
│   │   ├── presentation/       # gateways and web applications
│   │   ├── application/        # deployable use-case services
│   │   ├── domain/              # business models, policies, and ports
│   │   ├── infrastructure/      # persistence adapters
│   │   └── tests/               # capability-level test notes and checks
│   ├── product-management/
│   ├── order-management/
│   └── online-storefront/
├── shared/
│   ├── backend/                 # reusable Go libraries and API contracts
│   └── frontend/                # Angular libraries and Storybook
├── platform/
│   ├── foundation/              # Postgres, Liquibase, and MinIO
│   └── ci-cd/                   # Nexus and CI/CD support
├── deployments/
│   ├── charts/app/              # shared reusable Helm chart
│   └── helm/                    # capability and platform release charts
├── docs/architecture/           # architecture conventions and decisions
└── scripts/                     # local validation and repository tooling
```

The architectural layers have one direction of dependency:

`presentation → application → domain ← infrastructure`

Capabilities may consume explicit contracts from `shared/`, but they do not
import another capability's internal domain or persistence packages. The
`check:architecture` script documents and verifies the most important boundary
rules.

## Technology

- **Backend:** Go, Fiber/Iris-style route layers, shared backend packages, and
  Postgres access.
- **Frontend:** Angular, TypeScript, Sass, pnpm workspaces, and Storybook.
- **Database:** Postgres with Liquibase migrations and seed scripts.
- **Storage:** MinIO for S3-compatible product media storage.
- **Containers:** Docker images for every backend, frontend, Storybook, and
  Liquibase migration job.
- **Orchestration:** Kubernetes, Helm, and namespace-scoped releases.
- **CI/CD:** GitHub Actions builds, tests, pushes images to Nexus, and deploys
  Helm releases.
- **Dependencies:** Renovate is configured for frontend, backend, Docker,
  GitHub Actions, and Helm dependency updates.

## Namespaces

The deployment pipeline is split into three namespace layers.

### `eco-cicd`

The CI/CD namespace is deployed first. It runs Nexus Repository Manager and a
hosted Docker registry named `eco-images`.

The GitHub runner builds backend and frontend images, pushes them into Nexus,
and later Kubernetes pulls those images from the same registry. The registry
address is configured in `config/hp-prodesk-homelab.txt`:

```sh
CI_CD_NAMESPACE=eco-cicd
NEXUS_DOCKER_REGISTRY=172.18.0.4:30500
NEXUS_HTTP_NODE_PORT=31328
NEXUS_DOCKER_NODE_PORT=30500
IMAGE_NAMESPACE=eco-system
```

`NEXUS_DOCKER_REGISTRY` must be reachable by the GitHub runner and every
Kubernetes node. For multi-node clusters, do not use `127.0.0.1` or
`localhost`.

`NEXUS_HTTP_NODE_PORT` exposes the Nexus REST API for deployment automation.
Workflows use this direct NodePort instead of `kubectl port-forward`, so Nexus
setup does not depend on API-server-to-kubelet connection upgrades.

Nexus is exposed as an HTTP Docker registry. The deploy workflow configures the
GitHub runner Docker daemon as an insecure registry before pushing images. Each
Kubernetes node also needs its container runtime configured to trust the same
HTTP registry address, otherwise deployments can push successfully but pods will
fail when pulling images.

For k3d clusters, the deploy workflow configures each k3d node container with
the matching containerd registry mirror and restarts the node containers so
pulls use HTTP. Other Kubernetes runtimes should be preconfigured manually.

The Nexus admin password can be supplied as a GitHub secret named
`NEXUS_ADMIN_PASSWORD`. If the secret is not set, the workflow uses Nexus'
initial local default of `admin123`. Any `sudo` password prompt comes from the
self-hosted runner operating system, not from Nexus. The runner either needs
passwordless sudo for Docker daemon configuration or `/etc/docker/daemon.json`
must already include the Nexus registry under `insecure-registries`.

For k3s nodes, configure the registry in `/etc/rancher/k3s/registries.yaml`
before deploying workloads:

```yaml
mirrors:
  "172.18.0.4:30500":
    endpoint:
      - "http://172.18.0.4:30500"
```

Then restart k3s on each node so containerd picks up the registry settings.

### `eco-foundation`

The foundation namespace is deployed after CI/CD. It runs shared infrastructure:

- Postgres for application data.
- Liquibase as a Helm hook job for schema migrations and seed data.
- MinIO for product media.

The Liquibase image is built by the workflow, pushed to Nexus, then pulled by
the foundation namespace using a `nexus-docker-registry` pull secret.

### `eco-test`

The application namespace is deployed after CI/CD and foundation. It runs the
storefront, admin apps, gateways, services, and Storybook.

By default, `eco-test` is the main application namespace:

```sh
DEFAULT_APPLICATION_NAMESPACE=eco-test
```

Feature pull requests use a namespace derived from the `feature/` branch name.
Existing short alphanumeric names keep their suffix as the namespace; descriptive
names use a stable, collision-checked hash. Print the mapping with
`.github/workflows/scripts/feature-namespace.sh feature/my-description`.

### Local ingress HTTPS

Local ingress hostnames are built as:

```text
<namespace>.<app>.<base-domain>
```

The homelab config uses `BASE_DOMAIN=eco.test`, `INGRESS_SCHEME=https`, and a
Kubernetes TLS secret named `eco-local-ingress-tls`. The deploy workflows create
or update that secret in the application namespace, patch deployed ingresses to
use it, and the delete workflow removes it during application deletes.

For browser-trusted HTTPS, provide a trusted wildcard certificate through GitHub
Actions secrets:

```text
INGRESS_TLS_CERT_B64
INGRESS_TLS_KEY_B64
```

Those values should be base64-encoded PEM certificate and key data. If the
secrets are not set, the pipeline uses `mkcert` when available on the runner, or
falls back to an OpenSSL self-signed certificate. The fallback is enough for
Kubernetes TLS wiring, but browsers will warn unless they already trust the
issuing CA.

If you are using the browser proxy, start it from the repository root. By
default it watches ingresses in every namespace, so it will pick up `eco-test`,
feature namespaces, and custom namespaces such as `admin`:

```sh
scripts/local-ingress-proxy.py
```

Then configure Firefox to use `127.0.0.1:18080` for both HTTP and HTTPS proxy
traffic.

## Deployment Flow

The GitHub Actions `Build and Deploy` workflow can deploy a single layer or all
layers. On a fresh cluster, choose `all`.

The expected order is:

1. `prepare` resolves config, namespaces, and hostnames.
2. `ci_cd` creates `eco-cicd`, deploys Nexus, and creates the Docker registry.
3. `foundation` creates `eco-foundation`, pushes the Liquibase image to Nexus,
   and deploys Postgres, MinIO, and Liquibase.
4. `application` creates `eco-test`, builds and pushes app images to Nexus,
   creates image pull secrets, and deploys the store apps and services.

The workflow also runs Go functional tests, builds Angular apps and Storybooks,
and waits for Kubernetes rollouts before running deployed smoke tests.

## Useful Files

- [config/hp-prodesk-homelab.txt](config/hp-prodesk-homelab.txt) contains
  namespace, host, database, and registry settings.
- [.github/workflows/deploy-main.yml](.github/workflows/deploy-main.yml) builds and
  deploys the platform.
- [.github/workflows/delete-deployment.yml](.github/workflows/delete-deployment.yml)
  removes application, foundation, or CI/CD releases.
- [.github/workflows/renovate.yml](.github/workflows/renovate.yml) runs
  Renovate manually from GitHub Actions. It requires a `RENOVATE_TOKEN`
  repository secret containing a GitHub PAT that can create branches and pull
  requests.
- [.github/workflows/configs/renovate.json](.github/workflows/configs/renovate.json) configures dependency update behavior.

## Local Notes

Install dependencies from the repository root:

```sh
pnpm install
```

Build all frontend workspace packages:

```sh
pnpm -r build
```

Run all Go and frontend tests:

```sh
corepack pnpm test
```

Validate the repository boundaries without running the test suites:

```sh
corepack pnpm check:architecture
```

For detailed historical Helm rendering and manual deployment notes, see
[docs/repo/README.md](docs/repo/README.md).
