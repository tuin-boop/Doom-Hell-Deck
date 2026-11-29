extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
func ready_hand(owner: int):
	var m = Meld.new()
	m.next_round()
	m.support.pending = false
	m.progression.active = false
	m.round_intro = false
	m.draw_flights.clear()
	m.sound_cues.clear()
	m.banner_age = 99
	m.side = owner
	m.hands[owner] = [0,2,5,8,19]
	m.stock = [1,3,4,6,7,14,15,16]
	m.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
	return m
func _initialize() -> void:
	for owner in 2:
		for amount in [1,3,5]:
			var m = ready_hand(owner)
			m.support.slots[owner] = [18]
			var before: Array = [m.melds.duplicate(true),m.side,m.turns.duplicate(),m.scores.duplicate(),m.round_scores.duplicate(),m.relic_used.duplicate(),m.drew_this_round.duplicate(),m.support.stats.duplicate(true)]
			var selected: Array = range(amount)
			var removed: Array = m.hands[owner].slice(0,amount)
			assert(m.discard_selected(owner,selected))
			assert(m.hands[owner].size()==5 and m.stock.size()==8-amount)
			assert(m.discarded==removed and m.discard_uses[owner]==1 and m.discard_uses[1-owner]==0)
			assert(m.draw_flights.size()==amount and m.clearing.size()==amount)
			assert(m.sound_cues.filter(func(c): return c.key in ["BL_card1","BL_card3"]).size()==amount)
			assert(before==[m.melds,m.side,m.turns,m.scores,m.round_scores,m.relic_used,m.drew_this_round,m.support.stats],"Discard keeps the table, turn, scores and Draw/Pass triggers unchanged")
			m.draw_flights.clear()
			assert(m.discard_selected(owner,[0]))
			assert(m.discard_uses[owner]==2)
			m.draw_flights.clear()
			var final_hand: Array = m.hands[owner].duplicate()
			var final_stock: Array = m.stock.duplicate()
			assert(not m.discard_selected(owner,[0]))
			assert(m.hands[owner]==final_hand and m.stock==final_stock)
			var saved: Dictionary = m.run.snapshot(m,m.run.MELD_KEYS)
			var restored = ready_hand(owner)
			m.run.restore(restored,saved,m.run.MELD_KEYS)
			assert(restored.discard_uses==m.discard_uses)
			m.next_round()
			assert(m.discard_uses==[0,0])
		var limited = ready_hand(owner)
		limited.stock = [1]
		var original: Array = limited.hands[owner].duplicate()
		for selection in [[],[0,0],[-1],[5],[0,1]]:
			assert(not limited.discard_selected(owner,selection))
			assert(limited.hands[owner]==original and limited.stock==[1] and limited.discard_uses[owner]==0)
		limited.side = 1-owner
		assert(not limited.discard_selected(owner,[0]))
		for mark in [3,4]:
			var locked = ready_hand(owner)
			var negative: int = locked.Traits.make_card(19,mark,0)
			locked.hands[owner] = [0,negative,2]
			var state: Array = [locked.hands.duplicate(true),locked.stock.duplicate(),locked.discarded.duplicate(),locked.discard_uses.duplicate(),locked.turns.duplicate(),locked.scores.duplicate()]
			for selection in [[1],[0,1],[0,1,2]]:
				assert("cannot be discarded" in locked.HandDiscard.issue(locked,owner,selection))
				assert(not locked.discard_selected(owner,selection))
				assert(state==[locked.hands,locked.stock,locked.discarded,locked.discard_uses,locked.turns,locked.scores],"A mixed selection must reject atomically without spending a discard")
			assert(locked.discard_selected(owner,[0,2]))
			assert(locked.hands[owner].has(negative),"The negative copy stays in hand")
		for mark in [0,1,2]:
			var positive = ready_hand(owner)
			positive.hands[owner] = [positive.Traits.make_card(19,mark,0)]
			assert(positive.discard_selected(owner,[0]),"Positive special cards remain discardable")
	var cpu = ready_hand(1)
	cpu.hands[1] = [0,0,-1,8,cpu.Traits.make_card(2,3,0)]
	var pitch: Array = cpu.HandDiscard.cpu_choice(cpu)
	assert(pitch==[3,0],"CPU protects Romero and prefers ordinary singles; cursed cards are never selected")
	assert(cpu.discard_selected(1,pitch))
	cpu = ready_hand(1)
	cpu.hands[1] = [cpu.Traits.make_card(2,3,0),cpu.Traits.make_card(19,4,1),-1]
	assert(cpu.HandDiscard.cpu_choice(cpu).is_empty(),"CPU cannot discard either negative trait")
	print("PASS: both-side one-for-one replacements, one/many/all selections, two-use limit/reset/save, animation/sounds, unchanged table/turn/scores/triggers, invalid selections, deck shortage and CPU choice")
	quit()
