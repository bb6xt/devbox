# Devbox image: opencode + git/gh for a tailnet-only homelab workspace.
# Base is the official OpenCode image (Alpine, multi-arch). Pin deliberately.
FROM ghcr.io/anomalyco/opencode:2.5.1

USER root

# Minimal tooling for repo work (no Docker). ca-certificates for TLS.
RUN apk add --no-cache \
    bash \
    ca-certificates \
    curl \
    git \
    openssh-client

# GitHub CLI (official release binary, arm64/amd64). Bump GH_VERSION deliberately.
ARG GH_VERSION=2.107.0
RUN set -eu; \
    arch="$(uname -m)"; \
    case "$arch" in \
      x86_64) gh_arch="amd64" ;; \
      aarch64|arm64) gh_arch="arm64" ;; \
      *) echo "unsupported arch: $arch" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_${gh_arch}.tar.gz" \
      | tar -xz -C /tmp; \
    install -m 0755 "/tmp/gh_${GH_VERSION}_linux_${gh_arch}/bin/gh" /usr/local/bin/gh; \
    rm -rf "/tmp/gh_${GH_VERSION}_linux_${gh_arch}"

# Non-root runtime user (matches deployment runAsUser/fsGroup).
RUN addgroup -g 1000 dev \
  && adduser -D -u 1000 -G dev -h /home/dev -s /bin/bash dev

ENV HOME=/home/dev
WORKDIR /home/dev
USER 1000:1000

EXPOSE 4096
# Entrypoint is `opencode` (inherited). Password auth is enabled when
# OPENCODE_SERVER_PASSWORD is set (default username: opencode).
CMD ["serve", "--hostname", "0.0.0.0", "--port", "4096"]
