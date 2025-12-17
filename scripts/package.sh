#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
dist_dir="${repo_root}/dist"
out="${dist_dir}/terminal-finder-ghostty.alfredworkflow"

if ! command -v zip >/dev/null 2>&1; then
  echo "error: 'zip' not found" >&2
  exit 1
fi

mkdir -p "${dist_dir}"

(
  cd "${repo_root}"
  zip -FS "${out}" \
    "info.plist" \
    "update.json" \
    ./*.png
)

echo "${out}"
