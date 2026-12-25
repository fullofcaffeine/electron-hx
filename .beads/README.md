# electron-hx Beads coordination

The repository-owned Beads database is the authority for tasks and shared
library coordination. Every operation must go through the reviewed repository
wrapper. Do not bypass it. This directory is for the maintainers. Outside
contributors do not need it.

## Required preflight

Run the compatibility check before every write:

```sh
scripts/beads/bd.sh check
```

If that check reports that no database exists, recover it in this order:

```sh
scripts/beads/bd.sh check
scripts/beads/bd.sh bootstrap --actor electron-hx-agent
scripts/beads/bd.sh check
```

Do not run `bootstrap` unless the first check reports no database. Its actor
flag follows the subcommand so the wrapper can select the recovery route.

## Agent writes

Use the stable role actor for every agent write:

```sh
scripts/beads/bd.sh --actor electron-hx-agent <write-command>
```

Use a role-based Git author email for agent writes. Do not copy ambient personal
identity or environment data into task metadata or comments.

## Read coordination context

Load the repository context and read the non-actionable shared history before a
shared-library change:

```sh
scripts/beads/bd.sh prime
scripts/beads/bd.sh show ehx-history
```

## Synchronize the database

Route Dolt synchronization through the same wrapper. Run the preflight first,
then use the stable actor because synchronization changes durable state:

```sh
scripts/beads/bd.sh --actor electron-hx-agent dolt pull
scripts/beads/bd.sh --actor electron-hx-agent dolt push
```
