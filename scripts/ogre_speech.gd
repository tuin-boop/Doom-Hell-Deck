extends Node
## Cosmetic text and chatter have their own RNG and one dedicated audio voice.
const CHARS_PER_SECOND := 52.0
## Only repetitive card-selection reminders opt into this deadline.
const CHATTER_COOLDOWN_MSEC := 180000
const VOICES := [
	preload("res://assets/presentation/audio/voice1.ogg"),
	preload("res://assets/presentation/audio/voice2.ogg"),
	preload("res://assets/presentation/audio/voice3.ogg"),
	preload("res://assets/presentation/audio/voice4.ogg"),
	preload("res://assets/presentation/audio/voice5.ogg"),
	preload("res://assets/presentation/audio/voice6.ogg"),
	preload("res://assets/presentation/audio/voice7.ogg"),
	preload("res://assets/presentation/audio/voice8.ogg"),
	preload("res://assets/presentation/audio/voice9.ogg"),
	preload("res://assets/presentation/audio/voice10.ogg"),
	preload("res://assets/presentation/audio/voice11.ogg")
]
var muted := false
var player: AudioStreamPlayer
var rng:=RandomNumberGenerator.new()
var key: String=""
var text: String=""
var visible := 0
var active := false
var lead := 0.0
var budget := 0.0
var next_character := 1.0/CHARS_PER_SECOND
var bag: Array[int]=[]
var last_voice := -1
var clips_started := 0
var next_voice_at_msec := 0
var message_voice_allowed := false
var message_uses_cooldown := false
var burst_started := false

func _ready() -> void:
	rng.randomize()
	player=AudioStreamPlayer.new()
	player.name="OgreVoice"
	player.volume_db=-14.0
	add_child(player)
	player.finished.connect(continue_chatter)

static func canonical(value: String) -> String:
	value=preload("res://scripts/monster_families.gd").display_text(value)
	return " ".join(value.replace("\n"," ").split(" ",false))

func set_muted(value: bool) -> void:
	if muted==value:return
	muted=value
	if muted:
		if player!=null:player.stop()
	else:message_voice_allowed=not message_uses_cooldown or Time.get_ticks_msec()>=next_voice_at_msec or burst_started

func present(message_key: String, value: String, delta: float, delay := 0.0, use_cooldown := false) -> void:
	var message:=canonical(value)
	if key!=message_key or text!=message or message_uses_cooldown!=use_cooldown:
		player.stop()
		key=message_key
		text=message
		visible=0
		budget=0
		next_character=1.0/CHARS_PER_SECOND
		lead=delay
		bag.clear()
		message_uses_cooldown=use_cooldown
		message_voice_allowed=not use_cooldown or Time.get_ticks_msec()>=next_voice_at_msec
		burst_started=false
	# A temporarily covered/paused message can resume the same line and voice.
	if not active:message_voice_allowed=not message_uses_cooldown or burst_started or Time.get_ticks_msec()>=next_voice_at_msec
	active=true
	advance(delta)

func advance(delta: float) -> void:
	if not active: return
	if visible>=text.length():
		player.stop()
		return
	var remaining:=maxf(0,delta)
	if lead>0:
		var waited:=minf(remaining,lead)
		lead-=waited
		remaining-=waited
		if lead>0: return
	budget+=remaining
	while visible<text.length() and budget>=next_character:
		budget-=next_character
		var letter:=text.substr(visible,1)
		visible+=1
		next_character=1.0/CHARS_PER_SECOND+(0.10 if letter in [".","!","?"] else 0.05 if letter in [",",";",":"] else 0.0)
	if visible>=text.length(): player.stop()
	elif visible>0 and not player.playing: continue_chatter()

func continue_chatter() -> void:
	if muted or not active or not message_voice_allowed or visible<=0 or visible>=text.length() or lead>0: return
	if not burst_started:
		var now:=Time.get_ticks_msec()
		if message_uses_cooldown and now<next_voice_at_msec:
			message_voice_allowed=false
			return
		burst_started=true
		if message_uses_cooldown: next_voice_at_msec=now+CHATTER_COOLDOWN_MSEC
	if bag.is_empty():
		for i in VOICES.size(): bag.append(i)
		for i in range(bag.size()-1,0,-1):
			var other:=rng.randi_range(0,i)
			var saved:=bag[i]; bag[i]=bag[other]; bag[other]=saved
		if bag[-1]==last_voice:
			var saved:=bag[0]; bag[0]=bag[-1]; bag[-1]=saved
	last_voice=bag.pop_back()
	player.stream=VOICES[last_voice]
	player.pitch_scale=rng.randf_range(1.35,1.65)
	player.play()
	clips_started+=1

func suspend() -> void:
	active=false
	message_voice_allowed=false
	if player!=null: player.stop()

func count_for(message_key: String, value: String) -> int:
	return visible if key==message_key and text==canonical(value) else 0

static func wrapped_lines(font: Font, value: String, width: float, size: int) -> Array:
	var result: Array=[]
	var line: String=""
	var start := 0
	var cursor := 0
	for word in canonical(value).split(" "):
		var next: String=word if line=="" else line+" "+word
		if line!="" and font.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
			result.append({"text":line,"start":start})
			line=word
			start=cursor
		else: line=next
		cursor+=word.length()+1
	if line!="": result.append({"text":line,"start":start})
	return result

func _exit_tree() -> void:
	if player!=null:
		player.stop()
		player.stream=null
