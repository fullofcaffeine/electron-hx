import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import {
  chmod,
  copyFile,
  mkdir,
  mkdtemp,
  realpath,
  writeFile,
} from "node:fs/promises";
import { tmpdir } from "node:os";
import path from "node:path";
import { promisify } from "node:util";
import { fileURLToPath } from "node:url";
import test from "node:test";

const execFileAsync = promisify(execFile);
const wrapperSource = fileURLToPath(
  new URL("../scripts/beads/bd.sh", import.meta.url),
);

async function wrapperFixture(warning) {
  const root = await mkdtemp(path.join(tmpdir(), "electron-hx-beads-wrapper-"));
  const wrapper = path.join(root, "scripts", "beads", "bd.sh");
  const fakeClient = path.join(root, "fake-bd.sh");

  await mkdir(path.dirname(wrapper), { recursive: true });
  await mkdir(path.join(root, ".beads"));
  const beadsDirectory = await realpath(path.join(root, ".beads"));
  await copyFile(wrapperSource, wrapper);
  await chmod(wrapper, 0o755);
  await writeFile(
    fakeClient,
    `#!/bin/sh
set -eu
test "\${1:-}" = version
printf '%s\\n' "\${FAKE_BD_WARNING:-}"
printf '%s\\n' 'bd version 1.1.0 (c3e600c94)'
`,
  );
  await chmod(fakeClient, 0o755);
  await execFileAsync("git", ["init", "--quiet"], { cwd: root });

  return {
    root,
    wrapper,
    environment: {
      ...process.env,
      ELECTRON_HX_BD_BIN: fakeClient,
      FAKE_BD_WARNING: warning.replaceAll("<beads>", beadsDirectory),
    },
  };
}

test("the first check accepts the exact clean-checkout permission notice", async () => {
  const fixture = await wrapperFixture(
    "Warning: <beads> has permissions 0755 (recommended: 0700). Run: chmod 700 <beads>",
  );
  const result = await execFileAsync(fixture.wrapper, ["check"], {
    cwd: fixture.root,
    env: fixture.environment,
  });

  assert.match(result.stdout, /readonly_preflight=not-applicable:no-database/);
  assert.equal(result.stderr, "");
});

test("the first check still rejects an unrelated client diagnostic", async () => {
  const fixture = await wrapperFixture("Warning: unrelated diagnostic");

  await assert.rejects(
    execFileAsync(fixture.wrapper, ["check"], {
      cwd: fixture.root,
      env: fixture.environment,
    }),
    (error) => {
      assert.equal(error.code, 2);
      assert.match(error.stderr, /refusing unexpected client diagnostics/);
      return true;
    },
  );
});
