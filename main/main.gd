extends Node2D

@export var slime_scenes: Array[PackedScene]
@export var health_pickup_scene: PackedScene
	
@onready var player = get_tree().get_first_node_in_group("player")
@onready var timer = $Timer
@onready var game_over_menu = $UILayer/GameOverMenu
@onready var upgrade_menu = $UILayer/UpgradeMenu

var current_xp: int = 0
var level: int = 1
var xp_to_next_level: int = 30 # cколько нужно для 2 уровня
var health_timer: Timer

var upgrades = [
	{"name": "Скорость", "type": "speed"},
	{"name": "Скорострельность", "type": "fire_rate"},
	{"name": "Макс. ХП", "type": "max_hp"}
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
	current_xp += amount
	if current_xp >= xp_to_next_level:
		level_up()

func level_up():
	level += 1
	current_xp = 0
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
