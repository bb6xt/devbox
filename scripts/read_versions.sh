#!/usr/bin/env bash
set -euo pipefail

# Reads pinned versions from the Dockerfile and writes them as step outputs.
# Also emits short_sha when GITHUB_SHA is set.
# Usage: scripts/read_versions.sh [dockerfile]

dockerfile="${1:-Dockerfile}"

opencode_version=$(sed -n 's/^FROM ghcr\.io\/anomalyco\/opencode://p' "$dockerfile" | tr -d '[:space:]')
gh_version=$(sed -n 's/^ARG GH_VERSION=//p' "$dockerfile" | tr -d '[:space:]')

if [ -z "$opencode_version" ] || [ -z "$gh_version" ]; then
  echo "Could not read pinned versions from $dockerfile" >&2
  exit 1
fi

short_sha=""
if [ -n "${GITHUB_SHA:-}" ]; then
  short_sha="${GITHUB_SHA::7}"
fi

echo "opencode_version=$opencode_version"
echo "gh_version=$gh_version"
if [ -n "$short_sha" ]; then
  echo "short_sha=$short_sha"
fi

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  {
    echo "opencode_version=$opencode_version"
    echo "gh_version=$gh_version"
    if [ -n "$short_sha" ]; then
      echo "short_sha=$short_sha"
    fi
  } >>"$GITHUB_OUTPUT"
fi
