/**
 * Complete Alpine Rush Play store listing + data safety via Publisher API.
 *
 * Usage: node play/setup-store.js
 */
const fs = require("fs");
const path = require("path");
const { google } = require("googleapis");

const PACKAGE = "com.alpine.rush";
const KEY = path.join(__dirname, "play-service-account.json");
const PRIVACY = "https://lumina-sudoku-80585.web.app/alpine-rush";
const EMAIL = "florianmarx75@gmail.com";
const TITLE = "Alpine Rush";
const SHORT_DE = "Snowboard-Runner: 3 Spuren, Schanzen, Wetter und Highscore";
const FULL_DE =
  "Alpine Rush ist ein 3D-Endless-Runner auf dem Snowboard. Fahre den verschneiten Berg hinunter, wechsle die Spur, spring über Schanzen und sammle Münzen.\n\n" +
  "Funktionen:\n" +
  "• Drei Spuren – wischen zum Ausweichen\n" +
  "• Sprungschanzen und Ducken\n" +
  "• Wechselndes Wetter: Sonne, Schnee, Regen\n" +
  "• Münzen, Booster und Schilde\n" +
  "• Shop mit Skins\n" +
  "• Missionen und Highscore\n" +
  "• Optional Google Play Games auf Android\n\n" +
  "Kostenlos, ohne Werbung.\n\n" +
  "Datenschutzerklärung: " +
  PRIVACY +
  "\nKontakt: " +
  EMAIL;

const ICON = path.join(__dirname, "play_icon_512.png");
const FEATURE = path.join(__dirname, "feature_graphic_1024x500.jpg");
const SHOTS_DIR = path.join(__dirname, "screenshots", "phone-jpg");
const TEMPLATE = path.join(__dirname, "data_safety_template.csv");
const OUT_CSV = path.join(__dirname, "data_safety_filled.csv");

function parseCSV(text) {
  const rows = [];
  let row = [];
  let field = "";
  let inQ = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    const n = text[i + 1];
    if (inQ) {
      if (c === '"' && n === '"') {
        field += '"';
        i++;
      } else if (c === '"') inQ = false;
      else field += c;
    } else {
      if (c === '"') inQ = true;
      else if (c === ",") {
        row.push(field);
        field = "";
      } else if (c === "\n") {
        row.push(field);
        rows.push(row);
        row = [];
        field = "";
      } else if (c !== "\r") field += c;
    }
  }
  if (field.length || row.length) {
    row.push(field);
    rows.push(row);
  }
  return rows;
}

