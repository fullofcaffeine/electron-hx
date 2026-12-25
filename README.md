<p align="center">
  <img src="assets/logo.svg" alt="electron-hx logo: a desktop window with two parts that lock together" width="150" />
</p>

<h1 align="center">electron-hx</h1>

<p align="center">
  <strong>Write your Electron main process, preload script, and worker in typed Haxe.</strong>
</p>

<p align="center">
  <a href="https://github.com/fullofcaffeine/electron-hx/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/fullofcaffeine/electron-hx/actions/workflows/ci.yml/badge.svg?branch=main" /></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue" /></a>
  <a href=".haxerc"><img alt="Tested with Haxe 4.3.7" src="https://img.shields.io/badge/Haxe-4.3.7-ea8220" /></a>
  <a href="package.json"><img alt="Tested with Electron 43.10.1" src="https://img.shields.io/badge/Electron-43.10.1-47848f" /></a>
</p>

<p align="center">
  <a href="#why-use-it">Why</a> ·
  <a href="#what-is-covered">What is covered</a> ·
  <a href="#install">Install</a> ·
  <a href="#limits">Limits</a> ·
  <a href="#development">Development</a>
</p>

electron-hx tells the [Haxe](https://haxe.org) compiler the exact types of a small
set of [Electron](https://www.electronjs.org) APIs.
[Genes](https://github.com/fullofcaffeine/genes-ts) then writes TypeScript that
calls Electron directly. The library adds no runtime code of its own.

**You write this Haxe:**

```haxe
import electronhx.app.App;
import electronhx.ipc.IpcMain;
import electronhx.window.BrowserWindow;

class Main {
  static function main():Void {
    App.whenReady().then(_ -> {
      final win = new BrowserWindow({
        webPreferences: {preload: App.getAppPath() + "/preload.cjs", sandbox: true}
      });
      IpcMain.handle("my-app.ping", (_event, request) -> request);
      win.loadFile("index.html");
    });
  }
}
```

**Genes writes this TypeScript** (the import and method from `Main.ts`):

```ts
import {app, BrowserWindow, ipcMain} from "electron"

	static main(): void {
		app.whenReady().then(function (_: void) {
			const win: BrowserWindow = new BrowserWindow({"webPreferences": {"preload": app.getAppPath() + "/preload.cjs", "sandbox": true}});
			ipcMain.handle("my-app.ping", function (_event: import('electron').IpcMainInvokeEvent, request: unknown) {
				return request;
			});
			return win.loadFile("index.html");
		});
	}
```

The message from the page has the type `unknown`. Haxe calls it
`genes.ts.Unknown`. Your code must validate it before trusted code can use it.

## Why use it

electron-hx is for Haxe developers who want a desktop application with Electron
and do not want to write its host code in another language.

- **Mistakes stop the build.** If you write `sandbox: "yes"`, Haxe reports that
  `String` should be `Bool`. Strict TypeScript then checks the output against
  Electron's own types.
- **Messages are untrusted by default.** Data that crosses a process boundary
  never becomes a normal Haxe value by accident.
- **There is no framework to learn.** The names and calls are Electron's own.

## What is covered

| Process        | Haxe type                           | What you can do                                                     |
| -------------- | ----------------------------------- | ------------------------------------------------------------------- |
| Main           | `electronhx.app.App`                | Wait until ready, get application paths, lock to one instance, quit |
| Main           | `electronhx.window.BrowserWindow`   | Open a window, load a file, deny new windows and navigation         |
| Main           | `electronhx.ipc.IpcMain`            | Answer requests from a page                                         |
| Main           | `electronhx.utility.UtilityProcess` | Start a utility worker and exchange messages with it                |
| Preload        | `electronhx.preload.ContextBridge`  | Give a page a small, fixed API                                      |
| Preload        | `electronhx.ipc.IpcRenderer`        | Send a request to the main process                                  |
| Utility worker | `electronhx.utility.ParentPort`     | Exchange messages with the main process                             |

The files in [test/electronhx/test/runtime](test/electronhx/test/runtime) use
each API in programs that run in a real Electron process.

## Install

You need [Haxe](https://haxe.org) 4.3.7, the
[Lix](https://github.com/lix-pm/lix.client) package manager, and the `electron`
npm package. If your project does not use Lix yet, run these commands in its
root directory:

```sh
npm install --global lix
lix scope create
lix install haxe 4.3.7
```

Then install the release tag:

```sh
lix install github:fullofcaffeine/electron-hx#v0.4.1
```

Lix writes the exact commit to `haxe_libraries/electron-hx.hxml`. Commit
that file, so that each build uses the same source. Lix also installs the Genes
revision that this library is tested with. Do not install an earlier tag. The
earlier tags do not contain the MIT license.

Save the example above as `src/Main.hx`. Create `build.hxml`, and then run
`haxe build.hxml`:

```hxml
-lib electron-hx
-cp src
--main Main
-js build/main/index.ts
-D genes.ts
-D genes.ts.no_extension
```

Bundle `build/main/index.ts` with a tool such as esbuild, and keep `electron` as
an external module. The `build:runtime` script in [package.json](package.json)
shows complete commands. Your application supplies `preload.cjs` and
`index.html`.

## Limits

- The library is before version 1.0. A minor release can change a Haxe type.
- It covers only the APIs in the table. It has no menus, dialogs, tray, session,
  or protocol support.
- It is tested with Electron 43.10.1, Haxe 4.3.7, and Genes 1.39.0, on macOS.
- It is not published on Haxelib or npm.
- It does not decide policy. Your application owns its channels, validation,
  window options, and storage. See [docs/scope.md](docs/scope.md).

## Development

Use Node 22.22.0 and pnpm 10.13.1:

```sh
pnpm install --frozen-lockfile
pnpm check
```

The check compiles the Haxe source, applies strict TypeScript, and examines the
generated output. Then it starts a real Electron application and proves the
window, bridge, message, worker, and single-instance calls.

- [CONTRIBUTING.md](CONTRIBUTING.md): how to propose a change.
- [SECURITY.md](SECURITY.md): how to report a vulnerability in private.
- [docs/versioning.md](docs/versioning.md): compatibility and release rules.
- [docs/provenance.md](docs/provenance.md): the origin of the source.

## License

[MIT](LICENSE), from version 0.4.1 on. The tags `v0.1.0` to `v0.4.0` contain a
notice that grants no license.
