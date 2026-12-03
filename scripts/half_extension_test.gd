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
	for owner in 2:
		var m = clean(owner)
		m.hands[owner] = [0,0]
		assert(m.evaluate(owner,[0,1]).gain==10,"New combinations retain full base points")
		m.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
		var preview: Dictionary = m.evaluate(owner,[0])
		assert(preview.points==30 and preview.base_gain==10 and preview.gain==10)
		assert(m.play(owner,[0],0))
		assert(m.melds[0].points==30 and m.round_scores[owner]==10)
		m.hands[1-owner] = [0]
		var next: Dictionary = m.evaluate(1-owner,[0])
		assert(next.points==60 and next.base_gain==15,"Use full table value for the next extension")
		var bonus = clean(owner)
		bonus.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
		bonus.hands[owner] = [Traits.make_card(0,0,0)]
		bonus.modifier = 1
		bonus.relic = 0
		bonus.passive_joker[owner] = 1
		bonus.upgrades[owner].set = 2
		bonus.support.slots[owner] = [21]
		preview = bonus.evaluate(owner,[0])
		assert(preview.base_gain==10 and preview.round_bonus==8 and preview.relic_bonus==15)
		assert(preview.power_bonus==18 and preview.card_bonus==4 and preview.support_bonus==10)
		assert(preview.gain==65,"Only base is halved; every bonus remains full")
		assert(bonus.play(owner,[0],0) and bonus.round_scores[owner]==65,"Commit matches preview")
		var odd = clean(owner)
		odd.melds = [{"ids":[2,20,2],"kind":"team","name":"PAIN SANDWICH","points":35}]
		odd.hands[owner] = [2]
		assert(odd.evaluate(owner,[0]).gain==7,"Odd base increases round down")
		var arsenal = clean(owner)
		arsenal.melds = [{"ids":[0,8,2,19],"kind":"rainbow","name":"FOUR REALMS","points":35}]
		arsenal.hands[owner] = [15]
		preview = arsenal.evaluate(owner,[0])
		assert(preview.points==65 and preview.gain==15)
	print("PASS: both-player half-base extensions, full new-play scores, full table values, consecutive extensions, full bonuses, preview/commit parity, odd rounding and Arsenal-to-Grand Alliance")
	quit()
