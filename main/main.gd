extends Node2D

@export var slime_scenes: Array[PackedScene]
@export var health_pickup_scene: PackedScene

@onready var player = get_tree().get_first_node_in_group("player")
@onready var timer = $Timer
@onready var game_over_menu = $UILayer/GameOverMenu
@onready var upgrade_menu = $UILayer/UpgradeMenu


@export var start_spawn_time: float = 2.5   #стартовый интервал спавна 
@export var max_enemies_on_map: int = 40    #макс мобов
@export var min_spawn_interval: float = 0.7 #самый быстрый возможный интервал


var current_xp: int = 0
var level: int = 1
var xp_to_next_level: int = 30 # cколько нужно для 2 уровня
var health_timer: Timer
var elapsed_time: float = 0.0

var upgrades = [
	{"name": "Скорость", "type": "speed"},
	{"name": "Скорость стрельбы", "type": "fire_rate"},
	{"name": "Макс. HP", "type": "max_hp"}
]

func _ready():
	for b in find_children("*", "Button", true, false):
		b.pressed.connect(Sounds.click.play)
	#сигнал таймера 
	timer.timeout.connect(_on_timer_timeout)
	health_timer = Timer.new()
	health_timer.wait_time = randf_range(50.0, 100.0)
	health_timer.one_shot = true
	health_timer.timeout.connect(_on_health_timer_timeout)
	add_child(health_timer)
	health_timer.start()

	player.player_died.connect(_on_player_died)
	$UILayer/SettingsMenu.visible = false

func _process(delta: float) -> void:
	elapsed_time += delta


func _on_player_died():
	game_over_menu.visible = true #экран
	get_tree().paused = true #игра на паузе


func _on_timer_timeout():
	if player == null or slime_scenes.is_empty():
		return

	var current_enemies := get_tree().get_nodes_in_group("enemies").size()
	if current_enemies >= max_enemies_on_map:
		return  #услишком много мобов = пропускаем

	#мобов за этот тик начиная с 1, каждые 30 секунд +1, максимум 5(мб до 7 повысить потом)
	var count_to_spawn: int = clamp(1 + int(elapsed_time / 30.0), 1, 5)
	count_to_spawn = min(count_to_spawn, max_enemies_on_map - current_enemies)

	#Выбираем случайного слайма из списка
	for i in range(count_to_spawn):
		var random_index = randi() % slime_scenes.size()
		var slime = slime_scenes[random_index].instantiate()

	# Спавним слайма по кругу на расстоянии 300 пикселей от игрока
		var angle := randf() * TAU  # Случайный угол
		var distance := randf_range(280.0, 340.0)
		slime.global_position = player.global_position + Vector2(cos(angle), sin(angle)) * distance

		add_child(slime) 
	# Постепенно ускоряем таймер (от стартового значения до min_spawn_interval)
	timer.wait_time = clamp(start_spawn_time - elapsed_time * 0.01, min_spawn_interval, start_spawn_time)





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

#меню настроек 
func _on_settings_button_pressed() -> void:
	$UILayer/PauseMenu.visible = false
	$UILayer/SettingsMenu.visible = true
# Подключаем сигнал возврата (один раз или при каждом открытии)
	if not $UILayer/SettingsMenu.closed.is_connected(_on_settings_closed):
		$UILayer/SettingsMenu.closed.connect(_on_settings_closed)

func _on_settings_closed() -> void:
	$UILayer/SettingsMenu.visible = false
	$UILayer/PauseMenu.visible = true


# вызывается кристаллом
func add_xp(amount: int):
	print("Подобрано опыта: ", amount) 
	current_xp += amount
	
	while current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level # излишек сохраняем!
		level_up()


func level_up():
	level += 1
	xp_to_next_level = int(xp_to_next_level * 1.5) # каждый уровень нужно в 1.5 раза больше опыта
	$UILayer/MessageLog.add_message("Уровень повышен! Теперь уровень: " + str(level), Color.GOLD) 
	show_upgrades()
	print("Уровень повышен! Теперь уровень: ", level)


func show_upgrades():
	upgrade_menu.visible = true
	get_tree().paused = true

	#перемешиваем улучшения, чтобы выпадали случайно
	upgrades.shuffle()

	#текст на кнопках
	$UILayer/UpgradeMenu/VBoxContainer/HBoxContainer/card1.text = upgrades[0]["name"]
	$UILayer/UpgradeMenu/VBoxContainer/HBoxContainer/card2.text = upgrades[1]["name"]
	$UILayer/UpgradeMenu/VBoxContainer/HBoxContainer/card3.text = upgrades[2]["name"]


func _on_card_1_pressed() -> void:
	apply_upgrade(0) # Передаем индекс 0
	upgrade_menu.visible = false
	get_tree().paused = false

func _on_card_2_pressed() -> void:
	apply_upgrade(1) # Передаем индекс 1
	upgrade_menu.visible = false
	get_tree().paused = false

func _on_card_3_pressed() -> void:
	apply_upgrade(2) # Передаем индекс 2
	upgrade_menu.visible = false
	get_tree().paused = false

func _on_card_pressed(index: int):
	apply_upgrade(index)
	upgrade_menu.visible = false
	get_tree().paused = false

func apply_upgrade(index):
	var type = upgrades[index]["type"]
	var p = player
	var upgrade_name = upgrades[index]["name"] #запоминить название для лога

	if type == "speed":
		p.SPEED += 20.0 
		$UILayer/MessageLog.add_message(upgrade_name + " улучшена! (+20 к скорости)", Color.MEDIUM_SPRING_GREEN)

	elif type == "fire_rate":
		p.fire_rate = max(0.1, p.fire_rate - 0.2)
		$UILayer/MessageLog.add_message(upgrade_name + " улучшена!", Color.CYAN)

	elif type == "max_hp":
		p.max_hp += 20
		p.hp += 20
		$UILayer/MessageLog.add_message(upgrade_name + " увеличено! (Текущее HP: " + str(p.hp) + ")", Color.PINK)

	upgrade_menu.visible = false
	get_tree().paused = false

func _on_health_timer_timeout():
	if player != null and health_pickup_scene != null:
		var pickup = health_pickup_scene.instantiate()

		#спавним от 120 до 220 пикселей
		var angle = randf() * TAU
		var distance = randf_range(120.0, 220.0)
		pickup.global_position = player.global_position + Vector2(cos(angle), sin(angle)) * distance
		add_child(pickup)
	#перезапускаем таймер со случайной задержкой, чтобы было не ритмично
	health_timer.wait_time = randf_range(10.0, 15.0)
	health_timer.start()
