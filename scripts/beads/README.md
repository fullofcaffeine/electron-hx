# Beads commands

Use `scripts/beads/bd.sh` for every Beads command. The wrapper validates the
reviewed client before it opens or changes the database.
Agents must pass `--actor electron-hx-agent` for writes and use a role-based Git
author email. Do not copy an ambient identity into durable coordination data.

Run the preflight first:

```sh
scripts/beads/bd.sh check
```

If the output reports that no local database exists, recover it:

```sh
scripts/beads/bd.sh check
scripts/beads/bd.sh bootstrap --actor electron-hx-agent
scripts/beads/bd.sh check
```

The bootstrap actor flag follows the subcommand so the wrapper can select the
no-database recovery route.

The database is the task and coordination authority. The JSONL export is not a
sync protocol. Route synchronization through the wrapper with the stable actor:

```sh
scripts/beads/bd.sh --actor electron-hx-agent dolt pull
scripts/beads/bd.sh --actor electron-hx-agent dolt push
```
