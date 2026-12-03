# Deployments

Deployment configuration is kept separate from business code.

- `charts/app` is the reusable workload chart used by application charts.
- `helm/` contains umbrella releases for capabilities and platform layers.

The `charts/` directories created by Helm contain generated `.tgz` dependencies;
they are ignored and can be removed or recreated with `helm dependency build`.

Capability source directories may retain a small leaf `deployment/` chart next
to the deployable application it packages. Umbrella charts in this directory
compose those leaf charts into environment releases.
