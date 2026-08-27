package electronhx.test;

import electronhx.app.App;
import electronhx.app.App.AppActivateEventName;
import electronhx.app.App.AppNoArgEventName;
import electronhx.app.App.AppPathName;
import electronhx.ipc.IpcMain;
import electronhx.ipc.IpcRenderer;
import electronhx.preload.ContextBridge;
import electronhx.utility.ParentPort;
import electronhx.utility.ParentPort.ParentPortMessageEventName;
import electronhx.utility.ParentPort.UtilityProcessRuntime;
import electronhx.utility.UtilityProcess;
import electronhx.utility.UtilityProcess.UtilityProcessExitEvent;
import electronhx.utility.UtilityProcess.UtilityProcessHost;
import electronhx.utility.UtilityProcess.UtilityProcessMessageEvent;
import electronhx.window.BrowserWindow;
import electronhx.window.BrowserWindow.BrowserWindowEventName;
import electronhx.window.BrowserWindow.WebContentsNavigationEventName;
import electronhx.window.BrowserWindow.WindowOpenAction;
import genes.ts.Unknown;

/** Compile-only proof that a closed Haxe record reaches Electron directly. */
class BuildMain {
  static function main():Void {
    App.enableSandbox();
    App.whenReady();
    App.getAppPath();
    App.getPath(AppPathName.UserData);
    App.requestSingleInstanceLock();
    App.onActivate(AppActivateEventName.Activate, (_event, _hasVisibleWindows) -> {});
    App.onWindowAllClosed(AppNoArgEventName.WindowAllClosed, () -> {});

    final window = new BrowserWindow({
      width: 1280,
      height: 800,
      minWidth: 960,
      minHeight: 640,
      show: false,
      backgroundColor: "#ffffff",
      webPreferences: {
        preload: "preload.cjs",
        nodeIntegration: false,
        nodeIntegrationInWorker: false,
        nodeIntegrationInSubFrames: false,
        contextIsolation: true,
        sandbox: true,
        webSecurity: true,
        allowRunningInsecureContent: false,
        experimentalFeatures: false,
        webviewTag: false
      }
    });
    window.once(BrowserWindowEventName.ReadyToShow, () -> window.show());
    window.webContents.setWindowOpenHandler(_details -> {action: WindowOpenAction.Deny});
    window.webContents.onNavigation(WebContentsNavigationEventName.WillNavigate,
      (event, _url) -> event.preventDefault());
    window.webContents.getURL();
    window.loadFile("index.html");
    BrowserWindow.getAllWindows();
    if (!window.isDestroyed()) window.destroy();
    App.quit();
    App.exit(1);

    ContextBridge.exposeInMainWorld("electronHxProof", {
      schemaVersion: "electron-hx.context-bridge-proof@1",
      ready: true
    });

    IpcMain.removeHandler("electron-hx.proof");
    IpcMain.handle("electron-hx.proof", (_event, request) -> request);
    IpcRenderer.invoke(
      "electron-hx.proof",
      Unknown.fromBoundary({schemaVersion: "electron-hx.ipc-proof@1"})
    );

    final worker:UtilityProcess = UtilityProcessHost.fork("worker.mjs");
    worker.onMessage(UtilityProcessMessageEvent.Message, _message -> {});
    worker.onExit(UtilityProcessExitEvent.Exit, _code -> {});
    worker.postMessage(Unknown.fromBoundary({schemaVersion: "electron-hx.utility-proof@1"}));
    final parent = UtilityProcessRuntime.parentPort;
    parent.onMessage(ParentPortMessageEventName.Message, event ->
      parent.postMessage(event.data));
  }
}
