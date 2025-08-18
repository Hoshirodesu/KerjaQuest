extends Control


func _on_start_pressed():
	print("mulai")
	get_tree().change_scene_to_file("res://menu_selection/menu_selection.tscn")


func _on_settings_pressed():
	print("pengaturan")


func _on_exit_pressed():
	print("keluar")
	get_tree().quit()
