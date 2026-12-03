extends SceneTree
const Meld=preload("res://scripts/hell_meld.gd")

func _initialize() -> void:
	var m=Meld.new()
	m.next_round()
	m.support.pending=false
	m.support.slots=[[],[]]
	m.progression.active=false
	m.round_intro=false
	m.modifier=-1
	m.relic=-1
	m.boss=-1
	m.passive_joker=[-1,-1]
	m.enhancements.clear()
	m.cheat_hints=true
	# Every former Desertic/Bog Dweller pairing loses the arbitrary shortcut.
	for desert in [1,3,15,21]:
		for bog in [4,2,14,9]:
			assert(Meld.pattern([desert,bog]).is_empty())
	for owner in 2:
		m.side=owner
		m.hands[owner]=[1,2]
		m.melds=[]
		var before: Array=[m.hands.duplicate(true),m.scores.duplicate(),m.turns.duplicate()]
		assert(m.evaluate(owner,[0,1]).is_empty())
		var best=m.best_move(owner)
		assert(best.indices.is_empty() and best.legal.is_empty() and best.all.is_empty())
		assert(not m.play(owner,[0,1],-1))
		assert(before==[m.hands,m.scores,m.turns])
	assert(Meld.pattern([1,1]).points==10)
	assert(Meld.pattern([19,21]).name=="ROOT AND SAND")
	assert(Meld.pattern([0,8,2,19]).name=="FOUR REALMS")
	assert(Meld.pattern([0,8,2,19]).points==35)
	assert(Meld.pattern([0,8,2,19,1]).name=="GRAND ALLIANCE")
	assert(Meld.pattern([0,8,2,19,1]).points==65)
	assert(not str(m.guide_pages()).contains("BORDER GUARD"))
	var quiz=preload("res://scripts/learning_menu.gd").new()
	quiz.sandbox=m
	quiz.build_bank()
	assert(not str(quiz.bank).contains("BORDER GUARD"))
	assert(quiz.recipe_for("FOUR REALMS").contains("exactly four cards"))
	print("PASS: all 16 former pairs rejected, both seats/AI/God hints and failed-play state, matching pairs/remaining alliances, guide and quiz")
	quit()
