package electronhx.test.runtime;

import electronhx.app.App;
import electronhx.app.App.AppPathName;
import electronhx.ipc.IpcMain;
import electronhx.utility.UtilityProcess;
import electronhx.utility.UtilityProcess.UtilityProcessExitEvent;
import electronhx.utility.UtilityProcess.UtilityProcessHost;
import electronhx.utility.UtilityProcess.UtilityProcessMessageEvent;
import electronhx.utility.UtilityProcess.UtilityProcessSpawnEvent;
import electronhx.window.BrowserWindow;
import electronhx.window.BrowserWindow.WebContentsNavigationEventName;
import electronhx.window.BrowserWindow.WindowOpenAction;
import genes.ts.Unknown;

final IPC_CHANNEL = "electron-hx.runtime.round-trip@1";
final EVENT_CHANNEL = "electron-hx.runtime.event@1";

/**
  Enable Electron sandboxing before the native application becomes ready.
**/
@:expose("prepareWindowProof")
@:genes.moduleFunction("prepareWindowProof")
function prepareWindowProof():Void {
  App.enableSandbox();
}

/** Request Electron's native single-instance lock without selecting lifecycle policy. */
@:expose("requestSingleInstanceLockProof")
@:genes.moduleFunction("requestSingleInstanceLockProof")
function requestSingleInstanceLockProof():Bool {
  return App.requestSingleInstanceLock();
}

/**
  Prove App and BrowserWindow against one local file and denied navigation.
**/
@:expose("startWindowProof")
@:genes.moduleFunction("startWindowProof")
function startWindowProof(
  rendererPath:String,
  onComplete:(String, Bool, Bool, Bool, Bool)->Void,
  onFailure:String->Void
):Void {
  App.whenReady().then(_ -> {
    final appPathAvailable = App.getAppPath().length > 0;
    final userDataAvailable = App.getPath(AppPathName.UserData).length > 0;
    final initialWindowCount = BrowserWindow.getAllWindows().length;
    var windowOpenHandlerInvoked = false;
    final window = new BrowserWindow({
      show: false,
      webPreferences: {
        contextIsolation: true,
        nodeIntegration: false,
        nodeIntegrationInWorker: false,
        nodeIntegrationInSubFrames: false,
        sandbox: true,
        webSecurity: true,
        allowRunningInsecureContent: false,
        experimentalFeatures: false,
        webviewTag: false
      }
    });
    window.webContents.setWindowOpenHandler(_details -> {
      windowOpenHandlerInvoked = true;
      return {action: WindowOpenAction.Deny};
    });
    window.webContents.onNavigation(
      WebContentsNavigationEventName.WillNavigate,
      (event, url) -> {
        if (url.indexOf("file:") != 0) event.preventDefault();
      }
    );
    window.loadFile(rendererPath).then(_ -> {
      haxe.Timer.delay(() -> {
        final currentUrl = window.webContents.getURL();
        final windowCountContained = BrowserWindow.getAllWindows().length == initialWindowCount + 1;
        if (!window.isDestroyed()) window.destroy();
        if (currentUrl.indexOf("file:") == 0) {
          onComplete(currentUrl, appPathAvailable, userDataAvailable, windowOpenHandlerInvoked, windowCountContained);
        } else {
          onFailure("the BrowserWindow escaped its local renderer");
        }
      }, 100);
    });
  });
}

enum abstract UtilityProofState(Int) {
  final WaitingForSpawn = 0;
  final WaitingForResponse = 1;
  final WaitingForExit = 2;
  final Complete = 3;
  final Failed = 4;
}

/** Install one neutral round-trip handler after Electron reports ready. */
@:expose("installRuntimeIpc")
@:genes.moduleFunction("installRuntimeIpc")
function installRuntimeIpc():Void {
  IpcMain.removeHandler(IPC_CHANNEL);
  IpcMain.handle(IPC_CHANNEL, (event, request) -> {
    final frame = event.senderFrame;
    if (frame != null && frame.url.length > 0)
      event.sender.send(EVENT_CHANNEL, request);
    return request;
  });
}

/** Prove one spawn, response, successful kill request, and observed exit. */
@:expose("startUtilityProof")
@:genes.moduleFunction("startUtilityProof")
function startUtilityProof(
  modulePath:String,
  request:Unknown,
  onComplete:(Unknown, Int)->Void,
  onFailure:String->Void
):Void {
  final worker:UtilityProcess = UtilityProcessHost.fork(modulePath);
  var state = UtilityProofState.WaitingForSpawn;
  var receivedResponse = request;

  function fail(reason:String):Void {
    if (state != UtilityProofState.Complete && state != UtilityProofState.Failed) {
      state = UtilityProofState.Failed;
      onFailure(reason);
    }
  }

  worker.onMessage(UtilityProcessMessageEvent.Message, message -> {
    if (state != UtilityProofState.WaitingForResponse) {
      fail("utility process emitted an out-of-order or duplicate response");
    } else {
      state = UtilityProofState.WaitingForExit;
      receivedResponse = message;
      if (!worker.kill())
        fail("utility process rejected the kill request");
    }
  });
  worker.onExit(UtilityProcessExitEvent.Exit, code -> {
    if (state != UtilityProofState.WaitingForExit) {
      fail("utility process exited before a response or more than once");
    } else {
      state = UtilityProofState.Complete;
      onComplete(receivedResponse, code);
    }
  });
  worker.onSpawn(UtilityProcessSpawnEvent.Spawn, () -> {
    if (state != UtilityProofState.WaitingForSpawn) {
      fail("utility process emitted spawn more than once");
    } else {
      state = UtilityProofState.WaitingForResponse;
      worker.postMessage(request);
    }
  });
}

/** Runtime composition is called by the native Electron test harness. */
class MainProof {
  static function main():Void {}
}
