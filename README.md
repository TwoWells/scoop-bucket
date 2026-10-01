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

The manifest hash is always copied from the release's published `.sha256`
sidecar, never computed from a download — [PROVENANCE.md](PROVENANCE.md)
is the trust policy, including what a hash mismatch at install time means.

To force a check locally, run `./scripts/bump.sh` (needs `gh` and `jq`).

## Adding a package

Drop a manifest in `bucket/<name>.json` — the bump script is generic and
derives everything from the manifest itself, so no script or workflow changes
are needed. [CONTRIBUTING.md](CONTRIBUTING.md) spells out the manifest
contract and what the upstream release must publish (including the
`.sha256` sidecar the whole trust model hangs on).
