extends Control
signal closed

@onready var buttons_slider: HSlider = %ButtonSlider
@onready var ambient_slider: HSlider = %AmbientSlider
@onready var mobs_slider: HSlider = %MobsSlider

const SETTINGS_PATH = "user://settings.cfg"

func _ready() -> void:
	#  выставляем значения из файла 
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		buttons_slider.value = config.get_value("audio", "buttons", 1.0)
		ambient_slider.value = config.get_value("audio", "ambient", 1.0)
		mobs_slider.value = config.get_value("audio", "mobs", 1.0)
		
	#применяем установленные значения 
	Sounds.set_buttons_volume(buttons_slider.value)
	Sounds.set_ambient_volume(ambient_slider.value)
	Sounds.set_mobs_volume(mobs_slider.value)
	
	#подключаем сигналы
	buttons_slider.value_changed.connect(_on_buttons_changed)
	ambient_slider.value_changed.connect(_on_ambient_changed)
	mobs_slider.value_changed.connect(_on_mobs_changed)

func _on_buttons_changed(value: float) -> void:
	var idx := AudioServer.get_bus_index("Buttons")
	if idx == -1:
		push_error("Шина Buttons не найдена!")
		return
	AudioServer.set_bus_volume_db(idx, linear_to_db(value))
	_save("buttons", value)

func _on_ambient_changed(value: float) -> void:
	Sounds.set_ambient_volume(value)
	_save("ambient", value)


func _on_mobs_changed(value: float) -> void:
	Sounds.set_mobs_volume(value)
	_save("mobs", value)


func _save(key: String, value: float) -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("audio", key, value)
	config.save(SETTINGS_PATH)

func _on_back_button_pressed() -> void:
	closed.emit()
	visible = false  
	
