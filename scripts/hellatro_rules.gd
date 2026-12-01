extends RefCounted
const BOSSES := [
	{"name":"THE TAX COLLECTOR","goals":["set","run"],"rule":"Start a Set (matching monsters or Equal Footing) and a March on clear tables this round. Each missing objective costs 15% of your round score (max 30%)."},
	{"name":"THE GATEKEEPER","goals":["type","team"],"rule":"Start a Type Combo and a Named Team on clear tables this round. Each missing objective costs 15% of your round score (max 30%)."},
	{"name":"THE GLUTTON","goals":["set","pairs","type"],"rule":"Start a Set, an Army and a Type Combo on clear tables this round. Each missing objective costs 10% of your round score (max 30%)."}
]
const GOAL_NAMES := {"set":"SET","run":"MARCH","type":"TYPE COMBO","team":"NAMED TEAM","pairs":"ARMY"}
static func boss_loss(_boss: int, _gain: int, _count: int, _extension: bool, _repeated: bool) -> int:
	# Bosses now settle once at round end, never on individual plays.
	return 0

static func special_pattern(m, owner: int, ids: Array, required_kind: String, card_overrides: Array=[]) -> Dictionary:
	var best: Dictionary = m.pattern(ids,required_kind) if card_overrides.is_empty() else m.plain_pattern(ids,required_kind,card_overrides)
	if not (m.support.has(owner,47) or m.support.has(owner,48) or m.support.has(owner,49) or m.support.has(owner,280) or (m.run.enabled and m.run.stage>=2)): return best
	# Resolve Romero once and retain the choice, just like normal combinations.
	if ids.has(-1):
		for replacement in m.POOL:
			var resolved := ids.duplicate()
			resolved[resolved.find(-1)] = replacement
			var candidate := special_pattern(m,owner,resolved,required_kind)
			if not candidate.is_empty() and candidate.points>best.get("points",-1):
				best = candidate
				best.resolved_ids = resolved
		return best
	if ids.size()<3: return best
	var copies := {}
	var counts := {}
	var types := {}
	var ranks: Array = []
	for id in ids:
		copies[id] = int(copies.get(id,0))+1
		counts[id] = true
		var card: Dictionary = m.card_data(id) if card_overrides.is_empty() else card_overrides[ranks.size()]
		types[card.type] = int(types.get(card.type,0))+1
		ranks.append(card.cost)
	var candidates: Array = []
	if m.support.has(owner,280) and counts.size()==ids.size():
		var hop_ranks := ranks.duplicate()
		hop_ranks.sort()
		var hopping := true
		for i in range(1,hop_ranks.size()):
			if hop_ranks[i]-hop_ranks[i-1]!=2: hopping = false
		if hopping: candidates.append({"rule_joker":280,"name":"BUNNY HOP","kind":"run","points":20+20*(ids.size()-3)})
	if m.run.enabled:
		if m.run.stage>=2 and ids.size()==4 and counts.size()==4 and types.size()==2 and types.values().min()==2:
			candidates.append({"name":"DOUBLE CROSSFIRE","kind":"type","points":45})
		if m.run.stage>=3 and ids.size()==6 and copies.size()==2 and copies.values().min()==3:
			candidates.append({"name":"TWIN TRINITY","kind":"pairs","points":90})
		if m.run.stage>=4 and ids.size()>=4 and counts.size()==ids.size():
			var ordered := ranks.duplicate()
			ordered.sort()
			var skips := 0
			var valid_chaos := true
			for i in range(1,ordered.size()):
				var gap: int = ordered[i]-ordered[i-1]
				if gap==2: skips += 1
				elif gap!=1: valid_chaos = false
			if valid_chaos and skips==1: candidates.append({"name":"CHAOS MARCH","kind":"run","points":55+20*(ids.size()-4)})
	if m.support.has(owner,47) and counts.size()==ids.size():
		ranks.sort()
		var gaps := 0
		var valid := true
		for i in range(1,ranks.size()):
			var gap: int = ranks[i]-ranks[i-1]
			if gap==2: gaps += 1
			elif gap!=1: valid = false
		if valid and gaps==1: candidates.append({"rule_joker":47,"name":"RIFT MARCH","kind":"run","points":20+20*(ids.size()-3)})
	if m.support.has(owner,48) and counts.has(0):
		for team in m.TEAMS:
			if team.ids.has(0): continue
			for replaced in team.ids.size():
				var members: Array=team.ids.duplicate()
				members[replaced]=0
				var required := {}
				for id in members: required[id]=int(required.get(id,0))+1
				if counts.size()==required.size() and required.keys().all(func(id): return copies.get(id,0)>=required[id]):
					candidates.append({"rule_joker":48,"name":team.name+" / RECRUITED","kind":"team","points":35+15*(ids.size()-3)})
					break
	if m.support.has(owner,49) and counts.size()==ids.size() and types.size()==2:
		if types.values().max()==ids.size()-1:
			candidates.append({"rule_joker":49,"name":"PRISM GATHERING","kind":"type","points":20+20*(ids.size()-3)})
	for candidate in candidates:
		if required_kind!="" and candidate.kind!=required_kind: continue
		if candidate.points>best.get("points",-1): best = candidate
	return best
