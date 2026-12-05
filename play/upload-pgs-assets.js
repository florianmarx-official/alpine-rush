/**
 * Convert Imagine icons to 512x512 PNG and upload them to Play Games.
 * Also writes game description + feature graphic for the Console properties.
 */
const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");
const { google } = require("googleapis");

const ROOT = __dirname;
const OUT = path.join(ROOT, "pgs-icons");
const IMAGES =
  "../art/source-images";

const ACH = [
  ["first_ride", "CgkIw_Oyr8gBEAIQAQ", "17.jpg"],
  ["coins_50", "CgkIw_Oyr8gBEAIQAg", "20.jpg"],
  ["distance_100", "CgkIw_Oyr8gBEAIQAw", "23.jpg"],
  ["distance_500", "CgkIw_Oyr8gBEAIQBA", "18.jpg"],
  ["distance_1000", "CgkIw_Oyr8gBEAIQBQ", "26.jpg"],
  ["first_magnet", "CgkIw_Oyr8gBEAIQBg", "25.jpg"],
  ["first_boost", "CgkIw_Oyr8gBEAIQBw", "24.jpg"],
  ["slide_10", "CgkIw_Oyr8gBEAIQCA", "27.jpg"],
  ["buy_skin", "CgkIw_Oyr8gBEAIQCQ", "19.jpg"],
  ["coins_200", "CgkIw_Oyr8gBEAIQCg", "21.jpg"],
];
const BOARD = ["distance", "CgkIw_Oyr8gBEAIQAA", "28.jpg"];

const DESC =
  "Alpine Rush is a 3D snowboard endless runner. Race down snowy mountain lanes, dodge obstacles, collect coins, grab magnets and boosts, and chase your best distance.";

fs.mkdirSync(OUT, { recursive: true });
fs.writeFileSync(path.join(OUT, "DESCRIPTION-en-US.txt"), DESC + "\n");

function convert(src, dest, w, h) {
  execFileSync(
    "python",
    [
      "-c",
      [
        "from PIL import Image",
        "import sys",
        "im = Image.open(sys.argv[1]).convert('RGB')",
        "w,h=int(sys.argv[3]),int(sys.argv[4])",
        "im = im.resize((w,h), Image.Resampling.LANCZOS)",
        "im.save(sys.argv[2], 'PNG', optimize=True)",
      ].join("; "),
      src,
      dest,
      String(w),
      String(h),
    ],
    { stdio: "inherit" }
  );
}

for (const [key, , file] of ACH.concat([BOARD])) {
  const src = path.join(IMAGES, file);
  const dest = path.join(OUT, key + ".png");
  if (!fs.existsSync(src)) throw new Error("missing " + src);
  convert(src, dest, 512, 512);
  console.log("PNG", dest, fs.statSync(dest).size);
}

const featureSrc = path.join(IMAGES, "22.jpg");
const featureDest = path.join(OUT, "feature_graphic_1024x500.png");
convert(featureSrc, featureDest, 1024, 500);
console.log("FEATURE", featureDest, fs.statSync(featureDest).size);

async function uploadImage(client, resourceId, imageType, filePath) {
  const token = await client.getAccessToken();
  const access = token.token || token;
  const body = fs.readFileSync(filePath);
  const urls = [
    `https://www.googleapis.com/upload/games/v1configuration/images/${encodeURIComponent(resourceId)}/${imageType}?uploadType=media`,
    `https://gamesconfiguration.googleapis.com/upload/games/v1configuration/images/${encodeURIComponent(resourceId)}/${imageType}?uploadType=media`,
  ];
  let last = null;
  for (const url of urls) {
    const res = await fetch(url, {
      method: "POST",
      headers: {
        Authorization: "Bearer " + access,
        "Content-Type": "image/png",
        "Content-Length": String(body.length),
      },
      body,
    });
    const text = await res.text();
    last = { url, status: res.status, text: text.slice(0, 400) };
    if (res.ok) return JSON.parse(text);
  }
  throw new Error(JSON.stringify(last));
}

async function main() {
  const auth = new google.auth.GoogleAuth({
    keyFile: path.join(ROOT, "play-service-account.json"),
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const client = await auth.getClient();

  for (const [key, id] of ACH) {
    const file = path.join(OUT, key + ".png");
    try {
      const out = await uploadImage(client, id, "ACHIEVEMENT_ICON", file);
      console.log("UPLOADED ach", key, id, out.url || out);
    } catch (e) {
      console.log("FAIL ach", key, e.message);
    }
  }
  try {
    const out = await uploadImage(
      client,
      BOARD[1],
      "LEADERBOARD_ICON",
      path.join(OUT, BOARD[0] + ".png")
    );
    console.log("UPLOADED board", out.url || out);
  } catch (e) {
    console.log("FAIL board", e.message);
  }

  const gc = google.gamesConfiguration({ version: "v1configuration", auth: client });
  const ach = await gc.achievementConfigurations.list({
    applicationId: "53786491331",
    maxResults: 50,
  });
  for (const it of ach.data.items || []) {
    console.log(
      "AFTER",
      it.id,
      (it.draft && it.draft.iconUrl) || (it.published && it.published.iconUrl) || "NOICON"
    );
  }
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
