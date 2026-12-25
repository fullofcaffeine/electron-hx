import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFile } from "node:fs/promises";

function commandOutput(command, args = []) {
  return execFileSync(command, args, { encoding: "utf8" }).trim();
}

const packageJson = JSON.parse(
  await readFile(new URL("../package.json", import.meta.url), "utf8"),
);
const lixPackage = JSON.parse(
  await readFile(
    new URL("../node_modules/lix/package.json", import.meta.url),
    "utf8",
  ),
);
const electronPackage = JSON.parse(
  await readFile(
    new URL("../node_modules/electron/package.json", import.meta.url),
    "utf8",
  ),
);
const genesDescriptor = await readFile(
  new URL("../haxe_libraries/genes-ts.hxml", import.meta.url),
  "utf8",
);

assert.equal(process.version, "v22.22.0");
assert.equal(packageJson.packageManager, "pnpm@10.13.1");
assert.equal(commandOutput("pnpm", ["--version"]), "10.13.1");
assert.equal(commandOutput("haxe", ["--version"]), "4.3.7");
assert.equal(lixPackage.version, "15.12.4");
assert.equal(commandOutput("lix", ["--version"]), "15.12.2");
assert.equal(commandOutput("tsc", ["--version"]), "Version 5.5.4");
assert.equal(commandOutput("esbuild", ["--version"]), "0.28.2");
assert.equal(electronPackage.version, "43.10.1");
assert.equal(
  commandOutput("electron", ["--version"]).split("\n").at(-1),
  "v43.10.1",
);
assert.match(genesDescriptor, /c9a406bd4c9308fcb806c5033b40ffb3951d3624/);
assert.match(genesDescriptor, /-D genes-ts=1\.39\.0/);

process.stdout.write(
  "Pinned Node, Haxe, Genes, TypeScript, and Electron passed.\n",
);
