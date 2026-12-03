extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
func fresh(owner: int):
	var m = Meld.new()
	m.next_round()
	m.support.pending = false
	m.support.slots = [[],[]]
	m.progression.active = false
	m.boss = -1
	m.modifier = -1
	m.relic = -1
	m.passive_joker = [-1,-1]
	m.enhancements.clear()
	m.side = owner
	m.turns = [9,9]
	m.draw_flights.clear()
	m.banner_age = 99
	m.hands[owner] = [0]
	m.stock = [8,0]
	m.melds = [{"ids":[1,2,5],"kind":"run","name":"MONSTER MARCH","points":20}]
	return m
func _initialize() -> void:
	assert(Meld.pattern([19,19,21]).name=="MOTHER'S BROOD")
	assert(Meld.pattern([19,21,19]).points==35)
	assert(Meld.pattern([21,19,21]).name=="SPIDER DOMINION")
	for owner in 2:
		var m = fresh(owner)
		assert(m.FinalPlay.label(m,owner)=="LAST DRAW")
		assert(m.draw_one(owner))
		assert(m.last_draw_used[owner] and not m.last_draw_used[1-owner])
		assert(m.turns==[9,9] and m.side==owner and not m.round_over and m.melds.is_empty())
		assert(m.hands[owner]==[0,0,8] and m.draw_flights.size()==2)
		assert(not m.draw_one(owner),"Do not finish while Last Draw is animating")
		m.draw_flights.clear()
		assert(m.FinalPlay.has_play(m,owner) and m.FinalPlay.label(m,owner)=="FINISH TURN")
		assert(m.FinalPlay.can_press(m,owner),"The player chooses whether to play or finish")
		assert(m.play(owner,[0,1],-1))
		assert(m.turns[owner]==10 and m.side==1-owner and not m.round_over)
		# The other player also receives a Last Draw before the round can settle.
		m.hands[1-owner] = [1]
		m.stock = [1,1]
		m.draw_flights.clear()
		assert(m.draw_one(1-owner))
		assert(m.turns[1-owner]==9 and not m.round_over and m.side==1-owner)
		m.draw_flights.clear()
		assert(m.play(1-owner,[0,1],-1))
		assert(m.round_over and m.turns==[10,10])
		var exhausted = fresh(owner)
		exhausted.stock.clear()
		exhausted.hands[owner] = [8]
		assert(exhausted.draw_one(owner) and not exhausted.round_over)
		assert(exhausted.FinalPlay.label(exhausted,owner)=="FINISH TURN")
		assert(exhausted.draw_one(owner) and exhausted.turns[owner]==10)
		assert("Final turn finished" in exhausted.message)
		var discard = fresh(owner)
		discard.last_draw_used[owner] = true
		discard.melds.clear()
		discard.hands[owner] = [1,8,7]
		discard.stock = [1,1]
		assert(not discard.FinalPlay.has_play(discard,owner))
		assert(discard.discard_selected(owner,[1,2]))
		discard.draw_flights.clear()
		assert(discard.FinalPlay.has_play(discard,owner),"Discard invalidates the no-combo cache")
		assert(discard.side==owner and discard.turns[owner]==9)
		var saved: Dictionary = discard.run.snapshot(discard,discard.run.MELD_KEYS)
		var restored = fresh(owner)
		discard.run.restore(restored,saved,discard.run.MELD_KEYS)
		assert(restored.last_draw_used==discard.last_draw_used and restored.draw_one(owner))
		assert(restored.turns[owner]==10,"Can finish with a legal combo after loading a saved run")
		discard.next_round()
		assert(discard.last_draw_used==[false,false])
	print("PASS: both-side Last Draw, optional final play or finish, animation guard, legal-hand finish after save/load, scoring/round end, empty stock, discards and reset")
	quit()
