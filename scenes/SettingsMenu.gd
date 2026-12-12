extends Control

@onready var buttons_slider: HSlider = %ButtonSlider

const SETTINGS_PATH = "user://settings.cfg"

func _ready() -> void:
	#  выставляем значения из файла 
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		buttons_slider.value = config.get_value("audio", "buttons", 1.0)
		
	#подключаем сигналы
	buttons_slider.value_changed.connect(_on_buttons_changed)

func _on_buttons_changed(value: float) -> void:
	Sounds.set_buttons_volume(value)
	_save("buttons", value)


func _save(key: String, value: float) -> void:
	var config := ConfigFile.new()
	config.load(SETTINGS_PATH)
	config.set_value("audio", key, value)
	config.save(SETTINGS_PATH)

	
	
