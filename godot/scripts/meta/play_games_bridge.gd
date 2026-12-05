extends Node
class_name PlayGamesBridge

signal signed_in_changed(is_signed_in: bool)
signal score_submitted(ok: bool)
signal leaderboard_loaded(entries: Array)

var is_signed_in: bool = false
var player_name: String = ""
var player_uid: String = ""
var last_error: String = ""
var last_remote_score: int = 0
var online_rows: Array = []

var _plugin: Object = null
var _http: HTTPRequest
var _firebase_token: String = ""


func _ready() -> void:
	_http = HTTPRequest.new()
	add_child(_http)
	_plugin = _find_plugin()
	if _plugin:
		_connect_plugin()
		if _plugin.has_method("isSignedIn") and _plugin.isSignedIn():
			_finish_google_login()
	await ensure_online()


func is_available() -> bool:
	return _plugin != null


func sign_in() -> void:
	if _plugin == null:
		last_error = "Google-Login nur in der Android-App"
		signed_in_changed.emit(false)
		return
	if _plugin.has_method("signIn"):
		_plugin.signIn()
	elif _plugin.has_method("sign_in"):
		_plugin.sign_in(true)


func sign_out() -> void:
	if _plugin and _plugin.has_method("signOut"):
		_plugin.signOut()
	is_signed_in = false
	player_name = ""
	player_uid = ""
	_firebase_token = ""
	AppState.store.online_opt_in = false
	AppState.store.google_uid = ""
	AppState.store.google_name = ""
	AppState.store.save_to_disk()
	signed_in_changed.emit(false)


func ensure_online() -> bool:
	if not _firebase_token.is_empty() and not player_uid.is_empty():
		player_name = AppState.store.player_label()
		return true
	if not AppState.store.firebase_refresh.is_empty():
		var refreshed := await OnlineScores.firebase_refresh(_http, AppState.store.firebase_refresh)
		if refreshed.get("ok", false):
			_apply_firebase(refreshed)
			return true
	var auth := await OnlineScores.firebase_anon_sign_in(_http)
	if not auth.get("ok", false):
		last_error = str(auth.get("error", "Online-Rangliste nicht erreichbar"))
		return false
	_apply_firebase(auth)
	return true


func _apply_firebase(auth: Dictionary) -> void:
	_firebase_token = str(auth.get("id_token", ""))
	player_uid = str(auth.get("uid", ""))
	player_name = AppState.store.player_label()
	AppState.store.firebase_uid = player_uid
	if not str(auth.get("refresh", "")).is_empty():
		AppState.store.firebase_refresh = str(auth.get("refresh", ""))
	AppState.store.online_opt_in = true
	AppState.store.save_to_disk()


func change_display_name(raw: String) -> String:
	var cleaned := AppState.store.set_display_name(raw)
	player_name = cleaned
	AppState.store.save_to_disk()
	if AppState.store.high_distance > 0:
		await submit_distance(AppState.store.high_distance)
	return cleaned


func submit_distance(meters: int) -> void:
	if meters <= 0:
		return
	if _plugin and PlayGamesConfig.is_configured():
		var board := PlayGamesConfig.LEADERBOARD_DISTANCE
		if _plugin.has_method("submitScore"):
			_plugin.submitScore(board, meters)
		elif _plugin.has_method("submit_score"):
			_plugin.submit_score(board, meters)
	if not await ensure_online():
		score_submitted.emit(false)
		return
	var ok := await OnlineScores.submit(_http, _firebase_token, player_uid, AppState.store.player_label(), meters)
	score_submitted.emit(ok)


func load_online_board() -> Array:
	online_rows = await OnlineScores.fetch_top(_http)
	leaderboard_loaded.emit(online_rows)
	return online_rows


func delete_online_score() -> void:
	if not _firebase_token.is_empty() and not player_uid.is_empty():
		await OnlineScores.delete_score(_http, _firebase_token, player_uid)


func show_leaderboard() -> void:
	var tree := get_tree()
	if tree:
		tree.change_scene_to_file("res://scenes/leaderboard.tscn")


