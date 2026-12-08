extends Control

# Эта функция сработает при нажатии на кнопку
func _on_button_pressed():
	# Загружаем главную сцену с игрой
	get_tree().change_scene_to_file("res://scenes/main.tscn")
