extends Node
## Independent voices for original game effects and presentation sounds.
const Cards = preload("res://scripts/cards.gd")
var sounds: Dictionary = {}
var monster_sounds: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var fire_voices: Array[AudioStreamPlayer] = []
var fire_levels := [0.0,0.0,0.0]
var last_played: Dictionary = {}
var next_voice := 0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	for i in 16:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	# Ambient fire cannot share voices with scoring hits, which would cut it off.
	for i in 3:
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -80
		voice.pitch_scale = [1.1,1.05,1.0][i]
		add_child(voice)
		fire_voices.append(voice)

func load_presentation_sounds() -> void:
	for name in ["click", "confirm", "pickup", "impact", "heavy_impact", "arcane_burst", "magic", "flame", "ward", "chime", "deny", "rustle", "stone", "swing", "shatter", "defeat", "victory", "growl"]:
		sounds["FX_"+name]=load("res://assets/audio/original/"+name+".wav")
	for name in ["multhit1","multhit2","card1","card3","cardFan2","cardSlide1","cardSlide2","crumple1","crumple2","crumpleLong1","chips1","chips2","coin1","coin2","coin3","coin4","coin5","coin6","coin7","foil1","foil2","holo1","polychrome1","negative","glass1","gong","timpani","whoosh","whoosh1","whoosh_long","magic_crumple","gold_seal","button","cancel","highlight1","highlight2"]:
		sounds["BL_"+name] = load("res://assets/presentation/audio/"+name+".ogg")
	for name in ["ambientFire1","ambientFire2","ambientFire3"]:
		var stream: AudioStreamOggVorbis = load("res://assets/presentation/audio/"+name+".ogg").duplicate()
		stream.loop = true
		sounds["BL_"+name] = stream

func set_score_fire(intensity: float, flare: float, delta: float) -> void:
	var heat := clampf(intensity,0,1)
	var targets := [0.8*clampf((heat-0.3)/0.7,0,1),0.9*clampf(heat/0.3,0,1),0.4*clampf(flare,0,1) if heat>0 else 0.0]
	for i in fire_voices.size():
		fire_levels[i] = move_toward(fire_levels[i],targets[i],maxf(0,delta)*(6.0 if targets[i]>fire_levels[i] else 8.0))
		var voice: AudioStreamPlayer = fire_voices[i]
		if fire_levels[i]<=0.001:
			voice.stop()
			continue
		var key := "BL_ambientFire"+str(i+1)
		if not sounds.has(key): continue
		voice.volume_db = -12.0+linear_to_db(fire_levels[i])
		if not voice.playing:
			voice.stream = sounds[key]
			voice.play()

func play(key: String, volume := -10.0, pitch := 1.0, distinct := false) -> bool:
	if not sounds.has(key) or voices.is_empty():
		return false
	# Coalesce simultaneous splash hits, but preserve subsequent burst shots.
	var now := Time.get_ticks_msec()
	if not distinct and now-int(last_played.get(key,-1000)) < 45:
		return false
	last_played[key] = now
	var voice: AudioStreamPlayer = voices[next_voice]
	for candidate in voices:
		if not candidate.playing:
			voice = candidate
			break
	next_voice = (voices.find(voice)+1)%voices.size()
	voice.stop()
	voice.stream = sounds[key]
	voice.volume_db = volume
	voice.pitch_scale = clampf(pitch,0.5,2.0)
	voice.play()
	return true

func monster(id: int, event: String) -> void:
	var kind: String=Cards.DATA[id].type
	if event=="attack": impact(kind)
	elif event=="pain": play("FX_impact",-15)
	else: play("FX_defeat",-18)

func impact(kind: String) -> void:
	play({"FIRE":"FX_flame","ENERGY":"FX_arcane_burst","ROCKET":"FX_heavy_impact","MELEE":"FX_impact","BULLET":"FX_stone"}.get(kind,"FX_impact"),-17)

func _exit_tree() -> void:
	for voice in voices+fire_voices:
		voice.stop()
		voice.stream = null
