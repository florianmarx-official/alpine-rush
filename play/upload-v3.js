/**
 * Upload Alpine Rush 1.0.2 (versionCode 3) plus mapping + native symbols.
 */
const fs = require("fs");
const path = require("path");
const { google } = require("googleapis");

const PACKAGE = "com.alpine.rush";
const KEY = path.join(__dirname, "play-service-account.json");
const AAB = path.join(__dirname, "..", "export", "AlpineRush-1.0.2.aab");
const MAPPING = path.join(__dirname, "mapping.txt");
const NATIVE = path.join(__dirname, "native-debug-symbols.zip");

async function main() {
  if (!fs.existsSync(AAB)) throw new Error("missing " + AAB);
  const auth = new google.auth.GoogleAuth({
    keyFile: KEY,
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const play = google.androidpublisher({ version: "v3", auth });
  const edit = await play.edits.insert({ packageName: PACKAGE, requestBody: {} });
  const editId = edit.data.id;
  console.log("editId", editId);

  const up = await play.edits.bundles.upload({
    packageName: PACKAGE,
    editId,
    media: { mimeType: "application/octet-stream", body: fs.createReadStream(AAB) },
  });
  const vc = String(up.data.versionCode);
  console.log("Uploaded bundle", vc);

  if (fs.existsSync(MAPPING)) {
    const r = await play.edits.deobfuscationfiles.upload({
      packageName: PACKAGE,
      editId,
      apkVersionCode: Number(vc),
      deobfuscationFileType: "proguard",
      media: { mimeType: "application/octet-stream", body: fs.createReadStream(MAPPING) },
    });
    console.log("MAPPING", JSON.stringify(r.data || {}));
  }
  if (fs.existsSync(NATIVE)) {
    const r = await play.edits.deobfuscationfiles.upload({
      packageName: PACKAGE,
      editId,
      apkVersionCode: Number(vc),
      deobfuscationFileType: "nativeCode",
      media: { mimeType: "application/octet-stream", body: fs.createReadStream(NATIVE) },
    });
    console.log("NATIVE", JSON.stringify(r.data || {}));
  }

  const notes = [
    {
      language: "de-DE",
      text: "Alpine Rush 1.0.2 – Mapping- und Native-Debug-Symbole für Absturzanalyse. Neues App-Icon.",
    },
  ];
  await play.edits.tracks.update({
    packageName: PACKAGE,
    editId,
    track: "alpha",
    requestBody: {
      track: "alpha",
      releases: [{ name: "1.0.2 closed", versionCodes: [vc], status: "draft", releaseNotes: notes }],
    },
  });
  console.log("alpha draft OK");

  const committed = await play.edits.commit({ packageName: PACKAGE, editId });
  console.log("COMMITTED", JSON.stringify(committed.data));
}

main().catch((e) => {
  console.error("FAIL", e.message);
  if (e.response && e.response.data) console.error(JSON.stringify(e.response.data, null, 2));
  process.exit(1);
});
