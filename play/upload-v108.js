const fs = require("fs");
const path = require("path");
const { google } = require("googleapis");

const PACKAGE = "com.alpine.rush";
const KEY = path.join(__dirname, "play-service-account.json");
const AAB = path.join(__dirname, "..", "export", "AlpineRush-1.0.8.aab");

async function main() {
  if (!fs.existsSync(AAB)) throw new Error("missing " + AAB);
  const auth = new google.auth.GoogleAuth({
    keyFile: KEY,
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
  console.log("Uploaded bundle", vc);
  const notes = [
    {
      language: "de-DE",
      text:
        "Alpine Rush 1.0.8 – Highscore mit eigenem Namen, Online-Rangliste der anderen Spieler, neuer Highscore-Screen. Shop entfernt.",
    },
  ];
  for (const track of ["internal", "alpha"]) {
    await play.edits.tracks.update({
      packageName: PACKAGE,
      editId,
      track,
      requestBody: {
        track,
        releases: [
          {
            name: "1.0.8 " + track,
            versionCodes: [vc],
            status: "completed",
            releaseNotes: notes,
          },
        ],
      },
    });
    console.log("track", track, "completed");
  }
  const committed = await play.edits.commit({ packageName: PACKAGE, editId });
  console.log("Committed", JSON.stringify(committed.data));
}

main().catch((e) => {
  console.error(e.message);
  if (e.response && e.response.data) console.error(JSON.stringify(e.response.data, null, 2));
  process.exit(1);
});
