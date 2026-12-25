# Scope

electron-hx contains exact types for a small set of Electron APIs. An API is
added only after a real application needs it.

## What the library owns

- The Haxe types of the admitted Electron APIs and their direct native imports.
- The `genes.ts.Unknown` type on each native message. A consumer must validate
  the message before trusted application code reads it.

With these types, Haxe can own application readiness and a native window. A
preload script can expose a closed API. The main process and a utility worker can
exchange untrusted values through exact native calls.

## What the library does not provide

The library does not provide a shell, router, protocol loader, session policy, or
channel registry. It never exposes `ipcRenderer` to a renderer page.

## What your application owns

Your application owns its bridge names, fixed channels, codecs, authorization,
files, URLs, window options, navigation decisions, storage, lifecycle, and user
experience.
