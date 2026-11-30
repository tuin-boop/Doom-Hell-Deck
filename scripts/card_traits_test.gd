extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
const Traits = preload("res://scripts/card_traits.gd")
func clean():
	var m = Meld.new()
	m.next_round()
	m.support.pending = false
	m.support.slots = [[],[]]
	m.modifier = -1
	m.relic = -1
	m.boss = -1
	m.passive_joker = [-1,-1]
	m.enhancements.clear()
	return m

func _initialize() -> void:
	assert(Meld.pattern([21,19,21]).name=="SPIDER DOMINION")
	assert(Meld.pattern([21,19,21,19]).points==50)
	assert(Meld.pattern([21,19,19]).get("name","")!="SPIDER DOMINION")
	for owner in 2:
		for mark in 5:
			var m = clean()
			var special := Traits.make_card(0,mark,0)
			assert(Meld.card_data(special).name==Meld.card_data(0).name)
			m.hands[owner] = [special,0]
			m.side = owner
			var state: int = m.random.state
			var preview: Dictionary = m.evaluate(owner,[0,1])
			var expected: int = [14,18,10,7,10][mark]
			assert(preview.gain==expected,"Wrong copy bonus / curse")
			assert(m.random.state==state and m.round_scores==[0,0],"Preview must not commit effects")
			assert(m.play(owner,[0,1],-1))
			assert(m.round_scores[owner]==expected)
			assert(m.round_scores[1-owner]==(4 if mark==4 else 0))
			assert(m.melds[0].ids[0]==special,"Table must retain this copy's effect")
			m.hands[1-owner] = [0]
			var extension: Dictionary = m.evaluate(1-owner,[0])
			assert(extension.gain==10 and extension.opponent_gain==0,"Old table effects must not retrigger")
		var m = clean()
		m.hands[owner] = [Traits.make_card(0,1,0)]
		m.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
		assert(m.evaluate(owner,[0]).gain==10,"Amethyst only rewards a new combo")
		# A marked copy still completes exact teams and ordinary same-monster pairs.
		m.melds.clear()
		m.hands[owner] = [21,Traits.make_card(19,0,0),21]
		assert(m.evaluate(owner,[0,1,2]).name=="SPIDER DOMINION")
		assert(m.best_move(owner).indices.size()==3)
		# Prismatic changes damage type only; identities and Joker checks remain printed.
		m.hands[owner] = [Traits.make_card(2,2,0),0,7]
		var flush: Dictionary = m.evaluate(owner,[0,1,2])
		assert(flush.prism_type=="FIRE" and flush.points==20)
		assert(Meld.card_data(m.hands[owner][0]).type=="MELEE")
		m.side = owner
		assert(m.play(owner,[0,1,2],-1))
		m.hands[1-owner] = [18,3]
		assert(m.evaluate(1-owner,[0]).points==40)
		assert(m.evaluate(1-owner,[1]).is_empty(),"An existing Prism Flush cannot switch types")
		m.melds.clear()
		m.hands[owner] = [Traits.make_card(8,2,0),1,2,5,7]
		assert(m.evaluate(owner,[0,1,2,3,4]).kind=="rainbow","Prism retains original type outside Flushes")
		m.hands[owner] = [Traits.make_card(0,0,0),0]
		m.support.slots[owner] = [27] # pair-count Joker must see both as Imps
		assert(m.evaluate(owner,[0,1]).gain==20)
	# Stage 1 stays ordinary. Stage 2+ never grows past four specials.
	var deck = clean()
	deck.run.enabled = true
	deck.match_powers = true
	var tally := [0,0,0,0,0]
	for stage in [1,2,8]:
		deck.run.stage = stage
		for sample in 200:
			deck.next_round()
			for owner in 2:
				var cards: Array = deck.draw_pile(owner)+deck.hands[owner]
				var marked: Array = cards.filter(func(id): return Traits.kind(id)>=0)
				assert(cards.size()==69 and cards.count(-1)==1)
				assert(marked.size()==0 if stage==1 else marked.size() in [3,4])
				assert(deck.enhancements.is_empty(),"Run traits must not enhance an entire species")
				for id in deck.POOL: assert(Traits.bases(cards).count(id)==4)
				for id in marked:
					assert(marked.count(id)==1)
					tally[Traits.kind(id)] += 1
	assert(tally[0]+tally[1]+tally[2]>tally[3]+tally[4])
	assert(tally.all(func(n): return n>0))
	# Existing Variant saves preserve full tokens in hand, stock, table and discard.
	var saved: Dictionary = deck.run.snapshot(deck,deck.run.MELD_KEYS)
	var cfg := ConfigFile.new()
	cfg.set_value("test","state",saved)
	assert(cfg.save("user://card_traits_test.cfg")==OK)
	var loaded := ConfigFile.new()
	assert(loaded.load("user://card_traits_test.cfg")==OK)
	var restored = clean()
	deck.run.restore(restored,loaded.get_value("test","state"),deck.run.MELD_KEYS)
	assert(restored.stock==deck.stock and restored.hands==deck.hands)
	print("PASS: Spider Dominion, both-player copy scoring, preview isolation, locked Prism Flushes, Joker identity, 600 round decks, rarity and save roundtrip. Trait counts: ",tally)
	quit()
