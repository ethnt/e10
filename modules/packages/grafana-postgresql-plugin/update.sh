#!/usr/bin/env nix-shell
#! nix-shell -i bash -p curl jq nix gnused

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DEFAULT_NIX="$SCRIPT_DIR/default.nix"

PLUGIN="grafana-postgresql-datasource"

echo "==> Determining latest ${PLUGIN} version..." >&2

version="${1:-$(curl -fsSL "https://grafana.com/api/plugins/${PLUGIN}" | jq -r '.version')}"

if [ -z "$version" ] || [ "$version" = "null" ]; then
  echo "Could not determine latest version from the Grafana plugin API" >&2
  exit 1
fi

echo "  Version: ${version}" >&2

echo "==> Computing src hash..." >&2
url="https://grafana.com/api/plugins/${PLUGIN}/versions/${version}/download"
new_hash="$(nix store prefetch-file --hash-type sha256 --json \
  --name "${PLUGIN}-${version}.zip" "$url" | jq -r '.hash')"

echo "  src hash: ${new_hash}" >&2

echo "==> Updating default.nix..." >&2
old_hash="$(sed -n 's/.*hash = "\(sha256-[^"]*\)".*/\1/p' "$DEFAULT_NIX")"
sed -i \
  -e "s|version = \"[^\"]*\"|version = \"${version}\"|" \
  -e "s|${old_hash}|${new_hash}|" \
  "$DEFAULT_NIX"

echo "Done." >&2
