#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/release.sh <semver> [--push]

Examples:
  ./scripts/release.sh 1.7.1
  ./scripts/release.sh 1.7.1 --push

What it does:
  - Updates info.plist version/name
  - Updates update.json (version/build + URLs derived from origin remote)
  - Builds dist/*.alfredworkflow
  - Commits + tags v<semver>
  - Optionally pushes main + tag (with --push)
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" || "${#}" -lt 1 ]]; then
  usage
  exit 0
fi

version="${1}"
push=false
if [[ "${2:-}" == "--push" ]]; then
  push=true
elif [[ "${2:-}" != "" ]]; then
  echo "error: unknown option: ${2}" >&2
  usage >&2
  exit 2
fi

if ! command -v git >/dev/null 2>&1; then
  echo "error: git not found" >&2
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  echo "error: python3 not found" >&2
  exit 1
fi
if ! command -v plutil >/dev/null 2>&1; then
  echo "error: plutil not found (macOS required for local release)" >&2
  exit 1
fi

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${repo_root}"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "error: working tree not clean" >&2
  git status -sb >&2
  exit 1
fi

branch="$(git branch --show-current)"
if [[ "${branch}" != "main" ]]; then
  echo "error: expected branch 'main', got '${branch}'" >&2
  exit 1
fi

tag="v${version}"
if git rev-parse -q --verify "${tag}" >/dev/null 2>&1; then
  echo "error: tag already exists: ${tag}" >&2
  exit 1
fi

origin_url="$(git remote get-url origin)"

python3 - <<'PY' "${origin_url}" "${version}"
import json
import re
import sys

origin_url = sys.argv[1]
version = sys.argv[2]

m = re.match(r"^git@github\.com:([^/]+)/(.+?)(?:\.git)?$", origin_url)
if not m:
  m = re.match(r"^https://github\.com/([^/]+)/(.+?)(?:\.git)?$", origin_url)
if not m:
  raise SystemExit(f"error: unsupported origin URL: {origin_url}")

owner, repo = m.group(1), m.group(2)

semver = re.match(r"^(\d+)\.(\d+)\.(\d+)$", version)
if not semver:
  raise SystemExit(f"error: version must be semver like 1.7.0, got: {version}")

major, minor, patch = map(int, semver.groups())
build = major * 10000 + minor * 100 + patch

asset = "terminal-finder-ghostty.alfredworkflow"

with open("update.json", "r", encoding="utf-8") as f:
  data = json.load(f)

data["version"] = build
data["version_human"] = version
data["download_url"] = f"https://github.com/{owner}/{repo}/releases/download/v{version}/{asset}"
data["remote_json"] = f"https://raw.githubusercontent.com/{owner}/{repo}/main/update.json"

with open("update.json", "w", encoding="utf-8") as f:
  json.dump(data, f, ensure_ascii=False, indent=4)
  f.write("\n")
PY

plutil -replace version -string "${version}" "info.plist"
plutil -replace name -string "Terminal Finder (Ghostty) v${version}" "info.plist"
plutil -lint "info.plist" >/dev/null
python3 -m json.tool "update.json" >/dev/null

"./scripts/package.sh" >/dev/null

git add "info.plist" "update.json"
if git diff --cached --quiet; then
  echo "no version file changes to commit; tagging current HEAD"
else
  git commit -m "chore: release ${tag}"
fi
git tag "${tag}"

echo "created commit + tag: ${tag}"
if [[ "${push}" == "true" ]]; then
  git push origin main
  git push origin "${tag}"
  echo "pushed: main + ${tag}"
else
  echo "next:"
  echo "  git push origin main"
  echo "  git push origin \"${tag}\""
fi
