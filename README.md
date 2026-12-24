# electron-hx

electron-hx gives [Haxe](https://haxe.org) applications a small, typed boundary
to [Electron](https://www.electronjs.org). You write the Electron main process,
preload script, and utility worker in Haxe.
[Genes](https://github.com/fullofcaffeine/genes-ts) compiles that Haxe to
TypeScript or JavaScript that calls Electron directly. The library adds no
runtime code of its own.

It binds only the Electron APIs that a real application already uses. It does
not own application policy.

## Status

The library is before version 1.0. The API is small on purpose, and a minor
release can change a Haxe type. Each release is tested with Electron 43.3.0,
Haxe 4.3.7, and Genes 1.39.0. It is not published on Haxelib or npm. Install it
from an exact Git revision, as shown below.

The library contains exact externs for these APIs:

- `app`
- `BrowserWindow` and bounded `WebContents` window-policy operations
- `contextBridge`
- `ipcMain`
- `ipcRenderer`
- `utilityProcess`
- utility-worker `process.parentPort`

Native messages enter Haxe as `genes.ts.Unknown`. A consumer must validate each
message before trusted application code reads it.

## Boundary

The library lets Haxe own application readiness and one native window without
owning its policy. It lets a preload expose a closed API. It also lets Electron
main and a utility worker exchange untrusted values through exact native calls.

The library does not provide a shell, router, protocol loader, session policy,
or channel registry. It never exposes `ipcRenderer` to a renderer page. Each
consumer owns its bridge names, fixed channels, codecs, authorization, files,
URLs, window options, navigation decisions, storage, lifecycle, and user
experience.

## Install

Your project needs Haxe, [Lix](https://github.com/lix-pm/lix.client), Genes, and
the `electron` npm package. Add an exact commit of this repository through Lix.
Use the commit of a release tag, for example `v0.4.0`:

```sh
lix install github:fullofcaffeine/electron-hx#<release-commit>
```

Then add the library to a Haxe build:

```hxml
-lib electron-hx
```

## Use

This main-process example opens one sandboxed window and answers one request
from the preload script:

```haxe
import electronhx.app.App;
import electronhx.ipc.IpcMain;
import electronhx.window.BrowserWindow;

class Main {
  static function main():Void {
    App.whenReady().then(_ -> {
      final window = new BrowserWindow({
        width: 1280,
        height: 800,
        webPreferences: {
          preload: "preload.cjs",
          contextIsolation: true,
          nodeIntegration: false,
          sandbox: true
        }
      });
      // The request is untrusted. Validate it before you use it.
      IpcMain.handle("my-app.ping", (_event, request) -> request);
      window.loadFile("index.html");
    });
  }
}
```

The files in `test/electronhx/test/` show each API in a complete program,
including the preload bridge and the utility process.

## Development

Use Node 22.22.0 and pnpm 10.13.1. Then run:

```sh
pnpm install --frozen-lockfile
pnpm check
```

The gate compiles authored Haxe with Genes. It applies strict TypeScript
checking and examines the generated output. A real Electron process also proves
App readiness, a BrowserWindow with denied external navigation, the bridge,
IPC, utility process, and parent-port calls. The renderer proof uses context
isolation and sandboxing with Node integration disabled.

Generated files stay under `build/`. They are removable and are not source.

## Task coordination

Run the reviewed Beads route before a task operation:

```sh
scripts/beads/bd.sh check
scripts/beads/bd.sh prime
```

See `docs/provenance.md` for the origin of the source. See
`docs/versioning.md` for compatibility and release rules.

## License

electron-hx is available under the MIT license. See `LICENSE`.
