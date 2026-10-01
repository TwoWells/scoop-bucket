# Contributing to scoop-bucket

Read [PROVENANCE.md](PROVENANCE.md) first — it is the trust policy every
change here must preserve.

## How the bucket updates itself

`scripts/bump.sh` walks every manifest in `bucket/`, detects the latest
upstream release, and updates the manifest in place. It is shared by local
runs and [`bump.yml`](.github/workflows/bump.yml), which commits bumps
directly to `main` (the excavator pattern — scoop buckets have no test-bot
equivalent, and `scoop update` consumes `main` directly). Releases dispatch
the workflow the moment they are cut; the 6-hourly schedule is the fallback
poll and the reconcile loop. A failed bump opens or updates a pinned alert
issue via the `bump-alert` job.

To force a check locally: `./scripts/bump.sh` (needs `gh` authenticated and
`jq`).

## Adding a manifest (the excavator contract)

Manifests are self-describing: the bump script reads the upstream repo from
each manifest's `checkver.github` and the asset name from its `autoupdate`
URL template, so adding a package needs **no script or workflow changes** —
just drop `bucket/<name>.json` with:

- `checkver.github` — the upstream repo URL (where releases are watched);
- `autoupdate.architecture."64bit".url` — the asset URL template with
  `$version` placeholders;
- `autoupdate.hash.url` set to exactly `"$url.sha256"` — enforced by the
  `enforce-sidecar-hash` pre-commit hook; see PROVENANCE.md for why no
  other hash source is acceptable.

The upstream release must:

- be tagged `vX.Y.Z`;
- ship a Windows zip under a stable `<name>-<target>.zip` name with the
  `.exe` at the archive root;
- publish a `sha256sum`-format `<asset>.sha256` sidecar next to the asset —
  this is part of the TwoWells release contract (see
  [pkgbuilds/CONTRIBUTING.md](https://github.com/TwoWells/pkgbuilds/blob/main/CONTRIBUTING.md),
  "TwoWells upstreams"). A release without the sidecar fails the bump
  loudly, by design.

To get push updates instead of waiting for the poll, share the
`DIST_DISPATCH_TOKEN` org secret with the upstream repo and add the
`notify-distribution` job to its release workflow (copy it from
[Lattice's release.yml](https://github.com/TwoWells/Lattice/blob/main/.github/workflows/release.yml)).

### When Catenary or Themis grow a Windows target

Same recipe: drop the manifest in `bucket/` and make sure the upstream
release workflow ships the `.sha256` sidecar for the new Windows asset
before the first bump runs. Nothing else changes.

## Hygiene

Install the hooks with `pre-commit install`. The config mirrors
pkgbuilds': `check-json` + prettier for the manifests (4-space indent,
matching `bump.sh`'s `jq --indent 4` output), shfmt/shellcheck for
`scripts/`, gitleaks, and the `enforce-sidecar-hash` check above.

The Scoop bucket template's Pester manifest tests (a `windows-latest` CI
job) are deliberately **not** used here: with a single manifest they are
noise, and the JSON/sidecar invariants that matter are covered by
pre-commit. Revisit if the bucket grows past a handful of manifests.
