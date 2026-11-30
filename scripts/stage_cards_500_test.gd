extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
const Special = preload("res://scripts/special_cards.gd")
const AuditRun = preload("res://scripts/fairness_audit_run.gd")
const Build = preload("res://scripts/cpu_build.gd")
const BUILDS := [
	["Steady",[0,20,25,31,39]],["Bullet and Mime",[2,12,29,50,51]],
	["Fire growth",[11,44,26,52,25]],["Named teams",[14,48,45,43,19]],
	["March engine",[5,30,47,19,28]],["Extensions",[7,21,56,53,16]],
	["Pairs",[13,27,36,32,23]],["Draw and luck",[3,8,18,20,44]],
	["Wild arsenal",[6,15,49,55,24]],["Final strike",[9,17,41,34,46]],
	["Growth and drains",[1,4,10,26,31]],["Low-card tactics",[285,275,39,13,33]],
	["Rare bullet",[50,2,12,42,29]],["Legendary bullet",[51,2,25,33,12]],
	["Barrel engine",[22,52,53,3,20]],["Prism variety",[49,28,45,54,270]],
	["Comeback",[57,34,46,35,23]],["Big hands",[25,31,26,55,45]],
	["Mythic mix",[61,69,113,117,157]],["Rule breakers",[47,48,49,280,0]]]
var shard := 0
var shards := 4
var pair_limit := 250
var suffix := ""
var fault := ""
var context := ""
var search_cuts := 0
var effects_played := {}
var effects_offered := {}
var effects_bought := {}
var stage_shops := 0
var god_checks := 0
var records: Array=[]
var actions := {"play":0,"draw_pass":0,"last_draw":0,"finish":0,"discard":0,"reload":0,"overcharge":0,"hammer":0}
var checks := 0
var shop_ms := 0
var started := 0
func _initialize() -> void: run.call_deferred()
func verify(ok: bool,note: String) -> void:
	checks+=1
	if not ok and fault.is_empty(): fault=context+": "+note
func options(m,owner: int,chosen: Array,first: int,best: Dictionary) -> void:
	if best.checked>=4096:
		best.cut=true
		return
	if not chosen.is_empty():
		best.checked+=1
		var combo: Dictionary=m.evaluate(owner,chosen)
		if not combo.is_empty():
			var protected := 0
			if m.melds.is_empty() and m.boss>=0:
				for family in combo.get("boss_families",[]):
					if m.Challenge.needed(m,owner,family): protected+=int(30/m.Rules.BOSSES[m.boss].goals.size())
			var risk: int=m.Challenge.penalty_percent(m,owner)
			var after: int=risk-protected
			var current: int=m.round_scores[owner]
			var gain: int=combo.gain
			var net: float=(current+gain)-floori(maxi(0,current+gain)*after/100.0)-(current-floori(maxi(0,current)*risk/100.0))
			var value: float=net-combo.get("opponent_gain",0)+combo.get("utility_value",0.0)+protected*0.7-chosen.size()*0.03
			if value>best.value: best.value=value; best.indices=chosen.duplicate(); best.combo=combo
	# Bounded only for unusually large hands; ordinary hands are searched in full.
	if chosen.size()>=10: return
	var seen := {}
	for i in range(first,m.hands[owner].size()):
		var key := str(m.hands[owner][i])+":"+str(m.ExtraPowers.charged(m,owner,i))
		if seen.has(key): continue
		seen[key]=true
		options(m,owner,chosen+[i],i+1,best)
func move(m,owner: int) -> Dictionary:
	var result := {"indices":[],"value":-INF,"combo":{},"checked":0,"cut":false}
	options(m,owner,[],0,result)
	if result.cut: search_cuts+=1
	return result
