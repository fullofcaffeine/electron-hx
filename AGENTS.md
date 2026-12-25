# electron-hx agent instructions

electron-hx is an open-source Haxe library for a small, typed Electron host
surface.
This repository owns the library. Consumer repositories own product behavior.

Outside contributors do not need the Beads steps in this file. These steps are
for the maintainers and their agents.

## Bootstrap

Read this file before repository work. No closer instruction file exists.

Use `electron-hx-agent` as the stable agent ID. Use the repository Beads
wrapper for every task or coordination operation:

```sh
scripts/beads/bd.sh check
scripts/beads/bd.sh prime
```

If a clean checkout has no local database, run these commands:

```sh
scripts/beads/bd.sh check
scripts/beads/bd.sh bootstrap --actor electron-hx-agent
scripts/beads/bd.sh check
```

The first command requires the exact client identity and a successful native
read-only database open. The bootstrap command recovers the repository
database. Never use a bare `bd` command in this repository.
For every agent write, pass `--actor electron-hx-agent` and use a role-based
Git author email. Do not let ambient personal identity become Beads metadata.
The bootstrap actor flag follows the subcommand because the wrapper must select
the no-database recovery route before it forwards Beads arguments.
The repository toolchain pin and the operator environment own executable
acquisition. The wrapper is a compatibility gate, not a binary package manager.

## Ownership

- electron-hx owns the exact `app`, `BrowserWindow`, `contextBridge`,
  `ipcMain`, `ipcRenderer`, `utilityProcess`, and utility-worker `parentPort` externs.
- Genes owns Haxe-to-TypeScript generation and JavaScript interop semantics.
- Electron owns native runtime behavior and native type declarations.
- Consumers own bridge names, channels, commands, authorization, window policy,
  storage, codecs, lifecycle, routes, and user experience.
- Beads owns task state and shared-library coordination history.
- Git owns source history. Releases identify accepted immutable revisions.

Do not add a router, raw renderer IPC, product identifier, or universal desktop
abstraction. Add an Electron API only after a real consumer proves the need.
Keep protocol and session externs out of the current surface. A consumer must
propose and prove each later addition separately.

## Haxe and interop

Keep ordinary Haxe strongly typed. Do not use `Dynamic`, `Any`, `untyped`,
`Reflect`, or unchecked casts. Use `genes.ts.Unknown` only at an untrusted
native boundary. Validate that value in the consumer before trusted code reads
it.

Prefer exact externs for Electron exports. Keep target-specific metadata beside
the extern that needs it. Do not add handwritten TypeScript wrappers around an
API that Haxe and Genes can represent.

Treat authored Haxe as the source of truth. Never repair generated TypeScript.
Inspect generated output for precise imports, `unknown` boundaries, readable
types, and the absence of unsafe casts.

## Changes and releases

Use an isolated worktree and a pull request for reusable changes. Read the live
task and the non-actionable shared-library history before public API work.
Append an intent comment before implementation and an outcome comment after a
merge or handoff.

Run the complete local gate on the exact unchanged commit:

```sh
pnpm install --frozen-lockfile
pnpm check
```

`pnpm install` turns on the Git hooks in `.githooks/`. They run a secret scan and
a file policy. Do not bypass a finding. See `docs/GIT_HOOKS.md`.

Hosted CI runs the same gate and the secret scan. Local exact-head evidence is
also required. Record the command, runtime versions, commit, and result in Beads and
the pull request.

The real Electron fixture must keep `contextIsolation: true`,
`nodeIntegration: false`, and `sandbox: true`. These settings prove that the
closed preload surface works with a secure renderer baseline. They do not make
window policy part of this library.

Use semantic versioning as described in `docs/versioning.md`. Consumers must
pin an exact accepted commit. Do not ask a consumer to pin an unmerged branch.

Every agent-created pull request needs an `Agent provenance` section. State the
agent role, task, current owner, and takeover boundary. Do not publish a
person's full name in repository or pull-request content.

Write documentation, commit bodies, and reviews in clear, simple English.
Explain the practical result before internal names. Preserve exact limitations
and evidence.
