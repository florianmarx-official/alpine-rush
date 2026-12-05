/**
 * Create Play Games leaderboard + achievements for Alpine Rush.
 * Needs a Play Games application ID (numeric). Pass --app=ID
 * or set PLAY_GAMES_APP_ID.
 */
const fs = require("fs");
const path = require("path");
const { google } = require("googleapis");

const KEY = path.join(__dirname, "play-service-account.json");
const PACKAGE = "com.alpine.rush";
const APP_ID =
  (process.argv.find((a) => a.startsWith("--app=")) || "").split("=")[1] ||
  process.env.PLAY_GAMES_APP_ID ||
  "53786491331";

function loc(de, en) {
  return {
    kind: "gamesConfiguration#localizedStringBundle",
    translations: [
      { kind: "gamesConfiguration#localizedString", locale: "en-US", value: en || de },
    ],
  };
}

async function main() {
  const auth = new google.auth.GoogleAuth({
    keyFile: KEY,
    scopes: [
      "https://www.googleapis.com/auth/androidpublisher",
      "https://www.googleapis.com/auth/androidpublisher",
    ],
  });
  const client = await auth.getClient();
  const gc = google.gamesConfiguration({ version: "v1configuration", auth: client });

  const probeIds = [APP_ID, "938352188782", "249082079951"].filter(Boolean);
  for (const id of [...new Set(probeIds)]) {
    try {
      const boards = await gc.leaderboardConfigurations.list({ applicationId: id, maxResults: 50 });
      console.log("APP", id, "leaderboards", (boards.data.items || []).length);
      if (!APP_ID) {
        console.log("Use --app=" + id + " if this is Alpine Rush");
      }
    } catch (e) {
      const msg = e.response && e.response.data ? JSON.stringify(e.response.data).slice(0, 240) : e.message;
      console.log("APP", id, "FAIL", msg);
    }
  }

  if (!APP_ID) {
    console.log("\nNo Alpine Rush Play Games project id yet.");
    console.log("Play Console → Alpine Rush → Wachstum → Play Games-Dienste → Spiel erstellen");
    console.log("Dann: node play/setup-play-games.js --app=PROJECT_NUMBER");
    return;
  }

  const existingBoards = await gc.leaderboardConfigurations.list({ applicationId: APP_ID, maxResults: 50 });
  let boardId = null;
  for (const it of existingBoards.data.items || []) {
    const name = it.draft?.name?.translations?.[0]?.value || it.published?.name?.translations?.[0]?.value || "";
    console.log("board", it.id, name);
    if (name.toLowerCase().includes("distanz") || name.toLowerCase().includes("distance")) boardId = it.id;
  }
  if (!boardId) {
    const created = await gc.leaderboardConfigurations.insert({
      applicationId: APP_ID,
      requestBody: {
        kind: "gamesConfiguration#leaderboardConfiguration",
        scoreOrder: "LARGER_IS_BETTER",
        draft: {
          kind: "gamesConfiguration#leaderboardConfigurationDetail",
          name: loc("Distanz", "Distance"),
          scoreFormat: { numberFormatType: "NUMERIC" },
        },
      },
    });
    boardId = created.data.id;
    console.log("CREATED board", boardId);
  }

  const ACH = [
    ["first_ride", "Erste Abfahrt", "First Ride", "Beende deinen ersten Run.", "Finish your first run.", 5],
    ["coins_50", "Münzsammler", "Coin Collector", "50 Münzen in einem Run.", "Collect 50 coins in one run.", 10],
    ["coins_200", "Schatzjäger", "Treasure Hunter", "200 Münzen in einem Run.", "Collect 200 coins in one run.", 20],
    ["distance_100", "100 Meter", "100 Meters", "Fahre 100 m.", "Ride 100 m.", 5],
    ["distance_500", "500 Meter", "500 Meters", "Fahre 500 m.", "Ride 500 m.", 15],
    ["distance_1000", "Kilometer-Rush", "Kilometer Rush", "Fahre 1000 m.", "Ride 1000 m.", 25],
    ["first_magnet", "Magnetisch", "Magnetic", "Sammle einen Magneten.", "Pick up a magnet.", 5],
    ["first_boost", "Speed!", "Speed!", "Nutze einen Boost.", "Use a boost.", 5],
    ["slide_10", "Duckmeister", "Slide Master", "Ducke dich 10-mal in einem Run.", "Slide 10 times in one run.", 10],
    ["buy_skin", "Neuer Look", "New Look", "Kaufe ein Skin.", "Buy a skin.", 10],
  ];
  const existingAch = await gc.achievementConfigurations.list({ applicationId: APP_ID, maxResults: 200 });
  const byName = new Map();
  for (const it of existingAch.data.items || []) {
    const n = it.draft?.name?.translations?.[0]?.value || it.published?.name?.translations?.[0]?.value || "";
    byName.set(n, it.id);
  }
  const achIds = {};
  for (const [key, de, en, dde, den, pts] of ACH) {
    if (byName.has(de) || byName.has(en)) {
      achIds[key] = byName.get(de) || byName.get(en);
      continue;
    }
    const created = await gc.achievementConfigurations.insert({
      applicationId: APP_ID,
      requestBody: {
        achievementType: "STANDARD",
        initialState: "REVEALED",
        draft: { name: loc(de, en), description: loc(dde, den), pointValue: pts },
      },
    });
    achIds[key] = created.data.id;
    console.log("CREATED ach", de, created.data.id);
  }

  const ids = { applicationId: APP_ID, package: PACKAGE, leaderboard: boardId, achievements: achIds };
  fs.writeFileSync(path.join(__dirname, "pgs-ids.json"), JSON.stringify(ids, null, 2));
  console.log(JSON.stringify(ids, null, 2));
}

main().catch((e) => {
  console.error(e.message);
  if (e.response && e.response.data) console.error(JSON.stringify(e.response.data, null, 2));
  process.exit(1);
});
