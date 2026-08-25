import assert from "node:assert/strict";
import { readdir, readFile } from "node:fs/promises";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../src", import.meta.url));
const runtimeHarness = new URL("./runtime/harness.mjs", import.meta.url);

async function sourceFiles(directory) {
  const entries = await readdir(directory, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const entryPath = path.join(directory, entry.name);
    if (entry.isDirectory()) {
      files.push(...(await sourceFiles(entryPath)));
    } else {
      files.push(path.relative(root, entryPath));
    }
  }
  return files.sort();
}

test("the public source stays closed and product-neutral", async () => {
  const files = await sourceFiles(root);
  assert.deepEqual(files, [
    "electronhx/ipc/IpcMain.hx",
    "electronhx/ipc/IpcRenderer.hx",
    "electronhx/preload/ContextBridge.hx",
    "electronhx/utility/ParentPort.hx",
    "electronhx/utility/UtilityProcess.hx",
  ]);

  const source = (
    await Promise.all(
      files.map((file) => readFile(path.join(root, file), "utf8")),
    )
  ).join("\n");

  assert.doesNotMatch(source, /\b(?:Dynamic|Any|untyped|Reflect|cast)\b/);
  assert.doesNotMatch(source, /gamecarry|caffeine/i);
  assert.doesNotMatch(source, /class\s+\w*(?:Router|DesktopHost|CommandBus)/);
  assert.doesNotMatch(
    await readFile(path.join(root, "electronhx/ipc/IpcRenderer.hx"), "utf8"),
    /static function (?:send|sendSync|postMessage)\b/,
  );
});

test("the real Electron proof uses the secure renderer baseline", async () => {
  const harness = await readFile(runtimeHarness, "utf8");

  assert.match(harness, /contextIsolation: true/);
  assert.match(harness, /nodeIntegration: false/);
  assert.match(harness, /sandbox: true/);
  assert.match(harness, /bridgeResult\.eventValue/);
  assert.match(harness, /utilityResult\.exitCode/);
});
