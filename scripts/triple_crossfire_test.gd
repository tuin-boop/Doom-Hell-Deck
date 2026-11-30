extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
func _initialize() -> void:
	# Screenshot: two Fire, two Energy, then Cyberdemon + Revenant.
	var recipe := [18,20,6,16,8,17]
	for cards in [recipe,[17,6,18,8,16,20],[1,3,0,7,2,14]]:
		var combo: Dictionary = Meld.pattern(cards)
		assert(combo.name=="TRIPLE CROSSFIRE" and combo.kind=="type" and combo.points==75)
	for cards in [[18,18,6,16,8,17],[18,20,7,16,8,17],[18,20,6,16,8],[18,20,6,16,8,17,0]]:
		assert(Meld.pattern(cards).get("name","")!="TRIPLE CROSSFIRE","Exactly six distinct monsters with a 2/2/2 split required")
	assert(Meld.pattern([18,20,6,16,8,-1]).name=="TRIPLE CROSSFIRE")
	var reinforced: Dictionary=Meld.pattern([7,7,7,6,6,8,8])
	assert(reinforced.name=="TRIPLE THREAT REINFORCED" and reinforced.kind=="pairs" and reinforced.points==85)
	assert(Meld.pattern([7,7,6,6,8,8]).name=="TRIPLE THREAT")
	assert(Meld.pattern([7,7,7,6,19,8,17],"type").is_empty(),"3/2/2 types with duplicates cannot be Triple Crossfire")
	for owner in 2:
		var m = Meld.new()
		m.next_round()
		m.support.pending = false
		m.support.slots = [[],[]]
		m.modifier = -1
		m.relic = -1
		m.boss = -1
		m.passive_joker = [-1,-1]
		m.enhancements.clear()
		m.run.enabled = true
		m.run.stage = 2
		m.melds = [{"ids":[18,20,6,16],"kind":"type","name":"BALANCED CROSSFIRE","points":45}]
		m.hands[owner] = [8,17]
		var move: Dictionary = m.best_move(owner)
		var combo: Dictionary = m.evaluate(owner,move.indices)
		assert(move.indices==[0,1] and combo.name=="TRIPLE CROSSFIRE")
		assert(combo.points==75 and combo.base_gain==15,"45 to 75 earns half the 30 point increase")
		m.side = owner
		assert(m.play(owner,[0,1],0))
		assert(m.melds[0].ids==recipe and m.last_play.name=="TRIPLE CROSSFIRE")
		assert(m.guide_pages().any(func(page): return page.title=="TRIPLE CROSSFIRE" and page.family=="type"))
	print("PASS: screenshot recipe, alternative damage types, multiplicity rejection, Romero, both-player AI/hints, half extension, last play and guide")
	quit()
