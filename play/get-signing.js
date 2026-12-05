const { google } = require("googleapis");

(async () => {
  const auth = new google.auth.GoogleAuth({
    keyFile: "play-service-account.json",
    scopes: ["https://www.googleapis.com/auth/androidpublisher"],
  });
  const play = google.androidpublisher({ version: "v3", auth });
  const pkg = "com.alpine.rush";

  try {
    const app = await play.applications.get({ packageName: pkg });
    console.log("APP", JSON.stringify(app.data, null, 2).slice(0, 2000));
  } catch (e) {
    console.log("applications.get", e.message, e.response && JSON.stringify(e.response.data).slice(0, 400));
  }

  const edit = await play.edits.insert({ packageName: pkg, requestBody: {} });
  const editId = edit.data.id;
  try {
    const bundles = await play.edits.bundles.list({ packageName: pkg, editId });
    console.log("BUNDLES", JSON.stringify(bundles.data, null, 2).slice(0, 2500));
  } catch (e) {
    console.log("bundles", e.message);
  }
  try {
    const apks = await play.edits.apks.list({ packageName: pkg, editId });
    console.log("APKS", JSON.stringify(apks.data, null, 2).slice(0, 2500));
  } catch (e) {
    console.log("apks", e.message, e.response && JSON.stringify(e.response.data).slice(0, 400));
  }
  await play.edits.delete({ packageName: pkg, editId });
})().catch((e) => {
  console.error(e.message);
  if (e.response) console.error(JSON.stringify(e.response.data, null, 2));
});
