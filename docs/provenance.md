# Source provenance

electron-hx began as a product-neutral package in the GameCarry repository. The
owner of both repositories approved the move to this repository.

## Accepted source

- Repository: `https://github.com/fullofcaffeine/gamecarry`
- Revision: `0cddfd7b8a985749127fb93ba22cf11714036078`
- Path: `packages/electron-hx`
- Git tree: `1f01c8a8f45406181be409417dd769d6ed4a2b84`
- Reproducible Git archive SHA-256: `c4dd22e7888a1c5de0cf0516b46c004722147f45f07f7e602ad24f098fa7d8b5`
- Package: `@gamecarry/electron-hx` version `0.0.0`, private
- Source license: that revision contained no license grant
- Current license: MIT, from electron-hx version `0.4.1` on. See `LICENSE`.

From the GameCarry repository, this command reproduces the archive digest:

```sh
git archive --format=tar 0cddfd7b8a985749127fb93ba22cf11714036078 packages/electron-hx
```

The archive retains the `packages/electron-hx/` prefix. Git takes its file
times from the named commit, so repeated archives have the same bytes.

The extraction kept these five source modules byte-identical:

| Source file                                | SHA-256                                                            |
| ------------------------------------------ | ------------------------------------------------------------------ |
| `src/electronhx/ipc/IpcMain.hx`            | `5a9bd73fa1703d8ccfaa54b765e177496c91a3ac0733deaca5c23c9a8eded377` |
| `src/electronhx/ipc/IpcRenderer.hx`        | `7e36d1971b304cef1751a5794f59768510f439813e628eb87cee9eb259030053` |
| `src/electronhx/preload/ContextBridge.hx`  | `21aa09ff59234117f4e190e576607f97e3e1a0a6ed90324353ffea19970aeeca` |
| `src/electronhx/utility/ParentPort.hx`     | `3cfb152ff02688a95f87804fa57ba650c2482b0475cd252b8c280d4abb29dd4a` |
| `src/electronhx/utility/UtilityProcess.hx` | `f747320c9b8db6fb19734d24af7a2fdc7ad74e5e6fd16c020216c7239a789e89` |

GameCarry introduced the source in three commits:

- `b17eb037b58dfcafcb1bfb7d62205fa85c1fb759`
- `a3cf94974b66a43b2203bd6cc78fe4b3ad01915c`
- `16a0bb425203f502898c24c17b90597694af4c30`

## Pinned extraction toolchain

| Tool or native package | Version or revision                        |
| ---------------------- | ------------------------------------------ |
| Node                   | `22.22.0`                                  |
| pnpm                   | `10.13.1`                                  |
| Haxe                   | `4.3.7`                                    |
| Lix npm package        | `15.12.4`                                  |
| Lix CLI identity       | `15.12.2`                                  |
| Genes package          | `genes-ts` `1.39.0`                        |
| Genes revision         | `c9a406bd4c9308fcb806c5033b40ffb3951d3624` |
| helder.set             | `0.3.1`                                    |
| TypeScript             | `5.5.4`                                    |
| Electron               | `43.3.0`                                   |
| esbuild                | `0.28.2`                                   |

The repository bootstrap and neutral runtime fixture are extraction changes.
They are not part of the accepted GameCarry subtree. GameCarry product policy
and native application composition remain in GameCarry.

## Later additions

These externs were written in this repository. They are not copied from
GameCarry or from another product. Electron's type declarations are the authority
for each native API.

- Version `0.2.0` added application readiness, the user-data path, one window,
  local page loading, and navigation denial. A second product needed them.
- Version `0.3.0` added the exact Electron application-root call.
- Version `0.4.0` added Electron's single-instance lock request without
  arguments. The native fixture proves lock contention between two Electron
  processes that share one temporary user-data directory.

Consumers own every path, URL, option value, storage rule, and IPC contract.
They also own lifecycle, focus, command-line, and second-instance policy.
