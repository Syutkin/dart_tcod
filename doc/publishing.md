# Publishing Guidance

This package should be published only after the public wrapper surface and
desktop runtime packaging are ready for external users. This guide is the final
pub.dev gate; it does not replace the runtime release checklist.

## Readiness Gate

Before publishing:

- Confirm the public API is intentionally stable enough for the release.
- Confirm supported desktop targets are still Linux x64, macOS x64, macOS
  arm64, and Windows x64 unless the release notes say otherwise.
- Confirm web and mobile remain unsupported.
- Confirm generated runtime package artifacts have been refreshed for
  publication, or intentionally left unchanged according to
  `doc/release_checklist.md`.
- Confirm `doc/runtime_installation.md` describes the current runtime loading
  and dependency expectations.

## Package Metadata

Review `pubspec.yaml` before each release:

- `version` matches `CHANGELOG.md` and the release tag.
- `description` is accurate for the current public API.
- repository, homepage, and issue tracker metadata point to the intended public
  project locations.
- `environment.sdk` reflects the supported Dart SDK range.
- dependencies are pinned or ranged intentionally.

Also check repository-level publishing files:

- `LICENSE` exists and is appropriate for publication.
- `THIRD_PARTY_NOTICES.md` covers native runtime dependencies included in
  generated runtime packages.
- `CHANGELOG.md` includes user-facing changes and migration notes.
- `README.md` links to runtime installation, release, and publishing docs.
- runtime docs call out supported desktop targets and unsupported web/mobile
  platforms.

## Validation

Run the normal release checks first:

```sh
dart analyze
dart test
dart run tool/run_smoke_tests.dart
```

For runtime package validation, also rely on the `Runtime layout` CI workflow
as the cross-platform authority for runtime production and loading.

Run the pub.dev dry run last:

```sh
dart pub publish --dry-run
```

Treat dry-run warnings as release blockers unless the warning is intentional and
documented in the release notes.
Record the compressed archive size reported by the dry run, and confirm the
package contains generated `tcod/libtcod-*` runtime artifacts but not the
`SDL/` / `libtcod/` source checkouts.

`SDL/` and `libtcod/` are development-only source checkouts and are excluded by
the root `.pubignore`. Generated `tcod/libtcod-*` directories are not tracked
by git, but `tcod/.pubignore` is tracked so pub includes those runtime
artifacts after they are generated for release. If pub reports ignored checked-
in files from initialized submodule working trees, run the final dry run from a
clean release checkout without those source working trees, or record the
warning as intentional after verifying the publish file list excludes those
source directories.

## Publish

Only publish from the intended release commit after CI is green and the dry run
is clean. Do not publish from a working tree with local runtime artifacts or
documentation changes that are not represented in the release commit.

After publishing, tag the release and keep the release notes aligned with:

- wrapper API additions or behavior changes;
- bundled `libtcod`, SDL3, and other runtime dependency changes;
- supported target matrix changes;
- migration notes for users upgrading from the previous release.
