extends "res://scripts/hellatro_run.gd"
var pressure_enabled := false
func pressure() -> int:
	return super.pressure() if pressure_enabled else 0
func stage_end(m) -> void:
	# Audit only: keep real match rules, but never write profiles, scores or run saves.
	alive=false
