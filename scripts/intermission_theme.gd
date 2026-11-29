extends RefCounted
const PALETTES := [
	[Color("14314d"),Color("286ca0"),Color("68a5c9")],
	[Color("301e49"),Color("714b9a"),Color("b58bc6")],
	[Color("44301b"),Color("967032"),Color("c8aa67")],
	[Color("461e2c"),Color("983d53"),Color("c87884")]
]
const GREEN := [Color(0.055,0.23,0.20),Color(0.15,0.43,0.32),Color(0.28,0.52,0.37)]
var rng := RandomNumberGenerator.new()
var key := ""
var palette := -1
var colors: Array = GREEN.duplicate()
func _init() -> void: rng.randomize()
func active(g) -> bool:
	var m = g.hell_meld
	return g.modal=="hell_meld" and (m.support.pending or m.progression.active or m.round_intro or m.round_over)
func update(g, delta: float) -> void:
	var m = g.hell_meld
	var next_key := "play"
	if active(g):
		var screen := "joker" if m.support.pending else ("shop" if m.progression.active else ("boss" if m.round_intro and m.round_intro_age<0 else ("reminder" if m.round_intro and m.round_intro_age<6.6 else ("reveal" if m.round_intro else "result"))))
		next_key = "%s/%d/%d/%d" % [screen,m.run.stage,m.round_number,m.progression.pack_kind]
	if next_key!=key:
		key = next_key
		if key!="play":
			var choices: Array = range(PALETTES.size())
			choices.erase(palette)
			palette = choices[rng.randi_range(0,choices.size()-1)]
	var target: Array = GREEN if key=="play" else PALETTES[palette]
	for i in 3: colors[i] = colors[i].lerp(target[i],1.0-exp(-delta*5))
	if is_instance_valid(g.table_backdrop):
		for i in 3: g.table_backdrop.material.set_shader_parameter(["deep_color","paint_color","light_color"][i],colors[i])
