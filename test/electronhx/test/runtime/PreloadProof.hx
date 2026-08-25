package electronhx.test.runtime;

import electronhx.ipc.IpcRenderer;
import electronhx.ipc.IpcRenderer.IpcRendererEvent;
import electronhx.preload.ContextBridge;
import genes.ts.Unknown;
import js.lib.Promise;

final IPC_CHANNEL = "electron-hx.runtime.round-trip@1";
final EVENT_CHANNEL = "electron-hx.runtime.event@1";

typedef RuntimeBridge = {
  final schemaVersion:String;
  final roundTrip:Unknown->Promise<Unknown>;
}

/** Real preload proof that exposes one named function, never raw IPC. */
class PreloadProof {
  static function main():Void {
    final ignoredEvent:(IpcRendererEvent, Unknown)->Void = (_event, _value) -> {};
    IpcRenderer.on(EVENT_CHANNEL, ignoredEvent);
    IpcRenderer.removeListener(EVENT_CHANNEL, ignoredEvent);

    final bridge:RuntimeBridge = {
      schemaVersion: "electron-hx.runtime-bridge@1",
      roundTrip: request -> IpcRenderer.invoke(IPC_CHANNEL, request)
    };
    ContextBridge.exposeInMainWorld("electronHxProof", bridge);
  }
}
