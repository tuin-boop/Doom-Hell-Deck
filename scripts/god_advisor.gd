extends RefCounted
# Estimates use the player's hand and public state only. Never inspect CPU cards or stock order.
static func settled(score: int,percent: int) -> int:
	return score-floori(maxi(0,score)*percent/100.0)
static func assess(m,option: Dictionary,fee := 0) -> void:
	var goals: Array=[]
	if not option.extension:
		for family in option.get("boss_families",[option.kind]):
			if m.Challenge.needed(m,0,family): goals.append(family)
	var goal: bool = not goals.is_empty()
	var before: int = m.Challenge.penalty_percent(m,0)
	var protected := int(30/m.Rules.BOSSES[m.boss].goals.size())*goals.size() if goal else 0
	var after: int = before-protected
	var rival_risk: int = m.Challenge.penalty_percent(m,1)
	var own_score: int = m.round_scores[0]-fee+option.gain
	var rival_score: int = m.round_scores[1]+option.opponent_gain
	var net: float = settled(own_score,after)-settled(m.round_scores[0],before)
	net -= settled(rival_score,rival_risk)-settled(m.round_scores[1],rival_risk)
	var notes: Array[String] = []
	for note in option.get("special_notes",[]): notes.append(note)
	net+=float(option.get("utility_value",0.0))
	if option.get("overcharge_bonus",0)>0:
		notes.append("OVERCHARGE: +%d from %d originally charged cards; new draws get no boost" % [option.overcharge_bonus,option.get("charged_count",0)])
	elif m.overcharge_ready[0] and option.extension: notes.append("OVERCHARGE: extensions get no boost; remaining original cards keep their charge")
	option.boss_goal = goal
	option.boss_goals = goals
	option.protected_percent = protected
	if goal:
		var names: Array[String]=[]
		for family in goals: names.append(m.Rules.GOAL_NAMES[family])
		notes.append("BOSS GOAL: "+", ".join(names)+" / removes %d%% penalty" % protected)
		var average := clampf(float(m.round_scores[0])/maxi(1,m.turns[0]),10,35)
		net += maxi(0,9-m.turns[0])*average*protected/100.0
	elif m.boss>=0 and option.extension: notes.append("EXTENSION: does not complete boss goals")
	if option.opponent_gain>0: notes.append("GIVES OPPONENT +%d" % option.opponent_gain)
	if fee>0: notes.append(("Overcharge" if option.get("action","")=="overcharge" else "Break")+" cost: -%d round points (included in ranking)" % fee)
	if m.turns[0]==9:
		notes.append("FINAL PLAY: no reason to save cards for later this round")
		if m.turns[1]>=10:
			var lead: int = settled(own_score,after)-settled(rival_score,rival_risk)
			if lead>0:
				net += 30
				notes.append("PROJECTED ROUND WIN after boss penalties")
			elif lead<0: net -= 30
	option.value = net
	option.reason = "\n".join(notes)
static func remaining(m,indices: Array) -> Array:
	var hand := []
	for i in m.hands[0].size():
		if not indices.has(i): hand.append(m.hands[0][i])
	return hand
static func explore(m,hand: Array,chosen: Array,first: int,result: Dictionary) -> void:
	if result.checked>=384: return
	if chosen.size()>=2:
		result.checked += 1
		var combo: Dictionary = m.card_pattern(0,chosen,"")
		if not combo.is_empty():
			result.points = maxi(result.points,combo.points)
			result.families[combo.kind] = true
			for family in m.Challenge.matching(m,0,chosen,combo): result.families[family]=true
	if chosen.size()>=6: return
	var seen := {}
	for i in range(first,hand.size()):
		if result.checked>=384: break
		if seen.has(hand[i]): continue
		seen[hand[i]] = true
		explore(m,hand,chosen+[hand[i]],i+1,result)
