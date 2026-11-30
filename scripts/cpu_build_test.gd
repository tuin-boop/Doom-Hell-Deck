extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
const Build = preload("res://scripts/cpu_build.gd")
func fresh():
	var m=Meld.new()
	m.next_round()
	m.run.enabled=true
	m.run.stage=4
	m.support.pending=false
	m.support.slots=[[],[0,2,13,14,25]]
	m.family_plays=[{},{"team":100,"set":2}]
	m.upgrades=[{},{}]
	m.hands[1]=[0,0,2,5]
	m.random.seed=410
	m.profile.ensure_loaded()
	m.profile.highest_stage=4
	return m
func _initialize() -> void:
	var m=fresh()
	for tier in 3:
		m.profile.highest_stage=[1,2,4][tier]
		m.progression.credits[1]=m.progression.pack_cost(2,tier)
		var before: int=m.upgrades[1].values().reduce(func(a,b): return a+b,0)
		assert(Build.combo(m,1))
		var after: int=m.upgrades[1].values().reduce(func(a,b): return a+b,0)
		assert(after-before==tier+1 and m.progression.credits[1]==0,"Same pack price, unlock and +5/+10/+15 reward")
	m.profile.highest_stage=1
	assert(Build.tier(m,2,100)==0,"CPU cannot bypass the player's permanent tier unlocks")
	m.profile.highest_stage=4
	m.upgrades[1]={}
	for shop in 20:
		m.progression.credits[1]=m.progression.pack_cost(2,2)
		assert(Build.combo(m,1))
	assert(m.upgrades[1].get("team",0)>=9,"CPU can stack at least +45 on named teams across legendary packs")
	var slots: Array=m.support.slots.duplicate(true)
	var stats: Array=m.support.stats.duplicate(true)
	var editions: Array=m.support.editions.duplicate(true)
	var levels: Array=m.support.edition_levels.duplicate(true)
	var turns: Array=m.turns.duplicate()
	var rng_before: int=m.random.state
	Build.value(m,1)
	Build.candidate_value(m,1,12,2,0)
	Build.edition_potential(m,1)
	assert(m.support.slots==slots and m.support.stats==stats and m.support.editions==editions and m.support.edition_levels==levels and m.turns==turns and m.random.state==rng_before,"Build previews cannot mutate progress, RNG or editions")
	var first: float=Build.value(m,1)
	m.hands[0]=[8,8,8,8]
	m.stock.reverse()
	assert(is_equal_approx(first,Build.value(m,1)),"Build values must not inspect the rival's hand or future draw order")
	m.support.slots[1]=[23]
	var contract_value: float=Build.value(m,1)
	m.support.slots[1]=[0]
	assert(Build.value(m,1)>contract_value,"Contract's recurring 20-point cost must be included in shop decisions")
	m.support.slots[1]=[0]
	m.family_plays[1]={"team":100}
	m.upgrades[1]={"team":9}
	assert(Build.pick(m,1,[30,14,0])==14,"Joker selection follows an established named-team strategy")
	m.support.slots[1]=[14]
	m.support.editions[1]={14:2}
	m.support.edition_levels[1]={14:1}
	m.progression.credits[1]=m.progression.pack_cost(1,2)
	assert(Build.edition(m,1) and m.progression.credits[1]==0)
	assert(m.support.edition_of(1,14)==2 and m.support.edition_level(1,14)==2,"Edition pack chooses a beneficial repeat instead of an arbitrary replacement")
	m.support.slots[1]=[12,14,0]
	var old: float=Build.value(m,1)
	Build.reorder(m,1)
	assert(Build.value(m,1)>=old and m.support.slots[1].find(12)>0,"Mime gets a useful Joker to its left")
	m=fresh()
	for shop in 4:
		m.progression.credits[1]=40
		var old_units: int=m.upgrades[1].values().reduce(func(a,b): return a+b,0)
		m.progression.cpu_shop(m)
		var new_units: int=m.upgrades[1].values().reduce(func(a,b): return a+b,0)
		assert(new_units-old_units==3,"At most one legendary combo pack per shop")
		assert(m.progression.credits[1]>=0 and m.support.slots[1].size()<=m.slot_limit())
		for id in m.support.slots[1]: assert(m.support.edition_level(1,id)<=4)
	print("PASS: tier/cost parity, legendary +45 stacking, history/build affinity, repeat editions, Mime order, one pack per type, budget/slot caps, isolated previews and no hidden-card peeking")
	quit()
