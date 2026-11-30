extends SceneTree
const Powers = preload("res://scripts/extra_powers.gd")
func _initialize() -> void: run.call_deferred()
func setup(m,owner: int) -> void:
	m.support.pending=false
	m.progression.active=false
	m.round_intro=false
	m.round_over=false
	m.side=owner
	m.draw_flights.clear()
	m.banner_age=99
	m.break_age=99
	m.power_fx_age=99
	m.round_scores=[100,100]
	m.scores=[100,100]
	m.modifier=-1
	m.relic=-1
	m.boss=-1
	m.support.slots=[[],[]]
	m.passive_joker=[-1,-1]
	m.melds=[]
	m.overcharge_used=[false,false]
	m.overcharge_ready=[false,false]
	m.reload_used=[false,false]
func run() -> void:
	var g=load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	var m=g.hell_meld
	m.start(g)
	g.modal="hell_meld"
	for owner in 2:
		setup(m,owner)
		m.hands[owner]=[0,0,0,0]
		var turns: Array=m.turns.duplicate()
		assert(Powers.activate(m,owner,0))
		assert(m.round_scores[owner]==92 and m.scores[owner]==92)
		assert(m.turns==turns and m.side==owner and m.overcharge_ready[owner])
		var combo: Dictionary=m.evaluate(owner,[0,1,2,3],-1)
		assert(combo.overcharge_bonus==30,"60 base gains 30, with no old +15 cap")
		assert(m.overcharge_ready[owner],"Scoring previews never consume the charge")
		m.melds=[{"ids":[0,0],"resolved_ids":[0,0],"kind":"set","name":"IMP DUO","points":10}]
		var extension: Dictionary=m.evaluate(owner,[0],0)
		assert(extension.overcharge_bonus==0 and m.overcharge_ready[owner])
		m.melds=[]
		m.power_fx_age=99
		assert(m.play(owner,[0,1,2,3],-1))
		assert(not m.overcharge_ready[owner] and m.announcement.overcharge_bonus==30)
		m.side=owner
		m.banner_age=99
		assert(not Powers.activate(m,owner,0),"Once per round")
		setup(m,owner)
		m.hands[owner]=[0]
		m.stock=[1,2,3]
		m.cpu_stock=[1,2,3]
		m.melds=[{"ids":[0,0],"kind":"set","name":"IMP DUO","points":10}]
		var table: Array=m.melds.duplicate(true)
		turns=m.turns.duplicate()
		assert(Powers.activate(m,owner,1))
		assert(m.hands[owner]==[0,3,2] and m.draw_pile(owner)==[1])
		assert(m.melds==table and m.side==owner and m.turns==turns)
		assert(m.draw_flights.size()==2 and m.reload_used[owner])
		m.draw_flights.clear()
		m.power_fx_age=99
		assert(not Powers.activate(m,owner,1))
		setup(m,owner)
		m.hands[owner]=[0,0]
		m.stock=[0,0,0,0,0,0]
		m.cpu_stock=[0,0,0,0,0,0]
		assert(Powers.activate(m,owner,0))
		m.power_fx_age=99
		assert(Powers.activate(m,owner,1))
		var mixed: Dictionary=m.evaluate(owner,[0,1,2,3],-1)
		assert(mixed.overcharge_bonus==15,"Only two of four identical Imps were charged: 60 base gives +15")
		assert(m.evaluate(owner,[2,3],-1).overcharge_bonus==0,"Identical new copies never inherit the charge")
		m.draw_flights.clear()
		m.power_fx_age=99
		assert(m.discard_selected(owner,[0]))
		assert(m.evaluate(owner,[0,1,2,3],-1).overcharge_bonus==7,"Replacement stays ordinary; one original of four remains")
		m.draw_flights.clear()
		m.power_fx_age=99
		assert(m.draw_one(owner))
		assert(m.overcharge_cards[owner].count(true)==1 and not m.overcharge_cards[owner][-1],"Draw / Pass cannot charge extra cards")
	setup(m,0)
	m.hands[0]=[5,0,0]
	assert(Powers.activate(m,0,0))
	m.hands[0].append(0)
	Powers.sync(m,0)
	m.sort_hand("value")
	assert(m.overcharge_cards[0].count(true)==3)
	assert(m.evaluate(0,[0,1,2],-1).overcharge_bonus==10,"Sorting retains the two charged Imps and the uncharged identical new copy")
	setup(m,0)
	m.hands[0]=[0,0,0,0]
	m.cheat_hints=true
	var ready_before: Array=m.overcharge_ready.duplicate()
	var cards_before: Array=m.overcharge_cards.duplicate(true)
	var scores_before: Array=m.round_scores.duplicate()
	var advice: Dictionary=m.best_move(0)
	assert(advice.plan.action=="overcharge" and advice.plan.overcharge_bonus==30,"God recommends profitable activation and includes its fee")
	assert(m.overcharge_ready==ready_before and m.overcharge_cards==cards_before and m.round_scores==scores_before,"Advisor power previews restore all live state")
	m.overcharge_ready[0]=true
	m.overcharge_cards[0]=[false,false,true,true]
	var variants: Dictionary=m.best_move(0)
	assert(variants.all.any(func(option): return option.indices==[2,3] and option.overcharge_bonus==5),"Search includes charged copies even when identical uncharged cards come first")
	setup(m,0)
	m.round_scores[0]=7
	assert(not Powers.activate(m,0,0))
	m.round_scores[0]=100
	m.stock=[0]
	assert(not Powers.activate(m,0,1))
	assert(not Powers.activate(m,1,0),"Cannot activate on the opponent's turn")
	m.overcharge_used=[true,true]
	m.overcharge_ready=[true,true]
	m.reload_used=[true,true]
	var keys: Array=m.run.MELD_KEYS
	assert(keys.has("overcharge_ready") and keys.has("overcharge_used") and keys.has("reload_used"))
	assert(keys.has("overcharge_cards"))
	m.next_round()
	assert(m.overcharge_used==[false,false] and m.overcharge_ready==[false,false] and m.reload_used==[false,false])
	m.run.enabled=false
	print("PASS: both owners, uncapped 50%, preview isolation, extension exclusion, payment, reload/table/turn preservation, stock limits, persistence fields and round reset")
	quit()
