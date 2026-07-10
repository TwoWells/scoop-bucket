#!/usr/bin/env bash
set -euo pipefail

# bump.sh: detect the latest Lattice release and update bucket/lattice.json in
# place. Shared by local runs and .github/workflows/bump.yml.
#
# Requires: gh (authenticated), jq. Writes BUMPED/VERSION to GITHUB_OUTPUT
# under Actions; otherwise just edits the file and prints a summary.

REPO="TwoWells/Lattice"
MANIFEST="bucket/lattice.json"
ASSET="lattice-x86_64-pc-windows-msvc.zip"

out() { echo "${1}" >>"${GITHUB_OUTPUT:-/dev/null}"; }

latest_tag="$(gh api "repos/${REPO}/releases/latest" --jq .tag_name)"
latest_ver="${latest_tag#v}"
current_ver="$(jq -r .version "${MANIFEST}")"

echo "lattice — current: ${current_ver}  latest: ${latest_ver}"
if [[ "${current_ver}" == "${latest_ver}" ]]
then
  echo "Manifest is up to date."
  out "BUMPED=false"
  exit 0
fi

# Read the published .sha256 sidecar; if the release predates sidecars, fall
# back to downloading the asset and hashing it.
sha="$(gh release download "${latest_tag}" --repo "${REPO}" --pattern "${ASSET}.sha256" --output - 2>/dev/null | awk '{print $1}' ||
  gh release download "${latest_tag}" --repo "${REPO}" --pattern "${ASSET}" --output - | sha256sum | awk '{print $1}')"

url="https://github.com/${REPO}/releases/download/${latest_tag}/${ASSET}"

jq --indent 4 \
  --arg v "${latest_ver}" --arg url "${url}" --arg h "${sha}" \
  '.version = $v | .architecture["64bit"].url = $url | .architecture["64bit"].hash = $h' \
  "${MANIFEST}" >"${MANIFEST}.tmp"
mv "${MANIFEST}.tmp" "${MANIFEST}"

echo "Bumped ${MANIFEST} to ${latest_ver}"
out "BUMPED=true"
out "VERSION=${latest_ver}"
