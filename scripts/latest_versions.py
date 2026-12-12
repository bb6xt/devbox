#!/usr/bin/env python3
"""Resolve latest upstream versions for the devbox image pins.

Outputs (stdout and $GITHUB_OUTPUT when set):
  opencode_version=<x.y.z>   latest semver tag from ghcr.io/anomalyco/opencode
  gh_version=<x.y.z>          latest release tag from cli/cli (without leading v)
"""

from __future__ import annotations

import json
import os
import re
import sys
import urllib.request
from collections.abc import Iterable
from typing import cast

OPENCODE_REPO = "anomalyco/opencode"
GH_RELEASES_URL = "https://api.github.com/repos/cli/cli/releases/latest"
SEMVER_RE = re.compile(r"^(\d+)\.(\d+)\.(\d+)$")

Version = tuple[int, int, int]


def ghcr_token(repo: str) -> str:
    req = urllib.request.Request(
        f"https://ghcr.io/token?scope=repository:{repo}:pull&service=ghcr.io"
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.load(resp)["token"]


def list_tags(repo: str) -> list[str]:
    token = ghcr_token(repo)
    tags: list[str] = []
    url: str | None = f"https://ghcr.io/v2/{repo}/tags/list?n=1000"
    while url:
        req = urllib.request.Request(url, headers={"Authorization": f"Bearer {token}"})
        with urllib.request.urlopen(req, timeout=30) as resp:
            data = json.load(resp)
            tags.extend(data.get("tags", []))
            link = resp.headers.get("Link", "")
        match = re.search(r'<([^>]+)>;\s*rel="next"', link)
        url = match.group(1) if match else None
        if url and url.startswith("/"):
            url = "https://ghcr.io" + url
    return tags


def latest_semver(tags: Iterable[str]) -> str:
    versions: list[Version] = []
    for tag in tags:
        match = SEMVER_RE.fullmatch(tag)
        if match:
            versions.append(cast(Version, tuple(int(part) for part in match.groups())))

    if not versions:
        raise SystemExit(f"no semver tags found for {OPENCODE_REPO}")

    return ".".join(str(part) for part in max(versions))


def latest_gh_release() -> str:
    token = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")
    headers = {
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
        "User-Agent": "devbox-version-updater",
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(GH_RELEASES_URL, headers=headers)
    with urllib.request.urlopen(req, timeout=30) as resp:
        data = json.load(resp)
    tag = data.get("tag_name")
    if not tag:
        raise SystemExit("cli/cli latest release response missing tag_name")
    return str(tag).lstrip("v")


def write_output(name: str, value: str) -> None:
    print(f"{name}={value}")
    output_path = os.environ.get("GITHUB_OUTPUT")
    if output_path:
        with open(output_path, "a", encoding="utf-8") as fh:
            fh.write(f"{name}={value}\n")


def main() -> int:
    opencode_version = latest_semver(list_tags(OPENCODE_REPO))
    gh_version = latest_gh_release()
    write_output("opencode_version", opencode_version)
    write_output("gh_version", gh_version)
    return 0


if __name__ == "__main__":
    sys.exit(main())
