extends Control

@export var message_scene: PackedScene 
@export var max_messages: int = 5      
@export var display_time: float = 2.0  #cек

@onready var container: VBoxContainer = $MessagesContainer


func add_message(text: String, color: Color = Color.WHITE) -> void:
	var msg = message_scene.instantiate()
	container.add_child(msg)

	msg.get_node("Panel/MessageText").text = text
	msg.get_node("Panel/MessageText").add_theme_color_override("font_color", color)

	if container.get_child_count() > max_messages:
		var oldest = container.get_child(0)
		container.remove_child(oldest)
		oldest.queue_free()
		
	var label: Label = msg.get_node("Panel/MessageText")
	label.text = text
	label.add_theme_color_override("font_color", color)
		
	var tween = create_tween()
	#плавно делаем прозрачным 
	tween.tween_interval(display_time)
	tween.tween_property(msg, "modulate:a", 0.0, 1.0)
	#удаляем узел
	tween.tween_callback(msg.queue_free)
