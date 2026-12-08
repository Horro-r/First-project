extends Node2D

@export var slime_scenes: Array[PackedScene]

@onready var player = get_tree().get_first_node_in_group("player")
@onready var timer = $Timer
@onready var game_over_menu = $UILayer/GameOverMenu


func _ready():
	for b in find_children("*", "Button", true, false):
		b.pressed.connect(Sounds.click.play)
	#сигнал таймера 
	timer.timeout.connect(_on_timer_timeout)
	player.player_died.connect(_on_player_died)

func _on_player_died():
	game_over_menu.visible = true #экран
	get_tree().paused = true #игра на паузе

func _on_timer_timeout():
	if player != null and slime_scenes.size() > 0:
		# Выбираем случайного слайма из списка
		var random_index = randi() % slime_scenes.size()
		var slime = slime_scenes[random_index].instantiate()
		
		# Спавним слайма по кругу на расстоянии 300 пикселей от игрока
		var angle = randf() * TAU  # Случайный угол
		var distance = 300.0
		slime.global_position = player.global_position + Vector2(cos(angle), sin(angle)) * distance
		
		add_child(slime)


func _input(event):
	if event.is_action_pressed("ui_cancel"): # Кнопка Esc
		get_tree().paused = !get_tree().paused
		$UILayer/PauseMenu.visible = !$UILayer/PauseMenu.visible

func _on_button_pressed() -> void:
	get_tree().paused = false #снимаем паузу 
	get_tree().reload_current_scene() #перезапускаем 

func _on_continue_pressed() -> void:
	get_tree().paused = false
	$UILayer/PauseMenu.visible = false

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quit_pressed() -> void:
	get_tree().quit()
