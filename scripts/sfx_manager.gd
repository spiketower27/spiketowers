extends Node

@onready var spike_audio: AudioStreamPlayer = $SpikeAudio
@onready var combo_audio: AudioStreamPlayer = $ComboAudio
@onready var death_audio: AudioStreamPlayer = $DeathAudio
@onready var ui_audio: AudioStreamPlayer = $UiAudio


func play_spike() -> void:
	if GameSettings.vibration_enabled and OS.has_feature("mobile"):
		Input.vibrate_handheld(12)
	if spike_audio.stream != null:
		spike_audio.play()

func play_combo() -> void:
	if combo_audio.stream != null:
		combo_audio.play()

func play_death() -> void:
	if GameSettings.vibration_enabled and OS.has_feature("mobile"):
		Input.vibrate_handheld(35)
	if death_audio.stream != null:
		death_audio.play()
	var bus := AudioServer.get_bus_index("Master")
	var prev := AudioServer.get_bus_volume_db(bus)
	AudioServer.set_bus_volume_db(bus, prev - 7.0)
	var t := get_tree().create_timer(0.38, true)
	t.timeout.connect(func() -> void:
		AudioServer.set_bus_volume_db(bus, prev)
	)

func play_ui() -> void:
	if ui_audio.stream != null:
		ui_audio.play()
