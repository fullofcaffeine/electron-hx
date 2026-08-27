import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import test from "node:test";

const generated = new URL("../build/generated/", import.meta.url);

async function generatedFile(relativePath) {
  return readFile(new URL(relativePath, generated), "utf8");
}

test("the compile contract emits exact Electron imports and unknown values", async () => {
  const entry = await generatedFile("compile/electronhx/test/BuildMain.ts");

  assert.match(
    entry,
    /import \{app, BrowserWindow, contextBridge, ipcMain, ipcRenderer, utilityProcess\} from "electron"/,
  );
  assert.match(entry, /import \* as UtilityProcessRuntime from "node:process"/);
  assert.match(
    entry,
    /ipcMain\.handle\("electron-hx\.proof", function \(_event: import\('electron'\)\.IpcMainInvokeEvent, request: unknown\)/,
  );
  assert.match(
    entry,
    /const parent: import\('electron'\)\.ParentPort = UtilityProcessRuntime\.parentPort/,
  );
  assert.match(entry, /app\.getPath\("userData"\)/);
  assert.match(entry, /app\.getAppPath\(\)/);
  assert.match(entry, /app\.requestSingleInstanceLock\(\)/);
  assert.match(entry, /new BrowserWindow\(/);
  assert.match(entry, /contextIsolation": true/);
  assert.match(entry, /nodeIntegration": false/);
  assert.match(entry, /sandbox": true/);
  assert.match(entry, /setWindowOpenHandler/);
  assert.match(entry, /\.on\("will-navigate"/);
  assert.doesNotMatch(entry, /\bany\b|unsafeCast|gamecarry|caffeine/i);
});

test("the runtime fixture keeps raw IPC behind the preload", async () => {
  const main = await generatedFile(
    "runtime-main/electronhx/test/runtime/MainProof.ts",
  );
  const preload = await generatedFile(
    "runtime-preload/electronhx/test/runtime/PreloadProof.ts",
  );
  const worker = await generatedFile(
    "runtime-worker/electronhx/test/runtime/WorkerProof.ts",
  );

  assert.match(main, /export function installRuntimeIpc\(\): void/);
  assert.match(main, /export function prepareWindowProof\(\): void/);
  assert.match(main, /app\.enableSandbox\(\)/);
  assert.match(
    main,
    /export function startWindowProof\(rendererPath: string, onComplete:/,
  );
  assert.match(main, /app\.whenReady\(\)/);
  assert.match(main, /app\.getPath\("userData"\)/);
  assert.match(main, /app\.getAppPath\(\)/);
  assert.match(
    main,
    /export function requestSingleInstanceLockProof\(\): boolean/,
  );
  assert.match(main, /return app\.requestSingleInstanceLock\(\)/);
  assert.match(main, /new BrowserWindow\(/);
  assert.match(main, /setWindowOpenHandler/);
  assert.match(main, /windowOpenHandlerInvoked = true/);
  assert.match(main, /BrowserWindow\.getAllWindows\(\)\.length/);
  assert.match(main, /event\.preventDefault\(\)/);
  assert.match(main, /\.loadFile\(rendererPath\)/);
  assert.match(
    main,
    /export function startUtilityProof\(modulePath: string, request: unknown, onComplete: \(\(arg0: unknown, arg1: number\) => void\), onFailure: \(\(arg0: string\) => void\)\): void/,
  );
  assert.match(main, /if \(!worker\.kill\(\)\)/);
  assert.match(
    main,
    /worker\.on\("exit",[\s\S]*onComplete\(receivedResponse, code\)/,
  );
  assert.match(preload, /contextBridge\.exposeInMainWorld\("electronHxProof"/);
  assert.match(
    preload,
    /ipcRenderer\.invoke\(PreloadProof_Fields_\.IPC_CHANNEL, request\)/,
  );
  assert.match(
    preload,
    /ipcRenderer\.on\(PreloadProof_Fields_\.EVENT_CHANNEL, wrapped\)/,
  );
  assert.match(preload, /listener\(value\)/);
  assert.match(
    preload,
    /ipcRenderer\.removeListener\(PreloadProof_Fields_\.EVENT_CHANNEL, wrapped\)/,
  );
  assert.doesNotMatch(preload, /listener\(_event/);
  assert.match(worker, /UtilityProcessRuntime\.parentPort/);

  for (const output of [main, preload, worker]) {
    assert.doesNotMatch(output, /\bany\b|unsafeCast|gamecarry|caffeine/i);
  }
});
