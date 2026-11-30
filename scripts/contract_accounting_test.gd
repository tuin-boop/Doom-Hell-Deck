extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
func _initialize() -> void:
	for id in [23,146,147,148,149]:
		for owner in 2:
			var m=Meld.new()
			m.next_round()
			m.support.pending=false
			m.progression.active=false
			m.boss=-1
			m.modifier=-1
			m.relic=-1
			m.support.slots[owner]=[id]
			m.round_scores[owner]=100
			m.scores[owner]=100
			m.support.apply_contract(m)
			assert(m.scores[owner]==80 and m.round_scores[owner]==80,"Contract must deduct its fee from both totals")
			m.support.apply_contract(m)
			assert(m.scores[owner]==80 and m.round_scores[owner]==80,"No repeated fee in the same round")
			m.side=owner
			m.hands[owner]=[0,0]
			var expected: Dictionary=m.evaluate(owner,[0,1])
			assert(m.play(owner,[0,1],-1))
			assert(m.scores[owner]==80+expected.gain and m.round_scores[owner]==80+expected.gain)
			var before: int=m.scores[owner]
			m.next_round()
			assert(m.scores[owner]==before-20 and m.round_scores[owner]==-20,"Contract charges again on the next round")
			m.support.apply_contract(m)
			assert(m.scores[owner]==before-20)
	print("PASS: both-player Contract and all four variants pay both score totals once per round; previews, plays and next-round costs remain consistent")
	quit()
