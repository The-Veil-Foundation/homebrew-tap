#!/usr/bin/env bash
# Updates Casks/veil.rb from a GitHub release of The-Veil-Foundation/veil-macos.
#
# Usage: scripts/update-cask.sh [version]
# Without [version], uses the latest published non-draft, non-prerelease release.
set -euo pipefail

REPO="The-Veil-Foundation/veil-macos"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CASK_FILE="${ROOT}/Casks/veil.rb"

INPUT_VERSION="${1:-}"
INPUT_VERSION="${INPUT_VERSION#v}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

if [[ -n "${INPUT_VERSION}" ]]
then
  if [[ ! "${INPUT_VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
  then
    echo "error: version must look like 1.2.3 (got '${INPUT_VERSION}')" >&2
    exit 1
  fi
  ENDPOINT="repos/${REPO}/releases/tags/v${INPUT_VERSION}"
else
  ENDPOINT="repos/${REPO}/releases/latest"
fi

RELEASE_JSON="${TMP_DIR}/release.json"
if command -v gh >/dev/null 2>&1
then
  gh api "${ENDPOINT}" >"${RELEASE_JSON}"
else
  AUTH_ARGS=()
  if [[ -n "${GH_TOKEN:-}" ]]
  then
    AUTH_ARGS=(-H "Authorization: Bearer ${GH_TOKEN}")
  fi
  curl -fsSL \
    -H "Accept: application/vnd.github+json" \
    "${AUTH_ARGS[@]}" \
    "https://api.github.com/${ENDPOINT}" >"${RELEASE_JSON}"
fi

PARSED_FILE="${TMP_DIR}/parsed.txt"
python3 - "${RELEASE_JSON}" >"${PARSED_FILE}" <<'PY'
import json, sys

with open(sys.argv[1], "r", encoding="utf-8") as f:
    data = json.load(f)

if data.get("draft") or data.get("prerelease"):
    sys.stderr.write("error: release is draft or prerelease\n")
    sys.exit(2)

tag = data.get("tag_name", "")
version = tag[1:] if tag.startswith("v") else tag
if not version:
    sys.stderr.write("error: release has no tag_name\n")
    sys.exit(1)

assets = {a["name"]: a for a in data.get("assets", [])}
arm = assets.get("Veil.app.zip")
intel = assets.get("Veil-x86_64.app.zip")
if not arm or not intel:
    missing = [n for n, a in [("Veil.app.zip", arm), ("Veil-x86_64.app.zip", intel)] if not a]
    sys.stderr.write(f"error: release {tag} is missing assets: {', '.join(missing)}\n")
    sys.exit(3)

def extract_sha(asset):
    digest = asset.get("digest") or ""
    if digest.startswith("sha256:"):
        return digest.split(":", 1)[1]
    return "-"

print(
    version,
    arm["browser_download_url"],
    extract_sha(arm),
    intel["browser_download_url"],
    extract_sha(intel),
)
PY

read -r VERSION ARM_URL ARM_DIGEST INTEL_URL INTEL_DIGEST <"${PARSED_FILE}"

compute_sha256()
{
  local url="$1"
  local out="$2"
  local sha_file="$3"
  curl -fsSL "${url}" -o "${out}"
  if command -v sha256sum >/dev/null 2>&1
  then
    sha256sum "${out}" | awk '{print $1}' >"${sha_file}"
  else
    shasum -a 256 "${out}" | awk '{print $1}' >"${sha_file}"
  fi
}

if [[ "${ARM_DIGEST}" == "-" ]]
then
  compute_sha256 "${ARM_URL}" "${TMP_DIR}/Veil.app.zip" "${TMP_DIR}/arm.sha"
  ARM_SHA="$(cat "${TMP_DIR}/arm.sha")"
else
  ARM_SHA="${ARM_DIGEST}"
fi

if [[ "${INTEL_DIGEST}" == "-" ]]
then
  compute_sha256 "${INTEL_URL}" "${TMP_DIR}/Veil-x86_64.app.zip" "${TMP_DIR}/intel.sha"
  INTEL_SHA="$(cat "${TMP_DIR}/intel.sha")"
else
  INTEL_SHA="${INTEL_DIGEST}"
fi

for sha in "${ARM_SHA}" "${INTEL_SHA}"
do
  if [[ ! "${sha}" =~ ^[0-9a-f]{64}$ ]]
  then
    echo "error: invalid sha256 '${sha}'" >&2
    exit 1
  fi
done

python3 - "${CASK_FILE}" "${VERSION}" "${ARM_SHA}" "${INTEL_SHA}" <<'PY'
import re, sys

path, version, arm_sha, intel_sha = sys.argv[1:5]
with open(path, "r", encoding="utf-8") as f:
    content = f.read()

content, n1 = re.subn(r'version "[^"]+"', f'version "{version}"', content, count=1)
content, n2 = re.subn(r'(arm:\s+)"[0-9a-f]{64}"', rf'\1"{arm_sha}"', content, count=1)
content, n3 = re.subn(r'(intel:\s+)"[0-9a-f]{64}"', rf'\1"{intel_sha}"', content, count=1)

if not (n1 == n2 == n3 == 1):
    sys.stderr.write(f"error: failed to update {path} (matched version={n1}, arm={n2}, intel={n3})\n")
    sys.exit(1)

with open(path, "w", encoding="utf-8") as f:
    f.write(content)
PY

echo "Updated ${CASK_FILE} to ${VERSION} (arm=${ARM_SHA:0:12}..., intel=${INTEL_SHA:0:12}...)"
if [[ -n "${GITHUB_OUTPUT:-}" ]]
then
  echo "version=${VERSION}" >>"${GITHUB_OUTPUT}"
fi