function toCSV(rows) {
  return rows
    .map((r) =>
      r
        .map((cell) => {
          const s = cell == null ? "" : String(cell);
          if (/[",\n\r]/.test(s)) return `"${s.replace(/"/g, '""')}"`;
          return s;
        })
        .join(",")
    )
    .join("\n");
}

function fillDataSafety() {
  const rows = parseCSV(fs.readFileSync(TEMPLATE, "utf8"));
  for (const r of rows) while (r.length < 5) r.push("");
  const index = new Map();
  for (let i = 1; i < rows.length; i++) {
    index.set(`${rows[i][0] || ""}\t${rows[i][1] || ""}`, i);
    rows[i][2] = "";
  }
  function set(q, r, val) {
    const k = `${q}\t${r || ""}`;
    if (!index.has(k)) {
      rows.push([q, r || "", val, "", ""]);
      index.set(k, rows.length - 1);
      return;
    }
    rows[index.get(k)][2] = val;
  }

  // Local-only game: no personal data leaves the device.
  // When this is FALSE, Play rejects any other answered fields.
  set("PSL_DATA_COLLECTION_COLLECTS_PERSONAL_DATA", "", "FALSE");

  const csv = toCSV(rows);
  fs.writeFileSync(OUT_CSV, csv, "utf8");
  return csv;
}

async function uploadImage(play, editId, language, imageType, filePath, mimeType) {
  try {
    await play.edits.images.deleteall({
      packageName: PACKAGE,
      editId,
      language,
      imageType,
    });
  } catch (_) {}
  const res = await play.edits.images.upload({
    packageName: PACKAGE,
    editId,
    language,
    imageType,
    media: { mimeType, body: fs.createReadStream(filePath) },
  });
  console.log("IMG", language, imageType, path.basename(filePath), res.data.image && res.data.image.id);
}

async function main() {
  const auth = new google.auth.GoogleAuth({
    keyFile: KEY,
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const client = await auth.getClient();
  const play = google.androidpublisher({ version: "v3", auth: client });

  const csv = fillDataSafety();
  try {
    const res = await play.applications.dataSafety({
      packageName: PACKAGE,
      requestBody: { safetyLabels: csv },
    });
    console.log("DATA_SAFETY OK", JSON.stringify(res.data));
  } catch (e) {
    console.error("DATA_SAFETY FAIL", e.message);
    if (e.response) console.error(JSON.stringify(e.response.data, null, 2));
  }

  const extraPaths = [
    `/androidpublisher/v3/applications/${PACKAGE}`,
    `/androidpublisher/v3/applications/${PACKAGE}/privacyPolicy`,
    `/androidpublisher/v3/applications/${PACKAGE}/policy`,
    `/androidpublisher/v3/applications/${PACKAGE}/appContent`,
    `/androidpublisher/v3/applications/${PACKAGE}/ads`,
    `/androidpublisher/v3/applications/${PACKAGE}/targetAudience`,
    `/androidpublisher/v3/applications/${PACKAGE}/governmentApps`,
    `/androidpublisher/v3/applications/${PACKAGE}/financialFeatures`,
    `/androidpublisher/v3/applications/${PACKAGE}/health`,
    `/androidpublisher/v3/applications/${PACKAGE}/appAccess`,
    `/androidpublisher/v3/applications/${PACKAGE}/contentRating`,
    `/androidpublisher/v3/applications/${PACKAGE}/category`,
  ];
  for (const p of extraPaths) {
    try {
      const res = await client.request({
        url: "https://androidpublisher.googleapis.com" + p,
        method: "GET",
      });
      console.log("PROBE GET", p, JSON.stringify(res.data).slice(0, 400));
    } catch (e) {
      const status = e.response && e.response.status;
      const data = e.response && e.response.data;
      console.log("PROBE GET", p, status || e.message, data ? JSON.stringify(data).slice(0, 200) : "");
    }
  }

  const edit = await play.edits.insert({ packageName: PACKAGE, requestBody: {} });
  const editId = edit.data.id;
  console.log("editId", editId);

  await play.edits.details.update({
    packageName: PACKAGE,
    editId,
    requestBody: {
      defaultLanguage: "de-DE",
      contactEmail: EMAIL,
      contactWebsite: PRIVACY,
    },
  });
  console.log("DETAILS OK");

  await play.edits.listings.update({
    packageName: PACKAGE,
    editId,
    language: "de-DE",
    requestBody: {
      language: "de-DE",
      title: TITLE,
      shortDescription: SHORT_DE,
      fullDescription: FULL_DE,
    },
  });
  console.log("LISTING DE OK shortLen=", SHORT_DE.length, "fullLen=", FULL_DE.length);

  await uploadImage(play, editId, "de-DE", "icon", ICON, "image/png");
  await uploadImage(play, editId, "de-DE", "featureGraphic", FEATURE, "image/jpeg");

  const shots = fs
    .readdirSync(SHOTS_DIR)
    .filter((f) => /\.jpe?g$/i.test(f))
    .sort()
    .map((f) => path.join(SHOTS_DIR, f));
  if (shots.length < 2) throw new Error("Need at least 2 phone screenshots in " + SHOTS_DIR);
  try {
    await play.edits.images.deleteall({
      packageName: PACKAGE,
      editId,
      language: "de-DE",
      imageType: "phoneScreenshots",
    });
  } catch (_) {}
  for (const shot of shots) {
    await play.edits.images.upload({
      packageName: PACKAGE,
      editId,
      language: "de-DE",
      imageType: "phoneScreenshots",
      media: { mimeType: "image/jpeg", body: fs.createReadStream(shot) },
    });
    console.log("SHOT", path.basename(shot));
  }

  const committed = await play.edits.commit({ packageName: PACKAGE, editId });
  console.log("COMMITTED", JSON.stringify(committed.data));
}

main().catch((e) => {
  console.error("FAIL", e.message);
  if (e.response) console.error(JSON.stringify(e.response.data, null, 2));
  process.exit(1);
});
