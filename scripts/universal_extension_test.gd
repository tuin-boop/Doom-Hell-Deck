extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
const Traits = preload("res://scripts/card_traits.gd")
func clean(owner: int):
	var m = Meld.new()
	m.next_round()
	m.support.pending = false
	m.support.slots = [[],[]]
	m.modifier = -1
	m.relic = -1
	m.boss = -1
	m.passive_joker = [-1,-1]
	m.enhancements.clear()
	m.side = owner
	return m
func _initialize() -> void:
	var cases := [
		[[19,19],[21],"MOTHER'S BROOD",35,12],
		[[15,2],[7,6],"WALKING ARSENAL",35,12],
		[[1,2,5],[0],"WALKING ARSENAL",35,7],
		[[0,0],[2,2],"TWO PAIRS",25,7],
		[[4,4],[1],"DEAD MAN'S ESCORT",35,12]
	]
	for owner in 2:
		for item in cases:
			var m = clean(owner)
			var old: Dictionary = m.card_pattern(owner,item[0],"")
			old.ids = item[0].duplicate()
			m.melds = [old]
			m.hands[owner] = item[1].duplicate()
			var indices: Array = range(item[1].size())
			var combo: Dictionary = m.evaluate(owner,indices)
			assert(not combo.is_empty(),str(item))
			assert(combo.points==item[3] and combo.base_gain==item[4],str(combo))
			assert(m.best_move(owner).indices.size()>0,"AI and hints must find evolution")
			assert(m.play(owner,indices,0))
			assert(m.melds[0].ids==item[0]+item[1],"Every old card must remain")
			assert(m.melds[0].points==item[3] and m.round_scores[owner]==item[4])
		var m = clean(owner)
		m.melds = [{"ids":[19,19],"kind":"set","name":"PAIR","points":35}]
		m.hands[owner] = [21]
		assert(m.evaluate(owner,[0]).is_empty(),"Equal base value cannot extend")
		m.melds[0].points = 60
		assert(m.evaluate(owner,[0]).is_empty(),"Lower base value cannot extend")
		m.melds[0].points = 10
		m.hands[owner] = [8]
		assert(m.evaluate(owner,[0]).is_empty(),"Cannot drop old cards to make a new combo")
		# A Prismatic Flush can evolve using printed identities, without changing its adopted Flush type.
		var prism: int = Traits.make_card(2,2,0)
		m.melds = [{"ids":[prism,0,7],"resolved_ids":[2,0,7],"prism_type":"FIRE","kind":"type","name":"PRISM FLUSH","points":20}]
		m.hands[owner] = [2,0,7]
		assert(m.evaluate(owner,[0,1,2]).points==65,"Prism table can evolve into an Army")
		m.melds = [{"ids":[prism,1,3],"resolved_ids":[2,1,3],"prism_type":"BULLET","kind":"type","name":"PRISM FLUSH","points":20}]
		m.hands[owner] = [14]
		assert(m.evaluate(owner,[0]).name=="BALANCED CROSSFIRE","Prism can evolve within the Type category too")
		# Romero stays the monster chosen when first played.
		m.melds = [{"ids":[-1,19],"resolved_ids":[19,19],"kind":"set","name":"PAIR","points":10}]
		m.hands[owner] = [21]
		assert(m.evaluate(owner,[0]).resolved_ids==[19,19,21])
		m.boss = 1
		m.boss_progress = [{},{}]
		assert(m.play(owner,[0],0))
		assert(m.boss_progress[owner].is_empty(),"Evolving into a named team never completes a boss objective")
	print("PASS: universal evolution, both players, AI/hints, half delta, full table values, retained cards, equal/lower rejection, Prism and Romero")
	quit()
