extends RefCounted
# Shop estimates use public rules and this owner's history/build, never the rival's hand or stock order.
const Editions = preload("res://scripts/joker_editions.gd")
const SAMPLES := [
	["set",[0],10,true],["type",[1],20,true],
	["rainbow",[1,8,2,5],35],
	["set",[4,1,0,10],30],["set",[4,1,0,10,5],45],
	["set",[0,0],10],["set",[1,1,1],30],["set",[2,2],10],
	["pairs",[0,0,2,2],25],["pairs",[1,1,1,6,6],45],
	["type",[0,7,18],20],["type",[1,3,15],20],["type",[5,6,19],20],
	["type",[4,2,14],20],["type",[10,11,17],20],
	["run",[0,2,5],20],["run",[1,3,19,17],40],
	["rainbow",[0,1,2,5],35],["rainbow",[0,1,2,5,8],65]]
static func samples(m) -> Array:
	var result: Array=SAMPLES.duplicate(true)
	for team in m.TEAMS: result.append(["team",team.ids,35])
	return result
static func value(m,owner: int) -> float:
	var total := 0.0
	var weights := 0.0
	var old_turn: int=m.turns[owner]
	for sample in samples(m):
		var family: String=sample[0]
		var weight: float=1.0+minf(40,m.family_plays[owner].get(family,0))*0.2+minf(12,m.upgrades[owner].get(family,0))*0.15
		# Normalize numerous named recipes so they don't outweigh whole other families by count.
		if family=="team": weight/=maxi(1,m.TEAMS.size())/2.0
		for extension in [false,true]:
			if sample.size()>3 and sample[3] and not extension: continue
			for final_turn in [false,true]:
				m.turns[owner]=9 if final_turn else 3
				var w: float=weight*(0.1 if final_turn else 0.9)*(0.35 if extension else 0.65)
				var base: int=int(sample[2])+5*int(m.upgrades[owner].get(family,0))
				var score: Dictionary=m.support.score(m,owner,sample[1],{"kind":family,"gain":base},extension,false)
				total+=(score.gain-base)*w
				weights+=w
	m.turns[owner]=old_turn
	var result: float=total/maxf(1,weights)
	for id in m.support.slots[owner]:
		if not m.support.is_active(id): continue
		match m.support.effect_id(id):
			310:
				# Three +15 wishes across an estimated five scoring plays next round.
				if int(m.support.stats[owner].get("round_plays",0))>=3: result+=9.0
			340:
				# A future third-play reward still has shop value before it is ready.
				if int(m.support.stats[owner].get("round_plays",0))!=2: result+=2.0
			320:
				# Allow for a future draw/new-combo cycle when Torch is unlit.
				if not m.support.stats[owner].get("torch_ready",false): result+=6.0
			23:
				var plays: float=m.progression.recap.plays[owner]
				var draws: float=m.progression.recap.draws[owner]
				var expected_plays: float=clampf(10*plays/maxf(1,plays+draws),2,8) if plays+draws>0 else 5.0
				result-=20.0/expected_plays # Contract's +6 is not free: include its recurring round fee.
			11: result+=2.0 # Fire growth has value before the first activation.
			5: result+=1.5+minf(20,m.family_plays[owner].get("run",0))*0.1
			18: result+=2.0 # An extra draw cannot be measured as an immediate scoring bonus.
			26: result+=2.0
			1: result+=2.0 if not m.enhancements.is_empty() else 0.0
	return result
static func candidate_value(m,owner: int,id: int,edition := 0,slot := -1) -> float:
	var old: Array=m.support.slots[owner]
	var editions: Dictionary=m.support.editions[owner]
	var levels: Dictionary=m.support.edition_levels[owner]
	m.support.slots[owner]=old.duplicate()
	m.support.editions[owner]=editions.duplicate()
	m.support.edition_levels[owner]=levels.duplicate()
	if slot<0: m.support.slots[owner].append(id)
	else: m.support.slots[owner][slot]=id
	m.support.editions[owner][id]=edition
	m.support.edition_levels[owner][id]=1
	var result := value(m,owner)
	m.support.slots[owner]=old
	m.support.editions[owner]=editions
	m.support.edition_levels[owner]=levels
	return result
static func pick(m,owner: int,choices: Array) -> int:
	var best: int=choices[0]
	var highest := -INF
	for id in choices:
		var score := candidate_value(m,owner,id)
		if score>highest: highest=score; best=id
	return best
static func tier(m,kind: int,budget: int) -> int:
	m.profile.ensure_loaded()
	for choice in [2,1,0]:
		if m.run.enabled and m.profile.highest_stage<[1,2,4][choice]: continue
		if m.progression.pack_cost(kind,choice)<=budget: return choice
	return -1
