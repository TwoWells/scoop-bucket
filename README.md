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

An hourly GitHub Actions job ([`bump.yml`](.github/workflows/bump.yml)) watches
Lattice releases; when a new version ships it rewrites
[`bucket/lattice.json`](bucket/lattice.json) — version, URL, and sha256 (read
from the release's `.sha256` sidecar) — and commits directly to `main`, which
`scoop update` consumes. The manifest also carries `checkver`/`autoupdate`
fields, so standard Scoop tooling (`scoop status`, excavator-style bots)
understands it too.

To force a check locally, run `./scripts/bump.sh` (needs `gh` and `jq`).
