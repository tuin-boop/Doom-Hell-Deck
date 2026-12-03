extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
const Advisor = preload("res://scripts/god_advisor.gd")
func fresh():
	var m = Meld.new()
	m.next_round()
	m.support.pending = false
	m.support.slots = [[],[]]
	m.modifier = -1
	m.relic = -1
	m.passive_joker = [-1,-1]
	m.boss = 0
	m.boss_progress = [{"run":true},{}]
	m.round_intro = false
	m.banner_age = 99
	m.break_age = 99
	m.draw_flights.clear()
	m.side = 0
	m.cheat_hints = true
	m.hands[0] = [0,0,6,18]
	m.round_scores = [200,205]
	m.enhancements.clear()
	return m
func _initialize() -> void:
	var m = fresh()
	var move: Dictionary = m.best_move(0)
	assert(move.indices==[0,1],"A 10-point Set protects more round score than a 35-point team here")
	assert(move.plan.boss_goal and move.plan.protected_percent==15)
	assert(move.all.any(func(option): return option.gain>move.plan.gain),"Highest score and best advice must be distinct")
	m.boss_progress[0].set = true
	move = m.best_move(0)
	assert(m.evaluate(0,move.indices).kind=="team","Completed boss goals must not get the completion bonus again")
	m = fresh()
	m.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
	m.hands[0] = [0]
	m.break_used[0] = true
	move = m.best_move(0)
	assert(not move.plan.boss_goal and "does not complete boss goals" in move.plan.reason)
	m = fresh()
	m.turns = [9,10]
	m.round_scores = [300,305]
	m.boss_progress[1] = {"set":true,"run":true}
	move = m.best_move(0)
	assert("PROJECTED ROUND WIN" in move.plan.reason,"May choose a stronger Overcharge plan when its fee still leaves a round win")
	assert(not "HAND SETUP" in move.plan.reason,"Final turn must not value hoarding cards")
	m = fresh()
	m.boss = -1
	m.round_scores = [0,0]
	var ordinary := {"gain":10,"opponent_gain":0,"extension":false,"kind":"set"}
	var leech := {"gain":10,"opponent_gain":4,"extension":false,"kind":"set"}
	Advisor.assess(m,ordinary)
	Advisor.assess(m,leech)
	assert(ordinary.value>leech.value and "OPPONENT +4" in leech.reason)
	m.hands[0] = [0,0,15,14,14]
	move = m.best_move(0)
	var pairs: Dictionary = {}
	for option in move.all:
		if option.indices==[0,1]: pairs.imp = option
		if option.indices==[3,4]: pairs.spectre = option
	assert(pairs.imp.value>pairs.spectre.value,"Prefer the equal-scoring pair that keeps Not Alone available")
	m = fresh()
	m.melds = [{"ids":[0,1,2,5,8],"kind":"rainbow","name":"GRAND ALLIANCE","points":65}]
	m.hands[0] = [0,0]
	var state: Dictionary = m.run.snapshot(m,m.run.MELD_KEYS)
	var stats: Array = m.support.stats.duplicate(true)
	var rng_state: int = m.random.state
	move = m.best_move(0)
	assert(move.indices.is_empty() and move.legal.is_empty(),"Break plan must never masquerade as a legal extension")
	assert(move.plan.action=="break" and move.plan.boss_goal and move.plan.fee==10)
	assert("BREAK THE TABLE FIRST" in move.plan.reason)
	assert(m.run.snapshot(m,m.run.MELD_KEYS)==state and m.support.stats==stats and m.random.state==rng_state,"Advice is a pure, RNG-safe preview")
	var expected: Dictionary = move.plan.duplicate(true)
	m.hands[1] = [8,8,8,8]
	m.stock.reverse()
	move = m.best_move(0)
	assert(move.plan==expected,"Advice must not peek at hidden CPU cards or deck order")
	m.break_used[0] = true
	assert(m.best_move(0).plan.is_empty(),"Do not suggest an unavailable Break")
	print("PASS: boss penalty-aware ranking, completed goals, extension exclusion, final-turn win, net opponent points, hand setup, legal Break plans, no state/RNG mutation or hidden-card peeking")
	quit()
