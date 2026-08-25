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
