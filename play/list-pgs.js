const { google } = require("googleapis");

(async () => {
  const auth = new google.auth.GoogleAuth({
    keyFile: "play-service-account.json",
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const client = await auth.getClient();
  const gc = google.gamesConfiguration({ version: "v1configuration", auth: client });
  const APP = "53786491331";
  const ach = await gc.achievementConfigurations.list({
    applicationId: APP,
    maxResults: 50,
  });
  for (const it of ach.data.items || []) {
    const d = it.draft || {};
    const p = it.published || {};
    console.log(
      JSON.stringify({
        id: it.id,
        name: d.name && d.name.translations,
        desc: d.description && d.description.translations,
        pts: d.pointValue,
        icon: d.iconUrl || null,
        pubIcon: p.iconUrl || null,
      })
    );
  }
  const boards = await gc.leaderboardConfigurations.list({
    applicationId: APP,
    maxResults: 20,
  });
  for (const it of boards.data.items || []) {
    const d = it.draft || {};
    console.log(
      "BOARD",
      it.id,
      JSON.stringify(d.name && d.name.translations),
      d.iconUrl || null
    );
  }
})().catch((e) => {
  console.error(e.message);
  if (e.response) console.error(JSON.stringify(e.response.data, null, 2));
  process.exit(1);
});
