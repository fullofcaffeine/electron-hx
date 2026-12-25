# Contributing

Bug reports and code contributions are welcome. Your contribution is licensed
under the [MIT license](LICENSE) of this repository.

## Before you write code

Open an issue first for a new API. The library stays small: an API is added only
when a real application needs it. Say which application needs it and which
Electron API it uses.

## Make a change

1. Install Node 22.22.0, pnpm 10.13.1, and
   [Gitleaks](https://github.com/gitleaks/gitleaks).
2. Run `pnpm install --frozen-lockfile`. This also turns on the Git hooks that
   look for secrets. See [docs/GIT_HOOKS.md](docs/GIT_HOOKS.md).
3. Change the Haxe source in `src/`. Do not edit generated files.
4. Add or change a test that fails without your change.
5. Run `pnpm check`.
6. Open a pull request. Explain the reason, and show the result of the check.

Do not use `Dynamic`, `Any`, `untyped`, `Reflect`, or an unchecked cast. The
tests refuse them in `src/`.

## Things you can ignore

The directories `.beads/` and `scripts/beads/` hold the task tracker of the
maintainers. `AGENTS.md` contains instructions for their coding agents. You do
not need them.

`package.json` contains `"private": true`. This setting only makes `npm publish`
fail, so that nobody publishes the package by accident. It does not limit the
license.
