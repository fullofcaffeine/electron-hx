# Version and release policy

electron-hx uses semantic versions. The library stays before version 1.0 until
two consumers complete migration and one additive API change passes review.

## Compatibility

- A patch release corrects documentation, tests, or behavior without changing
  an authored Haxe type.
- A minor release can add an Electron API or change a pre-1.0 Haxe type.
- Every API addition needs a real consumer and focused native evidence.
- Each release states the exact supported Electron and Genes versions.

The first package version is `electron-hx` `0.1.0`. It supports Electron
43.3.0 and Genes 1.39.0 at the revision in `docs/provenance.md`.

Version `0.1.1` corrects the clean-checkout Beads preflight. It does not change
an authored Haxe type or the supported Electron and Genes versions.

Version `0.2.0` adds exact `app`, `BrowserWindow`, and bounded `WebContents`
externs for a second product. The release does not add protocol, session, shell,
storage, path, URL, or product policy.

Version `0.3.0` adds only `app.getAppPath()`. A packaged application cannot
safely find its renderer files from the process working directory. Consumers
still own all path joining, renderer selection, and authorization policy.

Version `0.4.0` adds only `app.requestSingleInstanceLock()`. The library exposes
Electron's Boolean result without deciding whether a consumer exits, focuses a
window, forwards command-line values, or handles later instance events.

Version `0.4.1` is the first release under the MIT license. The earlier tags
contain a notice that grants no license, so use version `0.4.1` or later. It does
not change an authored Haxe type. The tested Electron version is now 43.10.1,
because Electron 43.3.0 has known vulnerabilities. Genes 1.39.0 is unchanged.

## Release admission

A release needs all of this evidence on one unchanged commit:

1. Haxe compilation passes with the pinned Genes revision.
2. Strict TypeScript checking passes with `skipLibCheck` disabled.
3. Generated-output tests prove exact imports and `unknown` boundaries.
4. A real Electron process proves each admitted native API family with context
   isolation and renderer sandboxing enabled and Node integration disabled.
5. A clean checkout recovers dependencies and passes `pnpm check`.
6. The pull request records agent ownership and exact local evidence.

Before the merge, set the new version in `package.json`, `haxelib.json`, this
document, and the install command in `README.md`. Then tag the accepted merge as
`v<version>`. Consumers must pin the merge commit or its release tag, not a
feature branch or a mutable branch name.

The library is not published on npm. `package.json` keeps `"private": true` to
prevent an accidental `npm publish`.
