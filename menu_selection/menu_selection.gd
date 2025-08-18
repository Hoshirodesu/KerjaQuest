extends Control


func _on_job1_pressed():
	get_tree().change_scene_to_file("res://loker/loker1.tscn")


func _on_backbutton_pressed():
	get_tree().change_scene_to_file("res://main_menu/main_menu.tscn")
