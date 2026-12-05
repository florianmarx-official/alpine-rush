const fs = require("fs");
const path = require("path");
const { google } = require("googleapis");

const PACKAGE = "com.alpine.rush";
const KEY = path.join(__dirname, "play-service-account.json");
const TEMPLATE = path.join(__dirname, "data_safety_template.csv");
const OUT = path.join(__dirname, "data_safety_filled.csv");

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

async function main() {
  const rows = parseCSV(fs.readFileSync(TEMPLATE, "utf8"));
  for (const r of rows) while (r.length < 5) r.push("");
  const index = new Map();
  for (let i = 1; i < rows.length; i++) {
    index.set(`${rows[i][0] || ""}\t${rows[i][1] || ""}`, i);
    rows[i][2] = "";
  }
  function set(q, r, val) {
    const key = `${q}\t${r || ""}`;
    if (!index.has(key)) {
      rows.push([q, r || "", val, "", ""]);
      index.set(key, rows.length - 1);
      return;
    }
    rows[index.get(key)][2] = val;
  }
  set("PSL_DATA_COLLECTION_COLLECTS_PERSONAL_DATA", "", "TRUE");
  set("PSL_DATA_COLLECTION_ENCRYPTED_IN_TRANSIT", "", "TRUE");
  set("PSL_DATA_COLLECTION_USER_REQUEST_DELETE", "", "TRUE");
  set("PSL_SUPPORTED_ACCOUNT_CREATION_METHODS", "PSL_ACM_OAUTH", "TRUE");
  set("PSL_SUPPORTED_ACCOUNT_CREATION_METHODS", "PSL_ACM_NONE", "");
  set("PSL_ACCOUNT_DELETION_URL", "", "https://lumina-sudoku-80585.web.app/alpine-rush");
  set("PSL_SUPPORT_DATA_DELETION_BY_USER", "DATA_DELETION_YES", "TRUE");
  set("PSL_DATA_DELETION_URL", "", "https://lumina-sudoku-80585.web.app/alpine-rush");
  set("PSL_DATA_TYPES_PERSONAL", "PSL_NAME", "TRUE");
  set("PSL_DATA_TYPES_APP_ACTIVITY", "PSL_OTHER_APP_ACTIVITY", "TRUE");
  function fillType(type, optional) {
    set(`PSL_DATA_USAGE_RESPONSES:${type}:PSL_DATA_USAGE_COLLECTION_AND_SHARING`, "PSL_DATA_USAGE_ONLY_COLLECTED", "TRUE");
    set(`PSL_DATA_USAGE_RESPONSES:${type}:PSL_DATA_USAGE_EPHEMERAL`, "", "FALSE");
    set(`PSL_DATA_USAGE_RESPONSES:${type}:DATA_USAGE_USER_CONTROL`, "PSL_DATA_USAGE_USER_CONTROL_OPTIONAL", optional ? "TRUE" : "");
    set(`PSL_DATA_USAGE_RESPONSES:${type}:DATA_USAGE_USER_CONTROL`, "PSL_DATA_USAGE_USER_CONTROL_REQUIRED", optional ? "" : "TRUE");
    set(`PSL_DATA_USAGE_RESPONSES:${type}:DATA_USAGE_COLLECTION_PURPOSE`, "PSL_APP_FUNCTIONALITY", "TRUE");
  }
  fillType("PSL_NAME", true);
  fillType("PSL_OTHER_APP_ACTIVITY", true);
  const csv = toCSV(rows);
  fs.writeFileSync(OUT, csv, "utf8");
  console.log("wrote", OUT, "bytes", csv.length);

  const auth = new google.auth.GoogleAuth({
    keyFile: KEY,
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const play = google.androidpublisher({ version: "v3", auth });
  const res = await play.applications.dataSafety({
    packageName: PACKAGE,
    requestBody: { safetyLabels: csv },
  });
  console.log("DATA_SAFETY OK", JSON.stringify(res.data || {}));

  const edit = await play.edits.insert({ packageName: PACKAGE, requestBody: {} });
  const listing = await play.edits.listings.get({
    packageName: PACKAGE,
    editId: edit.data.id,
    language: "de-DE",
  });
  const details = await play.edits.details.get({
    packageName: PACKAGE,
    editId: edit.data.id,
  });
  console.log("LISTING", listing.data.title, listing.data.shortDescription);
  console.log("DETAILS", JSON.stringify(details.data));
  for (const t of ["icon", "featureGraphic", "phoneScreenshots"]) {
    const imgs = await play.edits.images.list({
      packageName: PACKAGE,
      editId: edit.data.id,
      language: "de-DE",
      imageType: t,
    });
    console.log("IMGS", t, (imgs.data.images || []).length);
  }
  await play.edits.delete({ packageName: PACKAGE, editId: edit.data.id });
}

main().catch((e) => {
  console.error("FAIL", e.message);
  if (e.response && e.response.data) console.error(JSON.stringify(e.response.data, null, 2));
  process.exit(1);
});
