extends Control


func _on_backbutton_pressed():
	get_tree().change_scene_to_file("res://menu_selection/menu_selection.tscn")


func _on_startbutton_pressed():
	get_tree().change_scene_to_file("res://quiz1/quiz1.tscn")
