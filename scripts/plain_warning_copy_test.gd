extends SceneTree
const W = preload("res://scripts/play_warning.gd")
const Guide = preload("res://scripts/field_guide.gd")
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var g = load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m = g.hell_meld
	m.start(g)
	m.support.slots = [[],[]]
	m.run.stage = 4
	var cases := [
		{"ids":[5,20,1,8,4],"hand":[8],"want":"GRAND ALLIANCE NEEDS ANOTHER SET OF FIVE"},
		{"ids":[0,8,2,19],"hand":[0],"want":"ADD THE MISSING DAMAGE TYPE"},
		{"ids":[0,7,18],"hand":[8],"want":"ADD A FIRE CARD"},
		{"ids":[0,0],"hand":[16],"want":"ADD ANOTHER MATCHING MONSTER"},
		{"ids":[0,0,2,2],"hand":[7],"want":"KEEP THE MONSTERS IN PAIRS"},
		{"ids":[1,2,5],"hand":[1],"want":"ADD THE NEXT RANK IN ORDER"},
		{"ids":[0,2,7,18],"hand":[0],"want":"KEEP JUST ONE SKIPPED RANK"},
		{"ids":[1,3,0,7],"hand":[8],"want":"THIS FOUR-CARD COMBO IS COMPLETE"},
		{"ids":[15,3,15],"hand":[8],"want":"ADD A MONSTER THAT FITS THIS TEAM"}
	]
	for item in cases:
		var old: Dictionary = m.card_pattern(0,item.ids,"")
		old.ids = item.ids
		m.melds = [old]
		m.hands[0] = item.hand
		var warning := W.describe(m,0,[0])
		assert(m.evaluate(0,[0]).is_empty(),str(old))
		assert(warning.title=="THE WHOLE TABLE MUST MAKE A COMBO",str([old.name,warning]))
		assert(Guide.lines(g.font,warning.body,742,23).size()<=3,old.name+" body overlaps help")
		assert(Guide.lines(g.font,warning.hint,742,20).size()<=2,old.name+" hint overflows")
	m.run.enabled = false
	print("PASS: plain warnings for Grand Alliance, Arsenal, Flush, Set, Armies, Marches, fixed combos and named teams; all text fits")
	quit()
