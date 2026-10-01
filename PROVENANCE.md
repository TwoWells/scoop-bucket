# Provenance & Checksum Policy

How this bucket decides which upstream bytes it trusts. This is the Scoop
face of the policy shared across the TwoWells distribution repos — see
[pkgbuilds/PROVENANCE.md](https://github.com/TwoWells/pkgbuilds/blob/main/PROVENANCE.md)
for the full treatment.

## Principles

1. **The manifest hash is normative, not descriptive.** The `hash` in each
   `bucket/*.json` states what the release asset _must_ be, not what some
   download happened to hash to. Scoop verifies it at install time; a
   mismatch is a security signal to investigate, never something to re-hash
   and paper over.
2. **Pins are copied from a published claim, never computed from a
   download.** Every hash comes from the release's published `.sha256`
   sidecar — the upstream's own claim about its artifact, fetched separately
   from the artifact itself. `scripts/bump.sh` hard-fails if the sidecar is
   missing; it never falls back to downloading the asset and hashing it,
   because a hash of whatever the network served would launder a tampered
   artifact into a "valid" pin.
3. **The sidecar anchor holds on every update path.** Bumps normally land
   via `scripts/bump.sh` (dispatched by the upstream's release workflow, or
   the scheduled poll), but each manifest's `autoupdate.hash.url` must also
   point at `"$url.sha256"` so that standard Scoop tooling (excavator-style
   bots, `scoop update` autoupdate) is sidecar-anchored too. There is no
   update path that hashes a download.
4. **The schedule is the reconcile loop.** `bump.yml`'s 6-hourly poll
   re-derives the desired state from upstream releases on every run, so a
   missed dispatch or transient failure heals itself. A bump that fails
   outright opens or updates a pinned issue (the `bump-alert` job) instead
   of dying as an unwatched red run.

## When a hash mismatch happens

If `scoop install` reports a hash mismatch, do not retry with
`--skip-hash-check` and do not "fix" the manifest by re-hashing the
download. Establish which side changed: fetch the asset from a second
network path and compare, and compare both against the release's `.sha256`
sidecar. Only re-pin once the cause is understood — an upstream that
mutated a released asset is a broken release; anything else is potential
tampering.
