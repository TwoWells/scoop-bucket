# TwoWells Scoop Bucket

Scoop bucket for [Lattice](https://github.com/TwoWells/Lattice) — a markdown
predicate linter and backlink reconciler, shipped as an LSP server.

## Install

```powershell
scoop bucket add twowells https://github.com/TwoWells/scoop-bucket
scoop install lattice
```

This installs the prebuilt **Windows x86_64** binary from Lattice's GitHub
releases. Other platforms are served by the
[Homebrew tap](https://github.com/TwoWells/homebrew-tap) (macOS Apple Silicon,
Linux x86_64) and the [pkgbuilds](https://github.com/TwoWells/pkgbuilds) repo
(Arch Linux).

## How it stays current

When an upstream cuts a release, its release workflow dispatches
[`bump.yml`](.github/workflows/bump.yml) here (via the `DIST_DISPATCH_TOKEN`
org secret), which rewrites the affected manifest — version, URL, and sha256
(read from the release's `.sha256` sidecar) — and commits directly to `main`,
which `scoop update` consumes. A 6-hourly scheduled run of the same workflow
is the fallback for a missed dispatch. Each manifest also carries
`checkver`/`autoupdate` fields, so standard Scoop tooling (`scoop status`,
excavator-style bots) understands it too.

To force a check locally, run `./scripts/bump.sh` (needs `gh` and `jq`).

## Adding a package

Drop a manifest in `bucket/<name>.json` — the bump script is generic and
derives everything from the manifest itself, so no script or workflow changes
are needed. The manifest must carry:

- `checkver.github` — the upstream repo URL (where releases are watched),
- `autoupdate.architecture."64bit".url` — the asset URL template with
  `$version` placeholders,
- `autoupdate.hash.url` of `$url.sha256` — the upstream must publish a
  `sha256sum`-format sidecar next to each asset.

The upstream release must ship a Windows zip named for a stable
`<name>-<target>.zip` pattern with the `.exe` at the archive root, tagged
`vX.Y.Z`. To get *push* updates (instead of waiting for the 6-hourly poll),
share the `DIST_DISPATCH_TOKEN` org secret with the upstream repo and add the
`notify-distribution` job to its release workflow (copy it from
[Lattice's](https://github.com/TwoWells/Lattice/blob/main/.github/workflows/release.yml)).
