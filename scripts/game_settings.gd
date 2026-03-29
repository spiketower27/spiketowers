extends Node

## Basit ayarlar; ileride menüden değiştirilebilir.
var master_volume_db: float = 0.0
var vibration_enabled: bool = true
var selected_skin_index: int = 0

const SAVE_PATH := "user://settings.cfg"


func _ready() -> void:
	_load()


func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	vibration_enabled = bool(cfg.get_value("game", "vibration", true))
	selected_skin_index = int(cfg.get_value("game", "skin", 0))


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("game", "vibration", vibration_enabled)
	cfg.set_value("game", "skin", selected_skin_index)
	cfg.save(SAVE_PATH)
