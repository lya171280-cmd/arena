# Multiplayer-ready network façade. The full game runs locally; this
# interface isolates state sync so a future online mode can plug in
# without touching fight logic (see docs/QA_REPORT.md).
class_name BRNetSync
extends Node

var is_multiplayer := false
var authority_id := 1


func push_state(_p: Dictionary) -> void:
	pass  # local-only build: state stays on device


func apply_state(_p: Dictionary) -> void:
	pass  # local-only build: state stays on device


func is_authority() -> bool:
	return true