func discard_choice(m,owner: int) -> Array:
	if m.discard_uses[owner]>=2: return []
	var choices: Array=[]
	var ids: Array=m.base_ids(m.hands[owner])
	for i in ids.size():
		if ids[i]==-1 or m.Traits.is_negative(m.hands[owner][i]): continue
		choices.append({"index":i,"keep":ids.count(ids[i])*20+(15 if m.Traits.kind(m.hands[owner][i])>=0 or Special.is_card(m.hands[owner][i]) else 0)})
	choices.sort_custom(func(a,b): return a.keep<b.keep if a.keep!=b.keep else a.index<b.index)
	var result: Array=[]
	for i in mini(2,mini(choices.size(),m.draw_pile(owner).size())): result.append(choices[i].index)
	return result
func act(m,owner: int) -> String:
	var best := move(m,owner)
	if not best.indices.is_empty():
		if m.melds.is_empty() and best.combo.get("base_gain",0)>=20 and m.ExtraPowers.activate(m,owner,0): return "overcharge"
		verify(m.play(owner,best.indices,-1),"A legal preview must play")
		return "play"
	if m.turns[owner]==9 and not m.last_draw_used[owner]:
		verify(m.draw_one(owner),"Final draw must be available once")
		return "last_draw"
	if m.ExtraPowers.activate(m,owner,1): return "reload"
	var pitch := discard_choice(m,owner)
	if not pitch.is_empty() and m.discard_selected(owner,pitch): return "discard"
	if m.can_break(owner):
		var old: Array=m.melds
		m.melds=[]
		var fresh := move(m,owner)
		m.melds=old
		if not fresh.indices.is_empty() and m.break_table(owner): return "hammer"
	var final_finish: bool=m.turns[owner]==9 and m.last_draw_used[owner]
	verify(m.draw_one(owner),"Draw/pass or voluntary final finish must succeed")
	return "finish" if final_finish else "draw_pass"
func settle_animations(m) -> void:
	m.draw_flights.clear()
	m.flights.clear()
	m.clearing.clear()
	m.sound_cues.clear()
	m.banner_age=99
	m.break_age=99
	m.power_fx_age=99
	m.round_intro=false
	m.support.pending=false
func species(m,cards: Array) -> Dictionary:
	var result: Dictionary={}
	for id in cards:
		var base: int=m.Traits.base(id)
		result[base]=int(result.get(base,0))+1
	return result
func buy_for_player(m) -> void:
	var best: Array=[]
	var best_value: float=-INF
	var offers: Array=m.specials.shop.offers
	for first in offers.size():
		for second in range(first,offers.size()):
			var selection: Array=[first] if first==second else [first,second]
			var cost:=0
			var value:=0.0
			for index in selection:
				cost+=Special.price(offers[index])
				value+=m.specials.buy_value(m,0,offers[index])*Special.price(offers[index])
			if cost>12: continue
			if selection.size()==2:
				if Special.base(offers[first])==Special.base(offers[second]): value+=1.5
				if Special.kind(offers[first])==8 or Special.kind(offers[second])==8: value+=1
			if value>best_value: best_value=value; best=selection
	for index in best: verify(m.specials.purchase(m,0,index),"Player receives the same legal stage-shop purchase opportunities")
