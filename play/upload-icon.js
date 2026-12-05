/**
 * Upload the 512x512 Play Store listing icon for Alpine Rush.
 *
 * Usage:
 *   node play/upload-icon.js
 */
const fs = require("fs");
const path = require("path");
const { google } = require("googleapis");

const PACKAGE_NAME = "com.alpine.rush";
const KEY_FILE = path.join(__dirname, "play-service-account.json");
const ICON = path.join(__dirname, "play_icon_512.png");
const LANGUAGES = ["de-DE"];

async function main() {
  if (!fs.existsSync(ICON)) {
    throw new Error("Missing icon: " + ICON);
  }
  const auth = new google.auth.GoogleAuth({
    keyFile: KEY_FILE,
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const play = google.androidpublisher({ version: "v3", auth });
  const edit = await play.edits.insert({ packageName: PACKAGE_NAME, requestBody: {} });
  const editId = edit.data.id;
  console.log("editId", editId);

  for (const language of LANGUAGES) {
    try {
      await play.edits.images.deleteall({
        packageName: PACKAGE_NAME,
        editId,
        language,
        imageType: "icon",
      });
    } catch (_) {
      /* none yet */
    }
    const res = await play.edits.images.upload({
      packageName: PACKAGE_NAME,
      editId,
      language,
      imageType: "icon",
      media: { mimeType: "image/png", body: fs.createReadStream(ICON) },
    });
    console.log("ICON", language, res.data.image && res.data.image.url);
  }

  const committed = await play.edits.commit({ packageName: PACKAGE_NAME, editId });
  console.log("Committed:", JSON.stringify(committed.data));
  console.log("SUCCESS: Store listing icon uploaded.");
}

main().catch((e) => {
  const data = e.response && e.response.data ? JSON.stringify(e.response.data, null, 2) : "";
  console.error("FAIL", e.message, data);
  process.exit(1);
});
