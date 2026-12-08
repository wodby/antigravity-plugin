#!/usr/bin/env bash
# Copies the Antigravity files of the latest published Wodby agent package into this repository.
# The package is the source of these files; change them there, not here.
set -euo pipefail

base="${WODBY_AGENT_SKILLS_URL:-https://mcp.wodby.com/agent-skills}"
root="$(cd "$(dirname "$0")/../.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

version="$(curl -fsSL "$base" | grep -oE '/agent-skills/[0-9]+\.[0-9]+\.[0-9]+/wodby\.zip' | head -n 1 | cut -d / -f 3)"
if [ -z "$version" ]; then
  echo "No package link found at $base" >&2
  exit 1
fi

curl -fsSL "$base/$version/wodby.zip" -o "$work/wodby.zip"
unzip -q "$work/wodby.zip" -d "$work"
pkg="$work/wodby"

if [ ! -f "$pkg/.antigravity-plugin/plugin.json" ]; then
  echo "Package $version has no Antigravity manifest; nothing to sync."
  exit 0
fi

rm -rf "$root/skills" "$root/assets"
cp "$pkg/.antigravity-plugin/plugin.json" "$root/plugin.json"
cp "$pkg/mcp_config.json" "$pkg/README.md" "$root/"
cp -R "$pkg/skills" "$pkg/assets" "$root/"

echo "Synced Wodby agent package $version"
if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "version=$version" >> "$GITHUB_OUTPUT"
fi
