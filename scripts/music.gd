extends Node
var player := AudioStreamPlayer.new()
var tracks: Array = []
var volume := 0.5
var presentation_duck_db := 0.0
var current := -1
var menu_music := true
var menu_index := -1
var rng := RandomNumberGenerator.new()
const SETTINGS := "user://radio.cfg" # Retain the existing soundtrack volume preference.
func _ready() -> void:
	rng.randomize()
	add_child(player)
	player.finished.connect(next_track)
	var file := FileAccess.open("res://assets/radio/tracks.json",FileAccess.READ)
	if file:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Array:
			for track in parsed:
				if track.get("menu_only",false) or track.get("album","")=="Balatro Soundtrack": tracks.append(track)
	for i in tracks.size():
		if tracks[i].get("menu_only",false): menu_index = i
	if "--balance-test" not in OS.get_cmdline_user_args():
		var config := ConfigFile.new()
		if config.load(SETTINGS)==OK: volume = clampf(float(config.get_value("radio","volume",0.5)),0,1)
		next_track()
	apply_volume()
func apply_volume() -> void:
	player.volume_db = -80 if volume<=0 else linear_to_db(volume)+presentation_duck_db
func set_volume(value: float) -> void:
	volume = clampf(value,0,1)
	apply_volume()
	if "--balance-test" in OS.get_cmdline_user_args(): return
	var config := ConfigFile.new()
	config.set_value("radio","volume",volume)
	config.save(SETTINGS)
func pool() -> Array:
	var choices := []
	for i in tracks.size():
		if not tracks[i].get("menu_only",false): choices.append(i)
	return choices
func next_track() -> void:
	if menu_music and menu_index>=0:
		play_track(menu_index)
		return
	var choices := pool()
	if choices.size()>1: choices.erase(current)
	if not choices.is_empty(): play_track(choices[rng.randi_range(0,choices.size()-1)])
func update_context(g) -> void:
	var busy: bool=g.modal=="poker" and not g.poker.paused and not g.poker.help_open and (g.poker.phase=="counting" or g.poker.is_shuffling() or (g.poker.phase in ["round_result","stage_result","game_over"] and g.poker.result_age<1.5))
	var duck: float=move_toward(presentation_duck_db,-4.0 if busy else 0.0,maxf(0,g.get_process_delta_time())*20.0)
	if not is_equal_approx(duck,presentation_duck_db):
		presentation_duck_db=duck
		apply_volume()
	var wants_menu: bool = g.frontend.at_home
	if wants_menu==menu_music: return
	menu_music = wants_menu
	next_track()
func play_track(index: int) -> void:
	if index<0 or index>=tracks.size(): return
	var stream = load(tracks[index].file)
	if not stream is AudioStream: return
	if stream is AudioStreamOggVorbis: stream.loop = false
	current = index
	player.stream = stream
	apply_volume()
	player.play()
