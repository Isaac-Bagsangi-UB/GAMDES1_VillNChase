extends CanvasLayer
	
func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_give_up_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")
