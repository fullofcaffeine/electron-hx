# electron-hx

electron-hx gives Haxe applications a small, typed boundary to Electron. It
binds the Electron APIs already proven by GameCarry without owning application
policy.

The library contains exact externs for these APIs:

- `contextBridge`
- `ipcMain`
- `ipcRenderer`
- `utilityProcess`
- utility-worker `process.parentPort`

Native messages enter Haxe as `genes.ts.Unknown`. A consumer must validate each
message before trusted application code reads it.

## Boundary

The library lets a preload expose a closed API. It also lets Electron main and
a utility worker exchange untrusted values through exact native calls.

The library does not provide a router or channel registry. It never exposes
`ipcRenderer` to a renderer page. Each consumer owns its bridge names, fixed
channels, codecs, authorization, window policy, storage, and lifecycle.

## Install from an accepted revision

Use an authenticated SSH identity and add an exact Git revision through Lix:

```sh
lix install git:git@github.com:/fullofcaffeine/electron-hx#<accepted-commit>
```

Then add the library to a Haxe build:

```hxml
-lib electron-hx
```

The repository is private. The current license does not grant redistribution.

## Development

Use Node 22.22.0 and pnpm 10.13.1. Then run:

```sh
pnpm install --frozen-lockfile
pnpm check
```

The gate compiles authored Haxe with Genes. It applies strict TypeScript
checking and examines the generated output. A real Electron process also proves
the bridge, IPC, utility process, and parent-port calls. The renderer proof uses
context isolation and sandboxing with Node integration disabled.

Generated files stay under `build/`. They are removable and are not source.

## Task coordination

Run the reviewed Beads route before a task operation:

```sh
scripts/beads/bd.sh check
scripts/beads/bd.sh prime
```

See `docs/provenance.md` for the exact GameCarry source. See
`docs/versioning.md` for compatibility and release rules.
