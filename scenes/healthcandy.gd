extends Area2D

@export var heal_amount: int = 15

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if not body.is_in_group("player"):
		return
		
	#проверяем, есть ли у игрока max_hp, чтобы не лечить сверх лимита
	body.hp += heal_amount
	#пишем в лог сообщение
	if get_tree().current_scene.has_node("UILayer/MessageLog"):
		get_tree().current_scene.get_node("UILayer/MessageLog").add_message("+%d HP" % heal_amount, Color.LIGHT_GREEN)
		
	queue_free()
