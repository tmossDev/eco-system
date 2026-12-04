# GitHub Actions

This directory contains the workflows and scripts used to deploy and maintain
Eco System. For the project overview and local development, see the
[repository README](../README.md); for manual deployment details, see the
[deployment guide](../docs/repo/README.md).

## Workflows

| Workflow | Trigger | Purpose |
| --- | --- | --- |
| [Deploy Main](workflows/deploy-main.yml) | Push to `main` or manual | Deploy changed layers and application capabilities on pushes, or deploy selected layers manually. |
| [Deploy Feature](workflows/deploy-feature-changed.yml) | PR opened, updated, reopened, or marked ready | Build and deploy affected application capabilities to a feature namespace. |
| [Deploy Full Feature](workflows/deploy-feature-full.yml) | PR labeled, updated, reopened, or marked ready, with `deploy:full-feature` present | Deploy foundation and all application capabilities to a feature namespace. |
| [Delete Deployment](workflows/delete-deployment.yml) | Manual | Uninstall selected application, foundation, or CI/CD releases. |
| [Cleanup Feature Resources](workflows/cleanup-feature-resources.yml) | Daily at 02:17 UTC or manual | Remove inactive managed feature namespaces and apply Nexus image retention. |
| [Dependency CVE Audit](workflows/cve-audit.yml) | PR, push to `main`, or manual | Run frontend and backend vulnerability audits when their respective paths have changed. |
| [Renovate](workflows/renovate.yml) | Manual | Run Renovate using the repository configuration and `RENOVATE_TOKEN`. |

## Deployments

Deployments run on a self-hosted Linux runner with access to Kubernetes and
Nexus. The workflows use Go, Node.js 24, pnpm, Docker, Helm, and kubectl. The
default environment is [hp-prodesk-homelab.txt](../config/hp-prodesk-homelab.txt).
Manual main deployments can select another file under `config/`, an application
namespace, a layer (`all`, `ci-cd`, `foundation`, or `application`), and the
image tag for unchanged application capabilities. Feature deployments use the
default environment file.

On a push to `main`, the workflow compares with the previous commit: changes to
`platform/ci-cd/` or `platform/foundation/` select those layers, and Nx affected
projects select application capabilities. Manual application deployments select
all capabilities. Changed capabilities are built with the workflow commit SHA;
unchanged capabilities in a manual deployment use the chosen fallback tag,
`latest` by default. Main builds also tag rebuilt application images as `latest`.

For a feature deployment, open a PR from a non-empty `feature/` branch. A suffix
of one to ten lowercase letters or digits uses that suffix as its namespace,
except `default`; other names map to a stable hash. Resolve the namespace with:

```sh
.github/workflows/scripts/feature-namespace.sh feature/my-description
```

The workflows check ownership before using an existing feature namespace. The
changed-feature workflow deploys affected capabilities there and uses the
shared foundation. Dependencies outside the deployed set default to services in
`eco-test`. Set `FEATURE_DEPENDENCY_NAMESPACE` in the environment config to
change that namespace, or set `FEATURE_USER_SERVICE_INTERNAL_URL`,
`FEATURE_PRODUCT_SERVICE_INTERNAL_URL`, and `FEATURE_PRODUCT_GATEWAY_INTERNAL_URL`
to override individual URLs.

Add the `deploy:full-feature` label to deploy all application capabilities and a
foundation in the feature namespace. Changed capabilities use feature-tagged
images; unchanged capabilities use `latest`. The changed and full workflows
can both run for a labeled PR. Successful application deployments publish useful
links on the PR and run functional tests for deployed business capabilities;
foundation deployments also run smoke tests.

### Build artifacts and images

Application capabilities are user management, product management, order
management, online storefront, and the shared-components Storybook. The
deployment workflows build frontend artifacts and Go binaries for affected
capabilities before building and pushing images to the `eco-system` namespace
in Nexus. Feature images use `feature-<namespace>-<commit SHA>` tags.

The [frontend artifact script](workflows/scripts/frontend-build-artifacts.sh)
can reuse builds from the Nexus raw repository `eco-node-builds`. It hashes
tracked inputs, including relevant shared frontend sources, the workspace
configuration, and lockfile. On a cache miss it builds and publishes the
artifact; if the cache is disabled or unavailable it builds locally.

## Cleanup and deletion

The scheduled cleanup deletes inactive feature-shaped namespaces only when
they carry the workflow's feature ownership labels. It determines active
features from remote `feature/` branches and preserves configured and Kubernetes
system namespaces. Manual cleanup defaults to dry-run; scheduled cleanup
performs deletions.

For each application image repository, retention preserves `latest`, images
currently running in Kubernetes, unrecognized tags, the newest five SHA tags,
and the newest feature tag for each active feature branch. Older recognized
tags and inactive feature tags are deletion candidates, subject to the script's
shared-manifest protection. `KEEP_MAIN_IMAGES`, `KEEP_FEATURE_IMAGES`, and
`KEEP_NAMESPACES` in the environment config control the defaults.

To remove a deployment manually, run **Delete Deployment** and select its layer
and target. Application deletion requires the confirmation `delete`; any layer
selection including foundation or CI/CD requires `delete-foundation`. For a
hashed feature namespace, select the `custom` target and enter the resolved
namespace; the `feature` target accepts only a short lowercase alphanumeric
suffix. Application namespace deletion is separately configurable.

## Audits and configuration

The CVE audit runs `pnpm audit` for frontend or pnpm changes and `govulncheck`
for backend or Go module changes. A manual run also uses change detection; it
does not force both audits. Renovate runs on GitHub-hosted `ubuntu-latest` with
[renovate.json](workflows/configs/renovate.json), and supports dry-run and log
level inputs.

Deployment and cleanup workflows use repository secrets including
`KUBE_CONFIG_B64`, `POSTGRES_PASSWORD`, `LIQUIBASE_PASSWORD`, `APP_PASSWORD`,
and `NEXUS_ADMIN_PASSWORD`; ingress TLS can use `INGRESS_TLS_CERT_B64` and
`INGRESS_TLS_KEY_B64`. Renovate requires `RENOVATE_TOKEN`. Check the individual
workflows and environment config for their exact inputs and defaults.
