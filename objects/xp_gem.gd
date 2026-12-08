extends Area2D
@export var xp_amount: int = 10

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		# Даем опыт главной сцене
		get_tree().current_scene.add_xp(xp_amount)
		queue_free() # Удаляем кристалл
