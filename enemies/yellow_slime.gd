extends CharacterBody2D
@onready var sprite = $AnimatedSprite2D #ссылка на картинку 

@export var speed: float = 30.0
@export var damage: int = 5 # Сколько урона наносит
@export var max_hp: int = 2
@export var xp_gem_scene: PackedScene
@export var xp_reward: int = 10

var player: Node2D
var can_attack: bool = true # Переменная для КД
var current_hp: int

func _ready():
	var t := Timer.new()
	t.wait_time = 1	        # раз в 0.7 сек прыжок
	t.autostart = true
	t.timeout.connect(Sounds.jump.play)   # напрямую, без функций-обработчиков
	add_child(t)

	current_hp = max_hp
	player = get_tree().get_first_node_in_group("player")
	# сигнал касания игрока
	$Hitbox.body_entered.connect(_on_hitbox_body_entered)

func _physics_process(delta):
	if player:
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed
		move_and_slide()
		#вправо
		if velocity.x > 0:
			sprite.play("walk_right")
		# Если движемся влево
		elif velocity.x < 0:
			sprite.play("walk_left")


func _on_hitbox_body_entered(body):
	if body.is_in_group("player") and can_attack:
		body.take_damage(damage) # Бьем игрока
		can_attack = false       # Отключить возможность бить

		# 1 сек и разрешение бить
		await get_tree().create_timer(1.0).timeout 
		can_attack = true

func take_damage():
	current_hp -= 1
	if current_hp <= 0:
		# Спавним кристалл на месте смерти
		if xp_gem_scene:
			var gem = xp_gem_scene.instantiate()
			gem.global_position = global_position
			gem.xp_amount = xp_reward
			get_tree().current_scene.call_deferred("add_child", gem)
		call_deferred("queue_free")
