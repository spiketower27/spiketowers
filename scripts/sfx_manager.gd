extends Node

@onready var spike_audio: AudioStreamPlayer = $SpikeAudio
@onready var combo_audio: AudioStreamPlayer = $ComboAudio
@onready var death_audio: AudioStreamPlayer = $DeathAudio
@onready var ui_audio: AudioStreamPlayer = $UiAudio

func play_spike() -> void:
	if spike_audio.stream != null:
		spike_audio.play()

func play_combo() -> void:
	if combo_audio.stream != null:
		combo_audio.play()

func play_death() -> void:
	if death_audio.stream != null:
		death_audio.play()

func play_ui() -> void:
	if ui_audio.stream != null:
		ui_audio.play()
