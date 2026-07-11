#!/usr/bin/env bash
set -euo pipefail

# bump.sh: for every manifest in bucket/, detect the latest upstream release
# and update the manifest in place. Shared by local runs and
# .github/workflows/bump.yml.
#
# Manifests are self-describing (the excavator pattern): the upstream repo is
# read from each manifest's checkver.github and the asset name from its
# autoupdate URL template, so adding a package to the bucket needs no script
# changes — just drop a manifest with those fields.
#
# Requires: gh (authenticated), jq. Writes BUMPED/SUMMARY to GITHUB_OUTPUT
# under Actions; otherwise just edits the files and prints a summary.

out() { echo "${1}" >>"${GITHUB_OUTPUT:-/dev/null}"; }

bumped=()

for manifest in bucket/*.json; do
  name="$(basename "${manifest}" .json)"
  repo="$(jq -r '.checkver.github' "${manifest}")"
  repo="${repo#https://github.com/}"
  url_template="$(jq -r '.autoupdate.architecture["64bit"].url' "${manifest}")"

  latest_tag="$(gh api "repos/${repo}/releases/latest" --jq .tag_name)"
  latest_ver="${latest_tag#v}"
  current_ver="$(jq -r .version "${manifest}")"

  echo "${name} — current: ${current_ver}  latest: ${latest_ver}"
  if [[ "${current_ver}" == "${latest_ver}" ]]; then
    continue
  fi

  url="${url_template//\$version/${latest_ver}}"
  asset="${url##*/}"

  # Read the published .sha256 sidecar; if the release predates sidecars, fall
  # back to downloading the asset and hashing it.
  sha="$(gh release download "${latest_tag}" --repo "${repo}" --pattern "${asset}.sha256" --output - 2>/dev/null | awk '{print $1}' ||
    gh release download "${latest_tag}" --repo "${repo}" --pattern "${asset}" --output - | sha256sum | awk '{print $1}')"

  jq --indent 4 \
    --arg v "${latest_ver}" --arg url "${url}" --arg h "${sha}" \
    '.version = $v | .architecture["64bit"].url = $url | .architecture["64bit"].hash = $h' \
    "${manifest}" >"${manifest}.tmp"
  mv "${manifest}.tmp" "${manifest}"

  echo "Bumped ${manifest} to ${latest_ver}"
  bumped+=("${name} ${latest_ver}")
done

if [[ ${#bumped[@]} -eq 0 ]]; then
  echo "All manifests are up to date."
  out "BUMPED=false"
  exit 0
fi

printf -v summary '%s, ' "${bumped[@]}"
summary="${summary%, }"
out "BUMPED=true"
out "SUMMARY=${summary}"
