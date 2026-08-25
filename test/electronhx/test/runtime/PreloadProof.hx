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
  final onEvent:(Unknown->Void)->(Void->Void);
}

/** Wrap one native event and return an exact cleanup function. */
function onEvent(listener:Unknown->Void):Void->Void {
  var active = true;
  final wrapped:(IpcRendererEvent, Unknown)->Void = (_event, value) -> {
    if (active)
      listener(value);
  };
  IpcRenderer.on(EVENT_CHANNEL, wrapped);

  return () -> {
    if (active) {
      active = false;
      IpcRenderer.removeListener(EVENT_CHANNEL, wrapped);
    }
  };
}

/** Real preload proof that exposes one named function, never raw IPC. */
class PreloadProof {
  static function main():Void {
    final bridge:RuntimeBridge = {
      schemaVersion: "electron-hx.runtime-bridge@1",
      roundTrip: request -> IpcRenderer.invoke(IPC_CHANNEL, request),
      onEvent: onEvent
    };
    ContextBridge.exposeInMainWorld("electronHxProof", bridge);
  }
}
