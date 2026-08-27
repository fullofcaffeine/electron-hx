import assert from "node:assert/strict";
import { fileURLToPath } from "node:url";

import { app, BrowserWindow } from "electron";

import {
  installRuntimeIpc,
  prepareWindowProof,
  startWindowProof,
  startUtilityProof,
} from "../../build/runtime/main.mjs";

const preloadPath = fileURLToPath(
  new URL("../../build/runtime/preload.cjs", import.meta.url),
);
const workerPath = fileURLToPath(
  new URL("../../build/runtime/worker.cjs", import.meta.url),
);
const rendererPath = fileURLToPath(new URL("./window.html", import.meta.url));
const request = {
  schemaVersion: "electron-hx.runtime-request@1",
  sequence: 7,
};

prepareWindowProof();

process.on("unhandledRejection", (problem) => {
  console.error(problem);
  app.exit(1);
});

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
        startUtilityProof(
          workerPath,
          request,
          (response, exitCode) => resolve({ response, exitCode }),
          (reason) => reject(new Error(reason)),
        );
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
        `(() => {
          const bridge = globalThis.electronHxProof;
          let dispose = () => {};
          const event = new Promise((resolve) => {
            dispose = bridge.onEvent(resolve);
          });
          return Promise.all([
            bridge.roundTrip(${JSON.stringify(request)}),
            event,
          ]).then(([reply, eventValue]) => ({ reply, eventValue }))
            .finally(() => dispose());
        })()`,
      ),
      "context bridge, IPC reply, and IPC event proof",
    );
    const utilityResult = await utilityResultPromise;
    const windowResult = await withTimeout(
      new Promise((resolve, reject) => {
        startWindowProof(
          rendererPath,
          (
            currentUrl,
            appPathAvailable,
            userDataAvailable,
            windowOpenHandlerInvoked,
            windowCountContained,
          ) =>
            resolve({
              currentUrl,
              appPathAvailable,
              userDataAvailable,
              windowOpenHandlerInvoked,
              windowCountContained,
            }),
          (reason) => reject(new Error(reason)),
        );
      }),
      "App and BrowserWindow proof",
    );
    assert.deepEqual(bridgeResult.reply, request);
    assert.deepEqual(bridgeResult.eventValue, request);
    assert.deepEqual(utilityResult.response, request);
    assert.equal(Number.isInteger(utilityResult.exitCode), true);
    assert.equal(windowResult.currentUrl.startsWith("file:"), true);
    assert.equal(windowResult.currentUrl.includes("example.com"), false);
    assert.equal(windowResult.appPathAvailable, true);
    assert.equal(windowResult.userDataAvailable, true);
    assert.equal(windowResult.windowOpenHandlerInvoked, true);
    assert.equal(windowResult.windowCountContained, true);
    assert.equal(
      await window.webContents.executeJavaScript(
        "globalThis.electronHxProof.schemaVersion",
      ),
      "electron-hx.runtime-bridge@1",
    );

    process.stdout.write(
      "Real Electron App, BrowserWindow, bridge, IPC, utility process, and parent port passed.\n",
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
