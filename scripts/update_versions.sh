#!/usr/bin/env bash
set -euo pipefail

# Updates pinned versions in the Dockerfile (and README example tag) when newer
# versions are provided. Writes `changed=true|false` to stdout/$GITHUB_OUTPUT.
#
# Required env:
#   CURRENT_OPENCODE  CURRENT_GH  LATEST_OPENCODE  LATEST_GH
# Optional:
#   DOCKERFILE (default: Dockerfile)
#   README     (default: README.md)

dockerfile="${DOCKERFILE:-Dockerfile}"
readme="${README:-README.md}"

: "${CURRENT_OPENCODE:?CURRENT_OPENCODE is required}"
: "${CURRENT_GH:?CURRENT_GH is required}"
: "${LATEST_OPENCODE:?LATEST_OPENCODE is required}"
: "${LATEST_GH:?LATEST_GH is required}"

changed=false

if [ "$CURRENT_OPENCODE" != "$LATEST_OPENCODE" ]; then
  sed -i.bak "s|^FROM ghcr.io/anomalyco/opencode:.*$|FROM ghcr.io/anomalyco/opencode:${LATEST_OPENCODE}|" "$dockerfile"
  rm -f "${dockerfile}.bak"
  # Keep README example/local-build tag in sync (only the image tag, not prose).
  if [ -f "$readme" ]; then
    sed -i.bak "s|ghcr.io/bb6xt/devbox:opencode-${CURRENT_OPENCODE}|ghcr.io/bb6xt/devbox:opencode-${LATEST_OPENCODE}|g" "$readme"
    rm -f "${readme}.bak"
  fi
  echo "opencode: $CURRENT_OPENCODE -> $LATEST_OPENCODE" >&2
  changed=true
else
  echo "opencode: already up to date ($CURRENT_OPENCODE)" >&2
fi

if [ "$CURRENT_GH" != "$LATEST_GH" ]; then
  sed -i.bak "s|^ARG GH_VERSION=.*$|ARG GH_VERSION=${LATEST_GH}|" "$dockerfile"
  rm -f "${dockerfile}.bak"
  echo "gh: $CURRENT_GH -> $LATEST_GH" >&2
  changed=true
else
  echo "gh: already up to date ($CURRENT_GH)" >&2
fi

echo "changed=$changed"
if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "changed=$changed" >>"$GITHUB_OUTPUT"
fi
