extends Node

var click: AudioStreamPlayer
var jump: AudioStreamPlayer
var jump2: AudioStreamPlayer
var ambient: AudioStreamPlayer

var _second := false   #переключатель чередования
var _jt: Timer         #глобальный тик стаи


func _ready():
	click = _player("res://sounds/button-click-dry-soft-clear.wav")
	click.max_polyphony = 2          #чтобы клики могли накладываться 
	click.volume_db = -6.0 

	jump = _player("res://sounds/slime_jump 2 ver.wav")
	jump2 = _player("res://sounds/slime_jump 3 ver.wav")
	for p in [jump, jump2]:
		p.max_polyphony = 1
		p.volume_db = -20.0  

	_jt = Timer.new()
	_jt.wait_time = 0.6
	_jt.autostart = true
	_jt.timeout.connect(_on_jump_tick)
	add_child(_jt)

	
	ambient = _player("res://sounds/ambient_.ogg")
	ambient.volume_db = -3.0             # 0 = полная громкость
	ambient.stream.set("loop", true)     # зацикливание для ogg/mp3
	ambient.stream.set("loop_mode", 1)   # зацикливание для wav
	ambient.play()
	

func _on_jump_tick():
	if get_tree().get_nodes_in_group("enemies").is_empty():
		return
	_second = not _second                 #чередование звуков по очереди 
	var p := jump2 if _second else jump
	if p.stream == null:
		return
	p.pitch_scale = randf_range(0.85, 1.2)
	p.play()


func _player(path: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	add_child(p)
	return p
