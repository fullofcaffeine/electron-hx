# Source provenance

electron-hx began as a product-neutral incubator in GameCarry. The repository
owner authorized this private extraction through GameCarry Bead `gc-ea7.1`.

## Accepted source

- Repository: `https://github.com/fullofcaffeine/gamecarry`
- Revision: `0cddfd7b8a985749127fb93ba22cf11714036078`
- Path: `packages/electron-hx`
- Git tree: `1f01c8a8f45406181be409417dd769d6ed4a2b84`
- Reproducible Git archive SHA-256: `c4dd22e7888a1c5de0cf0516b46c004722147f45f07f7e602ad24f098fa7d8b5`
- Package: `@gamecarry/electron-hx` version `0.0.0`, private
- Source license: no license grant pending owner selection
- Current license: the owner later selected the MIT license. See `LICENSE`.

The extraction keeps the five source modules byte-identical:

From the GameCarry repository, this command reproduces the archive digest:

```sh
git archive --format=tar 0cddfd7b8a985749127fb93ba22cf11714036078 packages/electron-hx
```

The archive retains the `packages/electron-hx/` prefix. Git takes its file
times from the named commit, so repeated archives have the same bytes.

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

## Caffeine second-consumer addition

Caffeine task `cafetera-4vzs.37.4` and electron-hx task `ehx-8dw` justify the
additive 0.2 surface. The consumer baseline is Caffeine commit
`8d86c4e3c9135ccd13c5958ce9da17115656385e`. Its Haxe-owned desktop tracer needs
Electron application readiness, the private user-data root, one sandboxed
window, local renderer loading, and explicit navigation denial.

The new externs are authored in this repository. They are not copied from
GameCarry or Caffeine. Electron `43.3.0` declarations remain the native API
authority. Caffeine owns every path, URL, option value, lifecycle decision,
storage rule, IPC contract, and user-facing behavior.

Task `ehx-7ko` adds the exact Electron application-root call needed to turn the
same Caffeine tracer into a packaged app. It replaces no source and adds no
path policy; Electron remains the native API authority.

Task `ehx-574` adds Electron's exact no-argument single-instance lock request.
The neutral native fixture proves lock contention across two Electron processes
that share one temporary user-data directory. Consumers retain all lifecycle,
focus, command-line, and second-instance event policy.
