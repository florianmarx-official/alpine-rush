/**
 * Upload native debug symbols + ProGuard mapping for a version code.
 *
 * Usage:
 *   node play/upload-symbols.js
 *   node play/upload-symbols.js --version 3
 */
const fs = require("fs");
const path = require("path");
const { google } = require("googleapis");

const PACKAGE = "com.alpine.rush";
const KEY = path.join(__dirname, "play-service-account.json");
const VERSION = process.argv.includes("--version")
  ? process.argv[process.argv.indexOf("--version") + 1]
  : "3";

const MAPPING_CANDIDATES = [
  path.join(
    __dirname,
    "..",
    "godot",
    "android",
    "build",
    "build",
    "outputs",
    "mapping",
    "standardRelease",
    "mapping.txt"
  ),
  path.join(__dirname, "mapping.txt"),
];
const NATIVE_CANDIDATES = [
  path.join(
    __dirname,
    "..",
    "godot",
    "android",
    "build",
    "build",
    "outputs",
    "native-debug-symbols",
    "standardRelease",
    "native-debug-symbols.zip"
  ),
  path.join(__dirname, "native-debug-symbols.zip"),
];

async function uploadDeobf(play, editId, type, filePath) {
  const res = await play.edits.deobfuscationfiles.upload({
    packageName: PACKAGE,
    editId,
    apkVersionCode: Number(VERSION),
    deobfuscationFileType: type,
    media: { mimeType: "application/octet-stream", body: fs.createReadStream(filePath) },
  });
  console.log("UPLOADED", type, path.basename(filePath), JSON.stringify(res.data || {}));
}

async function main() {
  const mapping = MAPPING_CANDIDATES.find((p) => fs.existsSync(p));
  const nativeZip = NATIVE_CANDIDATES.find((p) => fs.existsSync(p));
  console.log("mapping", mapping || "MISSING");
  console.log("native", nativeZip || "MISSING");
  if (!mapping && !nativeZip) throw new Error("No mapping.txt or native-debug-symbols.zip");

  const auth = new google.auth.GoogleAuth({
    keyFile: KEY,
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const play = google.androidpublisher({ version: "v3", auth });
  const edit = await play.edits.insert({ packageName: PACKAGE, requestBody: {} });
  const editId = edit.data.id;
  console.log("editId", editId);

  if (mapping) await uploadDeobf(play, editId, "proguard", mapping);
  if (nativeZip) await uploadDeobf(play, editId, "nativeCode", nativeZip);

  const committed = await play.edits.commit({ packageName: PACKAGE, editId });
  console.log("COMMITTED", JSON.stringify(committed.data));
}

main().catch((e) => {
  console.error("FAIL", e.message);
  if (e.response && e.response.data) console.error(JSON.stringify(e.response.data, null, 2));
  process.exit(1);
});