func unlock_achievement(id: String) -> void:
	if _plugin == null or id.is_empty() or id.begins_with("REPLACE_"):
		return
	if _plugin.has_method("unlockAchievement"):
		_plugin.unlockAchievement(id)
	elif _plugin.has_method("unlock_achievement"):
		_plugin.unlock_achievement(id)


func show_achievements() -> void:
	var tree := get_tree()
	if tree:
		tree.change_scene_to_file("res://scenes/achievements.tscn")


func open_native_achievements() -> void:
	if _plugin and _plugin.has_method("showAchievements"):
		_plugin.showAchievements()


func open_native_leaderboard() -> void:
	if _plugin and _plugin.has_method("showLeaderboard"):
		_plugin.showLeaderboard(PlayGamesConfig.LEADERBOARD_DISTANCE)


func _find_plugin() -> Object:
	if Engine.has_singleton("AlpinePlay"):
		return Engine.get_singleton("AlpinePlay")
	if Engine.has_singleton("GodotPlayGameServices"):
		return Engine.get_singleton("GodotPlayGameServices")
	if Engine.has_singleton("GodotPlayGamesServices"):
		return Engine.get_singleton("GodotPlayGamesServices")
	return null


func _connect_plugin() -> void:
	if _plugin.has_signal("signed_in"):
		_plugin.signed_in.connect(_on_google_signed_in)
	if _plugin.has_signal("sign_in_failed"):
		_plugin.sign_in_failed.connect(_on_google_failed)
	if _plugin.has_signal("signed_out"):
		_plugin.signed_out.connect(_on_google_signed_out)
	if _plugin.has_signal("userAuthenticated"):
		_plugin.userAuthenticated.connect(_on_auth)
	elif _plugin.has_signal("signInSuccess"):
		_plugin.signInSuccess.connect(_on_auth.bind(true))


func _on_google_signed_in(p_name: String, p_id: String, p_token: String) -> void:
	if AppState.store.display_name.strip_edges().is_empty() and not p_name.is_empty():
		AppState.store.display_name = p_name
	player_name = AppState.store.player_label()
	is_signed_in = true
	last_error = ""
	AppState.store.online_opt_in = true
	AppState.store.google_uid = p_id
	AppState.store.google_name = p_name
	AppState.store.save_to_disk()
	signed_in_changed.emit(true)
	if not p_token.is_empty():
		await account_pending_token(p_token, p_id)
	elif AppState.store.high_distance > 0:
		submit_distance(AppState.store.high_distance)


func account_pending_token(google_token: String, google_id: String) -> void:
	if google_token.is_empty():
		return
	var auth := await OnlineScores.firebase_sign_in(_http, google_token)
	if not auth.get("ok", false):
		last_error = str(auth.get("error", "Online-Highscore nicht verbunden"))
		return
	# Keep the anonymous Firebase uid so the highscore row stays stable.
	if AppState.store.display_name.strip_edges().is_empty() and not str(auth.get("name", "")).is_empty():
		AppState.store.display_name = str(auth.get("name", ""))
	player_name = AppState.store.player_label()
	AppState.store.google_uid = google_id
	AppState.store.google_name = player_name
	AppState.store.save_to_disk()
	if AppState.store.high_distance > 0:
		await submit_distance(AppState.store.high_distance)


func _on_google_failed(msg: String) -> void:
	last_error = msg
	is_signed_in = false
	signed_in_changed.emit(false)


func _on_google_signed_out() -> void:
	is_signed_in = false
	signed_in_changed.emit(false)


func _on_auth(ok: bool = true) -> void:
	is_signed_in = ok
	signed_in_changed.emit(ok)


func _finish_google_login() -> void:
	if _plugin == null:
		return
	var token := ""
	var acc_id := ""
	if _plugin.has_method("getIdToken"):
		token = str(_plugin.getIdToken())
	if _plugin.has_method("getAccountId"):
		acc_id = str(_plugin.getAccountId())
	if _plugin.has_method("getDisplayName"):
		player_name = str(_plugin.getDisplayName())
	if not token.is_empty():
		account_pending_token(token, acc_id)
