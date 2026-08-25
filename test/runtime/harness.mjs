import assert from "node:assert/strict";
import { fileURLToPath } from "node:url";

import { app, BrowserWindow } from "electron";

import {
  installRuntimeIpc,
  startUtilityProof,
} from "../../build/runtime/main.mjs";

const preloadPath = fileURLToPath(
  new URL("../../build/runtime/preload.cjs", import.meta.url),
);
const workerPath = fileURLToPath(
  new URL("../../build/runtime/worker.cjs", import.meta.url),
);
const request = {
  schemaVersion: "electron-hx.runtime-request@1",
  sequence: 7,
};

function withTimeout(promise, label) {
  let timeout;
  return Promise.race([
    promise,
    new Promise((_, reject) => {
      timeout = setTimeout(
        () => reject(new Error(`${label} timed out`)),
        30_000,
      );
    }),
  ]).finally(() => clearTimeout(timeout));
}

async function runProof() {
  let window;
  try {
    installRuntimeIpc();
    const utilityResultPromise = withTimeout(
      new Promise((resolve, reject) => {
        startUtilityProof(workerPath, request, resolve, (code) => {
          reject(
            new Error(`utility process exited before its response: ${code}`),
          );
        });
      }),
      "utility process proof",
    );

    window = new BrowserWindow({
      show: false,
      webPreferences: {
        contextIsolation: true,
        nodeIntegration: false,
        preload: preloadPath,
        sandbox: true,
      },
    });
    await withTimeout(
      window.loadURL("data:text/html,<main>electron-hx runtime proof</main>"),
      "window load",
    );

    const bridgeResult = await withTimeout(
      window.webContents.executeJavaScript(
        `globalThis.electronHxProof.roundTrip(${JSON.stringify(request)})`,
      ),
      "context bridge and IPC proof",
    );
    const utilityResult = await utilityResultPromise;

    assert.deepEqual(bridgeResult, request);
    assert.deepEqual(utilityResult, request);
    assert.equal(
      await window.webContents.executeJavaScript(
        "globalThis.electronHxProof.schemaVersion",
      ),
      "electron-hx.runtime-bridge@1",
    );

    process.stdout.write(
      "Real Electron bridge, IPC, utility process, and parent port passed.\n",
    );
  } finally {
    if (window && !window.isDestroyed()) {
      window.destroy();
    }
  }
}

app.whenReady().then(async () => {
  try {
    await runProof();
    app.quit();
  } catch (error) {
    console.error(error);
    app.exit(1);
  }
});
