package electronhx.test.runtime;

import electronhx.utility.ParentPort.ParentPortMessageEventName;
import electronhx.utility.ParentPort.UtilityProcessRuntime;

/** Real utility-worker proof that returns the native message unchanged. */
class WorkerProof {
  static function main():Void {
    final parent = UtilityProcessRuntime.parentPort;
    parent.onMessage(ParentPortMessageEventName.Message, event ->
      parent.postMessage(event.data));
  }
}
