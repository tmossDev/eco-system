# GitHub Automation

This directory keeps the deployment workflows focused around the three ways the platform is deployed.

## Deployment Workflows

| Workflow | Trigger | Purpose |
| --- | --- | --- |
| `deploy-main.yml` | Manual or push to `main` | Manual deploys can target `all`, `ci-cd`, `foundation`, or `application`; main pushes deploy only changed layers/use-cases. |
| `deploy-feature-changed.yml` | Pull request | Build and deploy changed use-cases into the feature namespace, reusing stable dependencies from `eco-test`. |
| `deploy-feature-full.yml` | Pull request with `deploy:full-feature` label | Deploy feature foundation plus all application use-cases. |

Feature branches must start with `feature/`. Short alphanumeric suffixes keep their existing namespaces; descriptive names use a stable hash. Resolve a branch with `.github/workflows/scripts/feature-namespace.sh feature/my-description`. Existing namespaces are checked for ownership before use.

## Build vs Deploy

Each deploy workflow separates two decisions:

- `build_*`: changed use-cases that need new images for the current commit.
- `deploy_*`: use-cases that should be installed or upgraded in Kubernetes.

Changed feature deployments keep the namespace small. For example, order-management deploys into the feature namespace while `order-gateway` calls `user-service` through the stable `eco-test` service DNS.
Set `FEATURE_DEPENDENCY_NAMESPACE` in the environment config to change that stable namespace. Specific URLs can be overridden with `FEATURE_USER_SERVICE_INTERNAL_URL`, `FEATURE_PRODUCT_SERVICE_INTERNAL_URL`, or `FEATURE_PRODUCT_GATEWAY_INTERNAL_URL`.

For full feature deployments, changed use-cases use the current commit image tag. Unchanged use-cases reuse `latest` unless a different fallback tag is supplied.

## Frontend Build Reuse

Frontend application and Storybook outputs are stored in the Nexus raw repository `eco-node-builds`.
The deployment workflows call `.github/workflows/scripts/frontend-build-artifacts.sh` with only the frontend artifacts in scope for the changed use-cases.
The script hashes tracked source files plus the pnpm workspace and lockfile, restores a matching tarball from Nexus when available, and only runs the pnpm build commands when that hash has not been published yet.

## Flow

```mermaid
flowchart TD
  manual[Manual Deploy Main] --> main[Deploy Main]
  push[Push to main] --> main
  prChanged[Pull Request] --> changed[Deploy Feature]
  prFull[PR label: deploy:full-feature] --> full[Deploy Full Feature]

  main --> detect[Detect changed paths]
  changed --> detect
  full --> detect
  detect --> build{Build images?}
  detect --> deploy{Deploy releases?}

  build -->|changed use-cases| nexus[Push to Nexus]
  build -->|main branch| latest[Tag rebuilt images as latest]

  deploy --> cicd[CI/CD layer]
  deploy --> foundation[Foundation layer]
  deploy --> app[Application use-cases]

  app --> user[user-management]
  app --> product[product-management]
  app --> order[order-management]
  app --> store[online-storefront]
  app --> storybook[shared-components storybook]
```

## Use-Cases

- Changed feature deploy: open or update a PR from a valid feature branch.
- Full feature deploy: add the `deploy:full-feature` label to the PR.
- Operational deploy: run `Deploy Main` from the Actions tab and choose the layer.

## Container Images and Retention

All application images are stored below the `eco-system` namespace in Nexus:

| Use case | Images |
| --- | --- |
| User management | `user-service`, `user-gateway`, `admin-web-app` |
| Product management | `product-service`, `product-gateway`, `product-admin-web-app` |
| Order management | `order-service`, `order-gateway`, `order-admin-web-app` |
| Online storefront | `cart-gateway`, `storefront-gateway`, `storefront-web-app` |
| Shared components | `storybook` |
| Foundation | `liquibase` |

`cleanup-feature-resources.yml` applies the registry retention policy every day:

- always keep `latest`, currently running Kubernetes images, and unrecognized tags;
- keep the newest 5 main-branch SHA tags per repository;
- keep the newest feature tag per active feature branch and repository;
- delete older active-feature tags and every tag for closed feature branches.

Set `KEEP_MAIN_IMAGES` or `KEEP_FEATURE_IMAGES` in the environment config to
override the defaults. Manual cleanup runs default to dry-run mode.
