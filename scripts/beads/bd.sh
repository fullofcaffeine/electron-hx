#!/usr/bin/env sh
set -eu

EXPECTED_VERSION='bd version 1.1.0 (c3e600c94)'
WORKTREE_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
COMMON_DIR=$(git -C "$WORKTREE_ROOT" rev-parse --git-common-dir 2>/dev/null || true)
case "$COMMON_DIR" in
  /*) ;;
  "")
    echo "electron-hx-beads: unable to resolve the shared Git repository" >&2
    exit 2
    ;;
  *) COMMON_DIR="$WORKTREE_ROOT/$COMMON_DIR" ;;
esac
PRIMARY_ROOT=$(CDPATH= cd -- "$COMMON_DIR/.." && pwd)
BD_BIN=${ELECTRON_HX_BD_BIN:-}

if [ -z "$BD_BIN" ]; then
  BD_BIN=$(command -v bd || true)
fi

if [ -z "$BD_BIN" ] || [ ! -x "$BD_BIN" ]; then
  echo "electron-hx-beads: reviewed bd executable is unavailable on PATH" >&2
  exit 2
fi

VERSION_OUTPUT=$($BD_BIN version 2>&1) || {
  echo "electron-hx-beads: unable to inspect the reviewed executable" >&2
  exit 2
}
ACTUAL_VERSION=$(printf '%s\n' "$VERSION_OUTPUT" | tail -n 1)
VERSION_PREAMBLE=$(printf '%s\n' "$VERSION_OUTPUT" | sed '$d')

if [ -n "$VERSION_PREAMBLE" ]; then
  WARNING_DIRECTORY=$(CDPATH= cd -- "$WORKTREE_ROOT/.beads" 2>/dev/null && pwd -P) || {
    echo "electron-hx-beads: unable to resolve the coordination directory" >&2
    exit 2
  }
  WARNING_PREFIX="Warning: $WARNING_DIRECTORY has permissions "
  WARNING_SUFFIX=" (recommended: 0700). Run: chmod 700 $WARNING_DIRECTORY"
  case "$VERSION_PREAMBLE" in
    "$WARNING_PREFIX"0[0-7][0-7][0-7]"$WARNING_SUFFIX") ;;
    *)
      echo "electron-hx-beads: refusing unexpected client diagnostics" >&2
      exit 2
      ;;
  esac
fi

if [ "$ACTUAL_VERSION" != "$EXPECTED_VERSION" ]; then
  echo "electron-hx-beads: refusing unreviewed client" >&2
  echo "electron-hx-beads: expected: $EXPECTED_VERSION" >&2
  echo "electron-hx-beads: found:    $ACTUAL_VERSION" >&2
  exit 2
fi

if [ ! -d "$PRIMARY_ROOT/.beads/dolt" ] && [ ! -d "$PRIMARY_ROOT/.beads/embeddeddolt" ]; then
  case "${1:-}" in
    check)
      printf 'electron-hx-beads: OK: %s; readonly_preflight=not-applicable:no-database\n' "$ACTUAL_VERSION"
      exit 0
      ;;
    bootstrap)
      shift
      if [ -L "$PRIMARY_ROOT/.beads" ] || [ ! -d "$PRIMARY_ROOT/.beads" ]; then
        echo "electron-hx-beads: refusing an unsafe .beads directory" >&2
        exit 2
      fi
      chmod 700 "$PRIMARY_ROOT/.beads"
      cd "$PRIMARY_ROOT"
      exec "$BD_BIN" bootstrap --non-interactive "$@"
      ;;
    *)
      echo "electron-hx-beads: database is absent; run scripts/beads/bd.sh check, then bootstrap" >&2
      exit 3
      ;;
  esac
fi

if ! "$BD_BIN" -C "$PRIMARY_ROOT" --readonly info --json >/dev/null; then
  echo "electron-hx-beads: client/database compatibility preflight failed" >&2
  echo "electron-hx-beads: no write was attempted" >&2
  exit 2
fi

if [ "${1:-}" = check ]; then
  printf 'electron-hx-beads: OK: %s; read-only schema handshake passed\n' "$ACTUAL_VERSION"
  exit 0
fi

if [ "$#" -eq 0 ]; then
  echo "usage: scripts/beads/bd.sh check | bootstrap | <bd arguments...>" >&2
  exit 2
fi

exec "$BD_BIN" -C "$PRIMARY_ROOT" "$@"
