/**
 * Put the current Alpine Rush AAB on the closed testing track (alpha)
 * and complete the release so it can go to Google review.
 *
 * Usage:
 *   node play/upload-closed.js
 *   node play/upload-closed.js --status
 */
const fs = require("fs");
const path = require("path");
const { google } = require("googleapis");

const PACKAGE_NAME = "com.alpine.rush";
const TRACK = "alpha";
const KEY_FILE = path.join(__dirname, "play-service-account.json");
const AAB_CANDIDATES = [
  path.join(__dirname, "..", "export", "AlpineRush-1.0.1.aab"),
  path.join(__dirname, "..", "export", "AlpineRush-1.0.0.aab"),
];

async function main() {
  const statusOnly = process.argv.includes("--status");
  const auth = new google.auth.GoogleAuth({
    keyFile: KEY_FILE,
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const play = google.androidpublisher({ version: "v3", auth });
  const edit = await play.edits.insert({ packageName: PACKAGE_NAME, requestBody: {} });
  const editId = edit.data.id;
  console.log("editId", editId);

  if (statusOnly) {
    const tracks = await play.edits.tracks.list({ packageName: PACKAGE_NAME, editId });
    console.log(JSON.stringify(tracks.data, null, 2));
    await play.edits.delete({ packageName: PACKAGE_NAME, editId });
    return;
  }

  let versionCode = "2";
  const aab = AAB_CANDIDATES.find((p) => fs.existsSync(p));
  if (aab && process.argv.includes("--reupload")) {
    console.log("Uploading", aab);
    const up = await play.edits.bundles.upload({
      packageName: PACKAGE_NAME,
      editId,
      media: { mimeType: "application/octet-stream", body: fs.createReadStream(aab) },
    });
    versionCode = String(up.data.versionCode);
  }
  console.log("versionCode", versionCode);

  const releaseNotes = [
    {
      language: "de-DE",
      text:
        "Alpine Rush 1.0.1 – geschlossener Test.\n" +
        "3-Spur-Snowboard-Runner mit Schanzen, Wetter, Shop, Missionen, Highscore und neuem App-Icon.",
    },
  ];

  await play.edits.tracks.update({
    packageName: PACKAGE_NAME,
    editId,
    track: TRACK,
    requestBody: {
      track: TRACK,
      releases: [
        {
          name: "1.0.1 closed",
          versionCodes: [versionCode],
          status: "draft",
          releaseNotes,
        },
      ],
    },
  });
  console.log("Track alpha (closed) updated");

  const committed = await play.edits.commit({
    packageName: PACKAGE_NAME,
    editId,
  });
  console.log("Committed", JSON.stringify(committed.data));
  console.log("SUCCESS: Closed test release created and sent for review.");
}

main().catch((e) => {
  console.error("FAIL", e.message);
  if (e.response && e.response.data) console.error(JSON.stringify(e.response.data, null, 2));
  process.exit(1);
});
