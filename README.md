# devbox image

Tailnet-only OpenCode dev workspace image (arm64) used in my local k3s cluster.

- Base: `ghcr.io/anomalyco/opencode:<version>` (official, pinned)
- Adds: `git`, `gh`, `openssh-client`, `bash`, `ca-certificates`
- Runs as non-root user `dev` (uid/gid 1000), serves `opencode serve` on `:4096`

## CI

- `.github/workflows/build-push.yml` builds and pushes a multi-arch image (`linux/arm64,linux/amd64`) to GHCR on pushes to `main` that change `Dockerfile`. Tags pushed: `opencode-<base-version>` and `sha-<gitsha>`.
- `.github/workflows/update-versions.yml` is manually dispatched (`workflow_dispatch`). It checks GHCR for the latest `ghcr.io/anomalyco/opencode` semver tag and GitHub releases for the latest `gh` CLI version, then opens/updates a PR bumping the pins in `Dockerfile` (and the README example tag).

## Local build

```bash
docker buildx build --platform linux/arm64,linux/amd64 \
  -t ghcr.io/bb6xt/devbox:opencode-2.5.1 \
  -t ghcr.io/bb6xt/devbox:sha-<gitsha> \
  --push .
```

Then pin the deployment to the pushed digest (`image: ghcr.io/bb6xt/devbox@sha256:...`).
Bump `opencode` base and `GH_VERSION` deliberately (or use the update workflow).
