extends RefCounted
class_name OnlineScores

const COLLECTION := "alpine_rush_leaderboard"


static func firebase_anon_sign_in(http: HTTPRequest) -> Dictionary:
	var url := "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=%s" % PlayGamesConfig.FIREBASE_API_KEY
	var err := http.request(url, PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, JSON.stringify({"returnSecureToken": true}))
	if err != OK:
		return {"ok": false, "error": "request_failed"}
	var result: Array = await http.request_completed
	return _parse_auth(result)


static func firebase_refresh(http: HTTPRequest, refresh_token: String) -> Dictionary:
	if refresh_token.is_empty():
		return {"ok": false, "error": "no_refresh"}
	var url := "https://securetoken.googleapis.com/v1/token?key=%s" % PlayGamesConfig.FIREBASE_API_KEY
	var body := "grant_type=refresh_token&refresh_token=%s" % refresh_token.uri_encode()
	var err := http.request(url, PackedStringArray(["Content-Type: application/x-www-form-urlencoded"]), HTTPClient.METHOD_POST, body)
	if err != OK:
		return {"ok": false, "error": "request_failed"}
	var result: Array = await http.request_completed
	var parsed: Variant = JSON.parse_string((result[3] as PackedByteArray).get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "bad_json"}
	var data: Dictionary = parsed
	var token := str(data.get("id_token", data.get("idToken", "")))
	var uid := str(data.get("user_id", data.get("userId", "")))
	var refresh := str(data.get("refresh_token", data.get("refreshToken", refresh_token)))
	if token.is_empty() or uid.is_empty():
		return {"ok": false, "error": str(data.get("error", {}).get("message", "refresh_failed"))}
	return {"ok": true, "id_token": token, "uid": uid, "refresh": refresh}


static func _parse_auth(result: Array) -> Dictionary:
	var parsed: Variant = JSON.parse_string((result[3] as PackedByteArray).get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "bad_json"}
	var data: Dictionary = parsed
	if str(data.get("idToken", "")).is_empty():
		return {"ok": false, "error": str(data.get("error", {}).get("message", "auth_failed"))}
	return {
		"ok": true,
		"id_token": str(data.get("idToken", "")),
		"uid": str(data.get("localId", "")),
		"refresh": str(data.get("refreshToken", "")),
		"name": str(data.get("displayName", "")),
	}


static func firebase_sign_in(http: HTTPRequest, google_id_token: String) -> Dictionary:
	var body := {
		"postBody": "id_token=%s&providerId=google.com" % google_id_token,
		"requestUri": "http://localhost",
		"returnIdpCredential": true,
		"returnSecureToken": true,
	}
	var url := "https://identitytoolkit.googleapis.com/v1/accounts:signInWithIdp?key=%s" % PlayGamesConfig.FIREBASE_API_KEY
	var err := http.request(url, PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, JSON.stringify(body))
	if err != OK:
		return {"ok": false, "error": "request_failed"}
	var result: Array = await http.request_completed
	var response: PackedByteArray = result[3]
	var parsed: Variant = JSON.parse_string(response.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "bad_json"}
	var data: Dictionary = parsed
	if str(data.get("idToken", "")).is_empty():
		return {"ok": false, "error": str(data.get("error", {}).get("message", "auth_failed"))}
	return {
		"ok": true,
		"id_token": str(data.get("idToken", "")),
		"uid": str(data.get("localId", "")),
		"name": str(data.get("displayName", "Spieler")),
	}


static func submit(http: HTTPRequest, firebase_token: String, uid: String, player_name: String, distance: int) -> bool:
	if firebase_token.is_empty() or uid.is_empty() or distance <= 0:
		return false
	var safe_name := player_name.strip_edges()
	if safe_name.is_empty():
		safe_name = "Spieler"
	if safe_name.length() > 24:
		safe_name = safe_name.substr(0, 24)
	var doc := {
		"fields": {
			"displayName": {"stringValue": safe_name},
			"distance": {"integerValue": str(distance)},
			"updatedAt": {"integerValue": str(int(Time.get_unix_time_from_system()))},
		}
	}
	var url := "https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents/%s/global/scores/%s" % [
		PlayGamesConfig.FIREBASE_PROJECT, COLLECTION, uid
	]
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"Authorization: Bearer %s" % firebase_token,
	])
	var err := http.request(url, headers, HTTPClient.METHOD_PATCH, JSON.stringify(doc))
	if err != OK:
		return false
	var result: Array = await http.request_completed
	return int(result[1]) >= 200 and int(result[1]) < 300


static func fetch_top(http: HTTPRequest) -> Array:
	var url := "https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents/%s/global/scores?pageSize=25" % [
		PlayGamesConfig.FIREBASE_PROJECT, COLLECTION
	]
	var err := http.request(url, PackedStringArray(), HTTPClient.METHOD_GET)
	if err != OK:
		return []
	var result: Array = await http.request_completed
	if int(result[1]) < 200 or int(result[1]) >= 300:
		return []
	var parsed: Variant = JSON.parse_string((result[3] as PackedByteArray).get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return []
	var docs: Array = parsed.get("documents", [])
	var rows: Array = []
	for doc in docs:
		if typeof(doc) != TYPE_DICTIONARY:
			continue
		var fields: Dictionary = doc.get("fields", {})
		var name_path := str(doc.get("name", ""))
		var uid := name_path.get_file()
		rows.append({
			"uid": uid,
			"name": str(fields.get("displayName", {}).get("stringValue", "Spieler")),
			"distance": int(str(fields.get("distance", {}).get("integerValue", "0"))),
		})
	rows.sort_custom(func(a, b) -> bool:
		return int(a.get("distance", 0)) > int(b.get("distance", 0))
	)
	if rows.size() > 20:
		rows = rows.slice(0, 20)
	return rows


static func delete_score(http: HTTPRequest, firebase_token: String, uid: String) -> void:
	if firebase_token.is_empty() or uid.is_empty():
		return
	var url := "https://firestore.googleapis.com/v1/projects/%s/databases/(default)/documents/%s/global/scores/%s" % [
		PlayGamesConfig.FIREBASE_PROJECT, COLLECTION, uid
	]
	var headers := PackedStringArray(["Authorization: Bearer %s" % firebase_token])
	http.request(url, headers, HTTPClient.METHOD_DELETE)
	await http.request_completed