static func rank(m,options: Array) -> void:
	for option in options: assess(m,option,int(option.get("fee",0)))
	options.sort_custom(better)
	if m.turns[0]<9:
		var cache := {}
		for option in options.slice(0,12):
			var hand := remaining(m,option.indices)
			var key := str(hand)
			if not cache.has(key):
				var result := {"points":0,"families":{},"checked":0}
				explore(m,hand,[],0,result)
				cache[key] = result
			var future: Dictionary = cache[key]
			option.value += minf(90,future.points)*0.12
			if future.points>0: option.reason += "\nHAND SETUP: leaves a %d-base combo for a fresh table" % future.points
			if m.boss>=0:
				for family in m.Rules.BOSSES[m.boss].goals:
					if family in option.get("boss_goals",[]): continue
					if m.Challenge.needed(m,0,family) and future.families.has(family):
						option.value += 5
						option.reason += "\nKEEPS CARDS FOR BOSS: "+m.Rules.GOAL_NAMES[family]+" (needs a fresh table)"
			for id in hand:
				if id==m.JOKER: option.value += 2
				if m.Traits.is_negative(id): option.value -= 0.5
	options.sort_custom(better)
static func better(a: Dictionary,b: Dictionary) -> bool:
	if not is_equal_approx(a.value,b.value): return a.value>b.value
	if a.gain-a.opponent_gain!=b.gain-b.opponent_gain: return a.gain-a.opponent_gain>b.gain-b.opponent_gain
	return a.indices.size()<b.indices.size()
static func advise(m,best: Dictionary) -> void:
	rank(m,best.all)
	if not best.all.is_empty():
		best.indices = best.all[0].indices.duplicate()
		best.value = best.all[0].value
		best.plan = best.all[0].duplicate(true)
	else: best.plan = {}
	if m.melds.is_empty() and m.ExtraPowers.ready(m,0,0):
		var plans: Array=[]
		var old_ready: bool=m.overcharge_ready[0]
		var old_cards: Array=m.overcharge_cards[0]
		var old_scores: Array=m.round_scores
		m.overcharge_ready[0]=true
		m.overcharge_cards[0]=[]
		for card in m.hands[0]: m.overcharge_cards[0].append(true)
		m.round_scores=old_scores.duplicate()
		m.round_scores[0]-=8
		for option in best.all.slice(0,12):
			var combo: Dictionary=m.evaluate(0,option.indices,-1)
			var plan: Dictionary=option.duplicate(true)
			plan.gain=combo.gain
			plan.overcharge_bonus=combo.overcharge_bonus
			plan.charged_count=option.indices.size()
			plan.action="overcharge"
			plan.fee=8
			plan.text=combo.name+" / +%d POINTS" % combo.gain
			plans.append(plan)
		m.overcharge_ready[0]=old_ready
		m.overcharge_cards[0]=old_cards
		m.round_scores=old_scores
		rank(m,plans)
		if not plans.is_empty() and (best.plan.is_empty() or plans[0].value>best.plan.value): best.plan=plans[0]
	# A separate, explicitly labelled plan can clear the table first. It is never marked as a legal extension.
	if not m.can_break(0): return
	var old_table: Array = m.melds
	var old_scores: Array = m.round_scores
	var fee: int = mini(10,maxi(0,m.round_scores[0]))
	var fresh := {"indices":[],"target":-1,"value":-1.0,"legal":[],"hints":{},"all":[]}
	# Synchronous preview only; restore before ranking or returning. score_play uses RNG-safe previews.
	m.melds = []
	m.round_scores = old_scores.duplicate()
	m.round_scores[0] -= fee
	var order: Array = range(m.hands[0].size())
	m.search(0,[],0,fresh,order)
	m.melds = old_table
	m.round_scores = old_scores
	for option in fresh.all:
		option.fee = fee
		option.action = "break"
	rank(m,fresh.all)
	if not fresh.all.is_empty() and (best.plan.is_empty() or fresh.all[0].value>best.plan.value+0.01):
		best.plan = fresh.all[0].duplicate(true)
		best.plan.reason = "BREAK THE TABLE FIRST, then play these cards.\n"+best.plan.reason
