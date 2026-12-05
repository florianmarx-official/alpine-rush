extends Control


func _ready() -> void:
	call_deferred("_go")


func _go() -> void:
	if not AppState.store.privacy_accepted or not AppState.store.age_confirmed:
		get_tree().change_scene_to_file("res://scenes/privacy.tscn")
		return
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
