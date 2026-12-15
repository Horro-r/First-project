extends Area2D

@export var heal_amount: int = 15

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if not body.is_in_group("player"):
		return


	#Если ХП уже полное — конфетка остаётся лежать
	if body.hp >= body.max_hp:
		return
	
	var old_hp: int = body.hp
	#проверяем, есть ли у игрока max_hp, чтобы не лечить сверх лимита
	#body.hp += heal_amount
	
	body.hp = min(body.hp + heal_amount, body.max_hp)
	var healed: int = body.hp - old_hp
	
	#пишем в лог сообщение
	if get_tree().current_scene.has_node("UILayer/MessageLog"):
		get_tree().current_scene.get_node("UILayer/MessageLog").add_message(
			"+%d HP (%d/%d)" % [healed, body.hp, body.max_hp],
			Color.LIGHT_GREEN
		)
	queue_free()