func one(pair: int,swap: int) -> Dictionary:
	var group: String="fixed_neutral" if pair<100 else "fixed_pressure" if pair<150 else "shop_neutral" if pair<200 else "shop_pressure"
	var stage: int=[2,3,4,6,8][(int(pair/20)+pair)%5]
	var builds: Array=[pair%BUILDS.size(),(pair*7+3)%BUILDS.size()]
	if pair%10==0:
		builds[0]=int(pair/10)%BUILDS.size()
		builds[1]=builds[0] # Fifty identical-build mirror matches, spread across builds.
	if swap==1: builds.reverse()
	var m=Meld.new()
	m.run=AuditRun.new()
	m.run.enabled=true
	m.run.stage=stage
	m.specials.reset(m)
	m.run.pressure_enabled="pressure" in group
	m.profile.loaded=true
	m.profile.highest_stage=maxi(1,stage)
	m.progression.enabled=true
	m.progression.recorded=true
	m.match_powers=true
	m.passive_joker=[pair%3,pair%3]
	var owner_rngs: Array=[]
	for owner in 2:
		var rng:=RandomNumberGenerator.new()
		rng.seed=7719000+pair*1009+(owner if swap==0 else 1-owner)*97
		owner_rngs.append(rng)
	# Both buyers use the real affordable-pair optimizer, with mirrored build affinities.
	for owner in 2:
		m.support.slots[owner]=BUILDS[builds[owner]][1].duplicate()
		var family: String=["set","type","type","team","run","pairs","pairs","type","rainbow","set"][builds[owner]%10]
		m.family_plays[owner][family]=stage*4
		m.upgrades[owner][family]=3*(1+pair%3)
	var purchases: Array=[]
	for past_stage in range(1,stage):
		m.run.stage=past_stage
		m.random.seed=9937000+pair*7919+past_stage*137
		m.specials.open_shop(m) # Real CPU buying, identical six offers/prices.
		buy_for_player(m)
		stage_shops+=1
		var offer_copy: Array=m.specials.shop.offers.duplicate()
		for id in offer_copy: effects_offered[Special.label(id)]=int(effects_offered.get(Special.label(id),0))+1
		for owner in 2:
			verify(m.specials.shop.bought[owner].size()<=2 and m.specials.shop.supply[owner]>=0,"Stage card purchase count and Supply limits")
			var spent:=0
			for index in m.specials.shop.bought[owner]:
				var id: int=offer_copy[index]
				spent+=Special.price(id)
				effects_bought[Special.label(id)]=int(effects_bought.get(Special.label(id),0))+1
			verify(m.specials.shop.supply[owner]==12-spent,"Identical public prices; no free cards")
			var count_before: int=m.specials.decks[owner].size()
			for index in m.specials.shop.bought[owner]: verify(not m.specials.purchase(m,owner,index),"Cannot buy the same offer twice")
			verify(count_before==m.specials.decks[owner].size(),"Rejected purchases cannot mutate a deck")
		verify(m.specials.shop.offers==offer_copy,"Buyers have independent copies of unchanged shared offers")
		purchases.append(m.specials.shop.duplicate(true))
		m.specials.shop.active=false
	m.run.stage=stage
	var deck_hash: int=hash(m.specials.decks)
	var expected_cards: int=m.specials.decks[0].size()+m.specials.decks[1].size()
	var expected_species: Dictionary=species(m,m.specials.decks[0]+m.specials.decks[1])
	var effect_counts: Array=[{},{}]
	var card_points: Array=[0,0]
	var round_records: Array=[]
	var pressure_points := 0
	var upgraded := [0,0]
	var edition_levels := [0,0]
	var score_plays := [0,0]
	var max_hand := 0
	while not m.finished and fault.is_empty():
		m.random=RandomNumberGenerator.new()
		m.random.seed=771000000+pair*31+m.round_number*7919
		m.next_round()
		context="pair %d / swap %d / stage %d / round %d" % [pair,swap,stage,m.round_number]
		# Identity-specific shuffle streams move with the swapped builds/decks.
		for owner in 2:
			var rng:=RandomNumberGenerator.new()
			rng.seed=81230000+pair*1009+m.round_number*7919+(owner if swap==0 else 1-owner)*97
			var pile: Array=m.specials.decks[owner].duplicate()
			m.Traits.seed_deck(pile,rng)
			for i in range(pile.size()-1,0,-1):
				var j: int=rng.randi_range(0,i)
				var temporary: int=pile[i]
				pile[i]=pile[j]
				pile[j]=temporary
			m.hands[owner]=[]
			for i in 5:
				m.hands[owner].append(pile.pop_back())
				m.specials.dealt(m,owner,m.hands[owner][-1])
			if owner==0: m.stock=pile
			else: m.cpu_stock=pile
		settle_animations(m)
		for owner in 2:
			if not "shop" in group:
				m.support.slots[owner]=BUILDS[builds[owner]][1].slice(0,m.slot_limit()).duplicate()
				for id in m.support.slots[owner]:
					if not m.support.editions[owner].has(id): m.support.editions[owner][id]=[0,2,3,4,6][pair%5]
				continue
			m.random=owner_rngs[owner]
			while m.support.slots[owner].size()<m.slot_limit():
				if m.round_number==1:
					m.support.slots[owner].append(BUILDS[builds[owner]][1][m.support.slots[owner].size()])
				else:
					var offers: Array=m.support.draft_offers(m,owner)
					if offers.is_empty(): break
					m.support.slots[owner].append(m.support.auto_pick(m,owner,offers))
			m.progression.credits[owner]+=8
			var before_time := Time.get_ticks_msec()
			m.progression.cpu_shop(m,owner)
			shop_ms+=Time.get_ticks_msec()-before_time
			verify(m.progression.credits[owner]>=0,"No negative shop credits")
			verify(m.support.slots[owner].size()<=m.slot_limit(),"No extra Joker slots")
			for id in m.support.slots[owner]: verify(m.support.edition_level(owner,id)<=4,"Edition level cap")
		m.support.apply_contract(m)
		var starter: int=m.side
		var decisions := 0
		var last_owner := -1
		while not m.round_over and fault.is_empty():
			settle_animations(m)
			var owner: int=m.side
			m.random=owner_rngs[owner]
			var turns_before: Array=m.turns.duplicate()
			var hand_size: int=m.hands[owner].size()
			max_hand=maxi(max_hand,hand_size)
			var preview_before: int=hash([m.hands,m.round_scores,m.scores,m.specials.snapshot(),m.progression.credits,m.random.state])
			var preliminary: Dictionary=move(m,owner)
			verify(preview_before==hash([m.hands,m.round_scores,m.scores,m.specials.snapshot(),m.progression.credits,m.random.state]),"Move preview is RNG/state pure")
			if pair%25==0 and owner==0 and decisions==0 and hand_size<=7:
				m.cheat_hints=true
				var state_before: int=hash([m.hands,m.round_scores,m.scores,m.specials.snapshot(),m.progression.credits,m.random.state])
				var hints: Dictionary=m.best_move(0)
				verify(state_before==hash([m.hands,m.round_scores,m.scores,m.specials.snapshot(),m.progression.credits,m.random.state]),"God special-card hints cannot consume rolls or mutate play state")
				god_checks+=1
				m.cheat_hints=false
			var action := act(m,owner)
			actions[action]+=1
			if action=="play":
				score_plays[owner]+=1
				if owner==1: pressure_points+=m.run.pressure()
				card_points[owner]+=m.announcement.get("special_bonus",0)
				var added: Array=m.last_play.added
				for id in added:
					if Special.is_card(id):
						var effect: String=Special.label(id)
						effect_counts[owner][effect]=int(effect_counts[owner].get(effect,0))+1
						effects_played[effect]=int(effects_played.get(effect,0))+1
			if m.turns[owner]>turns_before[owner]: last_owner=owner
			verify(m.turns[1-owner]==turns_before[1-owner],"One player's action cannot consume the other's turn")
			verify(m.turns[owner]-turns_before[owner] in [0,1] and m.turns[owner]<=10,"No skipped or extra turns")
			var cards: Array=m.stock+m.cpu_stock+m.hands[0]+m.hands[1]+m.discarded
			for meld in m.melds: cards.append_array(meld.ids)
			verify(cards.size()==expected_cards,"All physical cards conserved across both decks and shared table")
			verify(species(m,cards)==expected_species,"Effects cannot create/delete/change monster identities")
			verify(hash(m.specials.decks)==deck_hash,"Temporary swaps and sabotage cannot alter permanent deck ownership")
			for seat in 2:
				for card in m.specials.growth[seat]: verify(m.specials.growth[seat][card]<=Special.amount(card,8),"Growing copy cap")
			verify(m.discard_uses[owner]<=2,"Two discards maximum")
			decisions+=1
			verify(decisions<=90,"Round must not softlock")
		verify(m.turns==[10,10],"Both players receive exactly ten turns, including the last response")
		round_records.append({"starter":starter,"last":last_owner,"winner":m.round_award_owner,"scores":m.round_scores.duplicate(),"turns":m.turns.duplicate(),"boss":m.boss,"boss_progress":m.boss_progress.duplicate(true),"boss_losses":m.boss_losses.duplicate(),"haunted_losses":m.specials.runtime.get("haunted_losses",[0,0]).duplicate(),"decisions":decisions})
		if not m.finished: m.round_number+=1
	for owner in 2:
		var expected_total := 0
		for row in round_records: expected_total+=int(row.scores[owner])+(30 if row.winner==owner else 0)
		verify(m.scores[owner]==expected_total,"Accumulated score must include all round costs and win bonuses")
		for units in m.upgrades[owner].values(): upgraded[owner]+=int(units)
		for id in m.support.slots[owner]: edition_levels[owner]=maxi(edition_levels[owner],m.support.edition_level(owner,id))
	return {"pair":pair,"swap":swap,"group":group,"stage":stage,"builds":builds,"winner":m.result_winner,"scores":m.scores.duplicate(),"round_wins":m.rounds.duplicate(),"rounds":round_records,"jokers":m.support.slots.duplicate(true),"upgrades":m.upgrades.duplicate(true),"upgrade_units":upgraded,"max_edition_level":edition_levels,"credits":m.progression.credits.duplicate(),"scoring_plays":score_plays,"cpu_pressure_base_awarded":pressure_points,"max_hand":max_hand,"deck_sizes":[m.specials.decks[0].size(),m.specials.decks[1].size()],"card_purchases":purchases,"special_plays":effect_counts,"special_points":card_points}
