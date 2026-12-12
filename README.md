# devbox image

Tailnet-only OpenCode dev workspace image (arm64) used in my local k3s cluster.

- Base: `ghcr.io/anomalyco/opencode:<version>` (official, pinned)
- Adds: `git`, `gh`, `openssh-client`, `bash`, `ca-certificates`
- Runs as non-root user `dev` (uid/gid 1000), serves `opencode serve` on `:4096`

Build & push (multi-arch manifest; arm64 is required by the cluster):

```bash
docker buildx build --platform linux/arm64,linux/amd64 \
  -t ghcr.io/bb6xt/devbox:opencode-2.5.1 \
  -t ghcr.io/bb6xt/devbox:sha-<gitsha> \
  --push images/devbox
```

Then pin the deployment to the pushed digest (`image: ghcr.io/felirastores/devbox@sha256:...`).
Bump `opencode` base and `GH_VERSION` deliberately.
