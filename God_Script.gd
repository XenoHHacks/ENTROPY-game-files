extends Node

var current_level : int = 1

func _ready() -> void:
	Global.current_level = 1
	get_tree().change_scene_to_file("res://Scenes/Levels/level_1.tscn")
# ---------------------------------------------------------------------------
func _on_level_completed():
	Global.current_level += 1
	level_change()
# ------------------------------------
func level_change():
	get_tree().change_scene_to_file("res://Scenes/Levels/level_"+ str(current_level) +".tscn")
# --------------------------------------------------------------------------------------------------
