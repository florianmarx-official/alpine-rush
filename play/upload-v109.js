const fs = require("fs");
const path = require("path");
const { google } = require("googleapis");
const PACKAGE = "com.alpine.rush";
const AAB = path.join(__dirname, "..", "export", "AlpineRush-1.0.9.aab");

(async () => {
  const auth = new google.auth.GoogleAuth({
    keyFile: path.join(__dirname, "play-service-account.json"),
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const play = google.androidpublisher({ version: "v3", auth });
  const edit = await play.edits.insert({ packageName: PACKAGE, requestBody: {} });
  const editId = edit.data.id;
  const up = await play.edits.bundles.upload({
    packageName: PACKAGE,
    editId,
    media: { mimeType: "application/octet-stream", body: fs.createReadStream(AAB) },
  });
  const vc = String(up.data.versionCode);
  console.log("Uploaded", vc);
  const notes = [{ language: "de-DE", text: "Neue Münzen 1/2/5 und Scheine 10/20/50. Höhere Werte sind seltener." }];
  for (const track of ["internal", "alpha"]) {
    await play.edits.tracks.update({
      packageName: PACKAGE,
      editId,
      track,
      requestBody: {
        track,
        releases: [{ name: "1.0.9 " + track, versionCodes: [vc], status: "completed", releaseNotes: notes }],
      },
    });
    console.log("track", track);
  }
  await play.edits.commit({ packageName: PACKAGE, editId });
  console.log("Committed");
})().catch((e) => {
  console.error(e.message);
  if (e.response) console.error(JSON.stringify(e.response.data, null, 2));
  process.exit(1);
});