static func combo(m,owner: int) -> bool:
	var p=m.progression
	var chosen_tier := tier(m,2,p.credits[owner])
	if chosen_tier<0: return false
	var pool: Array=m.FAMILIES.duplicate()
	var choices: Array=[]
	for i in 3: choices.append(pool.pop_at(m.random.randi_range(0,pool.size()-1)))
	var best: String=choices[0]
	var highest := -INF
	for family in choices:
		var affinity: float=1+float(m.family_plays[owner].get(family,0))
		for id in m.support.slots[owner]:
			var effect: int=m.support.effect_id(id)
			if (family=="team" and effect==14) or (family=="run" and effect in [5,30]) or (family=="rainbow" and effect==15) or (family=="pairs" and effect==27): affinity+=8
		if affinity>highest: highest=affinity; best=family
	p.credits[owner]-=p.pack_cost(2,chosen_tier)
	m.upgrades[owner][best]=int(m.upgrades[owner].get(best,0))+chosen_tier+1
	return true
static func edition(m,owner: int) -> bool:
	var p=m.progression
	if m.support.slots[owner].is_empty(): return false
	var chosen_tier := tier(m,1,p.credits[owner])
	if chosen_tier<0: return false
	p.credits[owner]-=p.pack_cost(1,chosen_tier)
	var pool: Array=range(1,Editions.DATA.size())
	var choices: Array=[]
	for i in [3,5,8][chosen_tier]: choices.append(pool.pop_at(m.random.randi_range(0,pool.size()-1)))
	var baseline := value(m,owner)
	var best := {"value":baseline+0.001,"id":-1,"edition":0}
	var old_editions: Dictionary=m.support.editions[owner].duplicate()
	var old_levels: Dictionary=m.support.edition_levels[owner].duplicate()
	for id in m.support.slots[owner]:
		for choice in choices:
			if not m.support.can_upgrade(owner,id,choice): continue
			m.support.editions[owner]=old_editions.duplicate()
			m.support.edition_levels[owner]=old_levels.duplicate()
			m.support.upgrade_edition(owner,id,choice)
			var score := value(m,owner)
			if score>best.value: best={"value":score,"id":id,"edition":choice}
			m.support.editions[owner]=old_editions.duplicate()
			m.support.edition_levels[owner]=old_levels.duplicate()
	if best.id<0: return true # An opened pack still costs credits when skipped.
	m.support.upgrade_edition(owner,best.id,best.edition)
	return true
static func reorder(m,owner: int) -> void:
	var best := value(m,owner)
	for a in m.support.slots[owner].size():
		for b in range(a+1,m.support.slots[owner].size()):
			var saved: int=m.support.slots[owner][a]
			m.support.slots[owner][a]=m.support.slots[owner][b]
			m.support.slots[owner][b]=saved
			var score := value(m,owner)
			if score>best+0.001: best=score
			else:
				m.support.slots[owner][b]=m.support.slots[owner][a]
				m.support.slots[owner][a]=saved
static func edition_potential(m,owner: int) -> float:
	var baseline := value(m,owner)
	var best := 0.0
	var editions: Dictionary=m.support.editions[owner]
	var levels: Dictionary=m.support.edition_levels[owner]
	for id in m.support.slots[owner]:
		for choice in range(1,Editions.DATA.size()):
			if not m.support.can_upgrade(owner,id,choice): continue
			m.support.editions[owner]=editions.duplicate()
			m.support.edition_levels[owner]=levels.duplicate()
			m.support.upgrade_edition(owner,id,choice)
			best=maxf(best,value(m,owner)-baseline)
			m.support.editions[owner]=editions
			m.support.edition_levels[owner]=levels
	return best
static func combo_potential(m,owner: int,tier_id: int) -> float:
	var frequencies: Array=[]
	var total := 0.0
	for family in m.FAMILIES:
		var frequency: float=1+float(m.family_plays[owner].get(family,0))
		frequencies.append(frequency)
		total+=frequency
	# All 20 possible three-family offers are equally likely, without peeking at a future roll.
	var expected := 0.0
	var count := 0
	for a in frequencies.size():
		for b in range(a+1,frequencies.size()):
			for c in range(b+1,frequencies.size()):
				expected+=maxf(frequencies[a],maxf(frequencies[b],frequencies[c]))/total
				count+=1
	return expected/maxi(1,count)*5*(tier_id+1)
static func joker_pack(m,owner: int) -> void:
	var p=m.progression
	var chosen_tier := tier(m,0,p.credits[owner])
	while chosen_tier>=0 and m.support.candidate_ids(m,owner,chosen_tier).is_empty(): chosen_tier-=1
	if chosen_tier<0: return
	p.credits[owner]-=p.pack_cost(0,chosen_tier)
	var choices: Array=m.support.draft_offers(m,owner,chosen_tier)
	var best := {"value":value(m,owner)+0.3,"id":-1,"edition":0,"slot":-1}
	for id in choices:
		var rolled := Editions.roll(m.random)
		if m.support.owned_family(owner,id): continue
		var targets: Array=[-1] if m.support.slots[owner].size()<m.slot_limit() else range(m.slot_limit())
		for slot in targets:
			var score := candidate_value(m,owner,id,rolled,slot)
			if score>best.value: best={"value":score,"id":id,"edition":rolled,"slot":slot}
	if best.id<0: return # Skipping costs the same pack price as it does for the player.
	if best.slot>=0: p.trade_pack_joker(m,owner,{"id":best.id,"edition":best.edition},best.slot)
	else:
		m.support.slots[owner].append(best.id)
		m.support.editions[owner][best.id]=best.edition