func save() -> void:
	var report := {"shard":shard,"shards":shards,"games":records.size(),"checks":checks,"fault":fault,"actions":actions,"seconds":(Time.get_ticks_msec()-started)/1000.0,"shop_seconds":shop_ms/1000.0,"search_cuts":search_cuts,"god_checks":god_checks,"stage_shops":stage_shops,"effects_offered":effects_offered,"effects_bought":effects_bought,"effects_played":effects_played,"records":records,"method":"500 best-of-five stage matches, paired seeds and swapped build/deck identities; 20 preset Joker builds, stages 2/3/4/6/8, fixed and evolving Joker-shop cohorts; actual stage-card offers, CPU buying and equal-player-policy buying for all prior stages. Independent personal piles. Same public-state boss-aware controller including special utility for both seats. 300 pressure-disabled controls and 200 actual CPU-pressure games. Subset search capped at 10 cards/4096 evaluations. No UI delay or real profile/save writes."}
	FileAccess.open("res://reports/stage-cards-500"+suffix+"-shard-"+str(shard)+".json",FileAccess.WRITE).store_string(JSON.stringify(report))
func run() -> void:
	started=Time.get_ticks_msec()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shard="): shard=int(arg.get_slice("=",1))
		if arg.begins_with("--pairs="): pair_limit=int(arg.get_slice("=",1))
		if arg=="--smoke": suffix="-smoke"
	for pair in range(shard,pair_limit,shards):
		for swap in 2:
			records.append(one(pair,swap))
			if not fault.is_empty(): save(); printerr("FAIL: ",fault); quit(1); return
		if records.size()%10==0: save(); print("Audit shard ",shard,": ",records.size()," games / ",(Time.get_ticks_msec()-started)/1000.0," sec")
	save()
	print("PASS shard ",shard,": ",records.size()," complete matches; ",checks," checks")
	quit()
