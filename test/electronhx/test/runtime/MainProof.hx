package electronhx.test.runtime;

import electronhx.ipc.IpcMain;
import electronhx.utility.UtilityProcess;
import electronhx.utility.UtilityProcess.UtilityProcessExitEvent;
import electronhx.utility.UtilityProcess.UtilityProcessHost;
import electronhx.utility.UtilityProcess.UtilityProcessMessageEvent;
import electronhx.utility.UtilityProcess.UtilityProcessSpawnEvent;
import genes.ts.Unknown;

final IPC_CHANNEL = "electron-hx.runtime.round-trip@1";
final EVENT_CHANNEL = "electron-hx.runtime.event@1";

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

/** Start one utility worker and report its first native response. */
@:expose("startUtilityProof")
@:genes.moduleFunction("startUtilityProof")
function startUtilityProof(
  modulePath:String,
  request:Unknown,
  onResponse:Unknown->Void,
  onEarlyExit:Int->Void
):Void {
  final worker:UtilityProcess = UtilityProcessHost.fork(modulePath);
  var settled = false;

  worker.onMessage(UtilityProcessMessageEvent.Message, response -> {
    settled = true;
    worker.kill();
    onResponse(response);
  });
  worker.onExit(UtilityProcessExitEvent.Exit, code -> {
    if (!settled)
      onEarlyExit(code);
  });
  worker.onSpawn(UtilityProcessSpawnEvent.Spawn, () ->
    worker.postMessage(request));
}

/** Runtime composition is called by the native Electron test harness. */
class MainProof {
  static function main():Void {}
}
