import { app } from "electron";

import { requestSingleInstanceLockProof } from "../../build/runtime/main.mjs";

const lockAcquired = requestSingleInstanceLockProof();
process.stdout.write(`electron-hx-single-instance-lock:${lockAcquired}\n`, () =>
  app.exit(lockAcquired ? 1 : 0),
);
