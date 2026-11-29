extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
func _initialize() -> void:
	for recipe in [[15,14,14],[14,15,14],[14,14,15]]:
		var combo: Dictionary = Meld.pattern(recipe)
		assert(combo.name=="NOT ALONE" and combo.kind=="team" and combo.points==35)
	assert(Meld.pattern([15,15,14]).get("name","")!="NOT ALONE","Two Spectres are required")
	assert(Meld.pattern([15,2,2]).get("name","")!="NOT ALONE","Pinkies are not Spectres")
	assert(Meld.pattern([15,14,14,14]).points==50)
	for owner in 2:
		var m = Meld.new()
		m.next_round()
		m.support.pending = false
		m.support.slots = [[],[]]
		m.passive_joker = [-1,-1]
		m.modifier = -1
		m.relic = -1
		m.boss = -1
		m.enhancements.clear()
		m.hands[owner] = [15,14,14]
		var move: Dictionary = m.best_move(owner)
		assert(m.evaluate(owner,move.indices).name=="NOT ALONE","AI and hints must find the team")
		m.melds = [{"ids":[14,14],"kind":"set","name":"SPECTRE DUO","points":10}]
		m.hands[owner] = [15]
		var extension: Dictionary = m.evaluate(owner,[0])
		assert(extension.name=="NOT ALONE" and extension.base_gain==12)
		m.side = owner
		assert(m.play(owner,[0],0))
		assert(m.last_play.name=="NOT ALONE" and m.last_play.kind=="team")
		assert(m.guide_pages().any(func(page): return page.title=="NOT ALONE" and page.family=="team" and page.ids==[14,15,14]))
	assert(Meld.pattern([15,14,-1]).name=="NOT ALONE","Romero may fill the missing Spectre")
	print("PASS: Not Alone recipe/order/multiplicity, reinforcement, both-player hints and evolution, last combo, Field Guide and Romero")
	quit()
