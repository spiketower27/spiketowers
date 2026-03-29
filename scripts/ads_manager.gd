extends Node

signal rewarded_ad_completed(placement: String)

var _plugin_loaded := false

func _ready() -> void:
	# Placeholder interface so gameplay code is decoupled from ad SDK choice.
	_plugin_loaded = false

func initialize() -> void:
	# Integrate selected AdMob/mediation plugin here.
	pass

func show_rewarded(placement: String) -> bool:
	if not _plugin_loaded:
		# Editor fallback: return true for flow testing.
		emit_signal("rewarded_ad_completed", placement)
		return true
	return false