static func reserved_purchase(m,owner: int) -> bool:
	var p=m.progression
	var held: Dictionary=p.reservations[owner]
	if held.is_empty(): return false
	if m.support.owned_family(owner,held.id):
		p.reservations[owner]={}
		return false
	var baseline:=value(m,owner)
	var best:=baseline+0.3
	var best_slot: int=-2
	var targets: Array=[-1] if m.support.slots[owner].size()<m.slot_limit() else range(m.slot_limit())
	for slot in targets:
		var score:=candidate_value(m,owner,held.id,held.edition,slot)
		if score>best: best=score; best_slot=slot
	if best_slot==-2:
		p.reservations[owner]={}
		return false
	if p.credits[owner]<held.price: return true # Save chips for the chosen build upgrade.
	if best_slot>=0: p.sell(m,owner,best_slot)
	p.credits[owner]-=held.price
	m.support.slots[owner].insert(best_slot if best_slot>=0 else m.support.slots[owner].size(),held.id)
	m.support.editions[owner][held.id]=held.edition
	for item in p.offers:
		if owner==0 and p.is_reserved(owner,item): item.sold=true
	p.reservations[owner]={}
	return false

static func shop(m,owner: int,respect_player_purchases:=false) -> void:
	var p=m.progression
	if reserved_purchase(m,owner): return
	var combo_bought: bool=respect_player_purchases and 2 in m.progression.packs_bought
	var edition_bought: bool=respect_player_purchases and 1 in m.progression.packs_bought
	if m.support.slots[owner].size()>=m.slot_limit():
		var combo_tier := tier(m,2,p.credits[owner])
		var edition_tier := tier(m,1,p.credits[owner])
		var combo_rate: float=combo_potential(m,owner,combo_tier)/p.pack_cost(2,combo_tier) if combo_tier>=0 and not combo_bought else 0.0
		var edition_rate: float=edition_potential(m,owner)/p.pack_cost(1,edition_tier) if edition_tier>=0 and not edition_bought else 0.0
		if edition_rate>combo_rate and not edition_bought: edition_bought=edition(m,owner)
		elif not combo_bought: combo_bought=combo(m,owner)
	var offers: Array=p.offers if respect_player_purchases else p.make_offers(m,owner)
	var baseline := value(m,owner)
	var saving := {"value":baseline+0.3,"item":{}}
	for item in offers:
		if item.get("sold",false) or p.credits[owner]>=item.price or m.support.owned_family(owner,item.id): continue
		var targets: Array=[-1] if m.support.slots[owner].size()<m.slot_limit() else range(m.slot_limit())
		for slot in targets:
			var score:=candidate_value(m,owner,item.id,item.edition,slot)
			if score>saving.value: saving={"value":score,"item":item}
	var best := {"value":baseline+0.3,"item":{},"slot":-1}
	for item in offers:
		if item.get("sold",false) or p.credits[owner]<item.price or m.support.owned_family(owner,item.id): continue
		var slots: Array=[-1] if m.support.slots[owner].size()<m.slot_limit() else range(m.slot_limit())
		for slot in slots:
			var score := candidate_value(m,owner,item.id,item.edition,slot)
			if score>best.value: best={"value":score,"item":item,"slot":slot}
	if not saving.item.is_empty() and saving.value>best.value:
		p.reservations[owner]=saving.item.duplicate(true)
		reorder(m,owner)
		return
	if not best.item.is_empty():
		if p.is_reserved(owner,best.item): p.reservations[owner]={}
		if best.slot>=0: p.sell(m,owner,best.slot)
		p.credits[owner]-=best.item.price
		m.support.slots[owner].insert(best.slot if best.slot>=0 else m.support.slots[owner].size(),best.item.id)
		m.support.editions[owner][best.item.id]=best.item.edition
		if respect_player_purchases: best.item.sold=true
	if not combo_bought: combo_bought=combo(m,owner)
	if not edition_bought: edition_bought=edition(m,owner)
	if not respect_player_purchases or not 0 in p.packs_bought:
		var before_credit: int=p.credits[owner]
		joker_pack(m,owner)
		if respect_player_purchases and p.credits[owner]<before_credit: p.packs_bought.append(0)
	if respect_player_purchases:
		if combo_bought and not 2 in p.packs_bought: p.packs_bought.append(2)
		if edition_bought and not 1 in p.packs_bought: p.packs_bought.append(1)
	reorder(m,owner)
