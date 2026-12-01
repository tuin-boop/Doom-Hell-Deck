extends RefCounted
const PALETTES := [
	[Color("14314d"),Color("286ca0"),Color("68a5c9")],
	[Color("301e49"),Color("714b9a"),Color("b58bc6")],
	[Color("44301b"),Color("967032"),Color("c8aa67")],
	[Color("461e2c"),Color("983d53"),Color("c87884")]
]
const GREEN := [Color(0.055,0.23,0.20),Color(0.15,0.43,0.32),Color(0.28,0.52,0.37)]
const SHOP := [Color("24152e"),Color("5b3b76"),Color("ad7bc2")]
const BOSS := [Color("30171e"),Color("71323d"),Color("c87962")]
const VICTORY := [Color("302414"),Color("79602b"),Color("cbb56b")]
const DEFEAT := [Color("172338"),Color("354761"),Color("7882a6")]
var rng := RandomNumberGenerator.new()
var key := ""
var palette := -1
var colors: Array = GREEN.duplicate()
var flow_time:=0.0
var pulse:=0.0
func _init() -> void: rng.randomize()
func active(g) -> bool:
	var m = g.hell_meld
	if g.modal=="unlock_shop": return true
	return g.modal=="hell_meld" and (m.support.pending or m.progression.active or m.round_intro or m.round_over)
func update(g, delta: float) -> void:
	var m = g.hell_meld
	var next_key := "play"
	if g.modal=="unlock_shop": next_key="vault"
	elif active(g):
		var screen := "joker" if m.support.pending else ("shop" if m.progression.active else ("boss" if m.round_intro and m.round_intro_age<0 else ("reminder" if m.round_intro and m.round_intro_age<6.6 else ("reveal" if m.round_intro else "result"))))
		next_key = "%s/%d/%d/%d" % [screen,m.run.stage,m.round_number,m.progression.pack_kind]
	if next_key!=key:
		key = next_key
		if key!="play":
			var choices: Array = range(PALETTES.size())
			choices.erase(palette)
			palette = choices[rng.randi_range(0,choices.size()-1)]
	var target: Array = GREEN if key=="play" else PALETTES[palette]
	if g.modal=="unlock_shop": target=VICTORY
	elif g.modal=="hell_meld":
		if m.progression.active or m.specials.active(): target=VICTORY if m.progression.pack_kind>=0 and m.progression.pack_tier==2 else SHOP
		elif m.round_over and m.banner_age>=m.reveal_duration(): target=VICTORY if m.round_award_owner==0 else DEFEAT
		elif m.boss>=0: target=BOSS
	for i in 3: colors[i] = colors[i].lerp(target[i],1.0-exp(-delta*5))
	pulse=lerpf(pulse,score_reaction(g),1.0-exp(-delta*12))
	flow_time+=maxf(0,delta)*(1.0+pulse*0.12)
	if is_instance_valid(g.table_backdrop):
		for i in 3: g.table_backdrop.material.set_shader_parameter(["deep_color","paint_color","light_color"][i],colors[i])
		g.table_backdrop.material.set_shader_parameter("flow_time",flow_time)
		g.table_backdrop.material.set_shader_parameter("score_pulse",pulse)

func score_reaction(g)->float:
	var m=g.hell_meld
	if g.modal!="hell_meld" or m.progression.active or m.support.pending or m.round_intro or m.announcement.is_empty(): return 0
	var gain: float=m.announcement.get("gain",0)
	if gain<75: return 0
	var strength:=clampf((gain-50)/200.0,0.15,1.0)
	var beat: float=g.game_feel.impact(m,int(m.announcement.owner))
	return clampf(beat*strength*0.65,0,1)
