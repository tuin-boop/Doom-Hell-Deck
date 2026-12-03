extends RefCounted
var run = preload("res://scripts/hellatro_run.gd").new()
func slot_limit() -> int: return run.slot_limit(self)
var progression = preload("res://scripts/hellatro_progression.gd").new()
var chip_stacks = preload("res://scripts/chip_stacks.gd").new()
var profile = preload("res://scripts/hellatro_profile.gd").new()
const Traits = preload("res://scripts/card_traits.gd")
const Challenge = preload("res://scripts/boss_challenge.gd")
var table_completion=preload("res://scripts/table_completion.gd").new()
var play_warning := {}
var cpu_name := "BARON"
var cpu_portrait := "baron"
var cpu_mugshot = preload("res://scripts/cpu_mugshot.gd").new()
var selection_check := {}
var deck_art := ""
var deck_art_age := 0.0
var play_warning_age := 99.0
var boss_fx: Array = []
var boss_outro_age := 99.0
const HandDiscard = preload("res://scripts/hand_discard.gd")
const HammerTiming = preload("res://scripts/hammer_timing.gd")
const ExtraPowers = preload("res://scripts/extra_powers.gd")
var overcharge_used := [false,false]
var overcharge_ready := [false,false]
var overcharge_cards: Array = [[],[]]
var reload_used := [false,false]
var power_fx_age := 99.0
var power_fx_owner := 0
var power_fx_kind := 0
var discard_uses := [0,0]
var boss_progress := [{},{}]
var boss_losses := [0,0]
var boss_settled := false
var seen_reminders := {}
var intro_cards: Array = []
const Rules = preload("res://scripts/hellatro_rules.gd")
var boss := -1
var previous_boss := -1
const Cards = preload("res://scripts/cards.gd")
const Roster = preload("res://scripts/monster_families.gd")
var effects = preload("res://scripts/meld_effects.gd").new()
var round_award_owner := -1
var round_history: Array = []
var round_start_scores := [0,0]
var finale_sound_step := -1
var finale = preload("res://scripts/match_finale.gd").new()
var support = preload("res://scripts/support_jokers.gd").new()
const CARD_BACK = preload("res://assets/cards/hellatro-back.png")
# One identity per classic monster. No rarity variants, weapons or hero cards.
const POOL := Roster.POOL
const JOKER := -1
var GUIDE_PAGES: int:
	get: return guide_pages().size()
const TEAMS := [
	{"name":"SCALED ESCORT","ids":[14,15,14],"rule":"One Anubis Warrior + two Lizardfolk: 35 points. His invisible bodyguards were here all along."},
	{"name":"ROOTS AND RUIN","ids":[19,21,19],"rule":"Two Dryads + one Purple Worm: 35 points."},
	{"name":"BOG BURIAL","ids":[4,1,4],"rule":"Two Slimes + one Mummy: 35 points."},
	{"name":"GORGON COURT","ids":[2,20,2,2],"rule":"Three Medusas + one Ogre: 50 base points. The extra-meaty STONE GUARD."},
	{"name":"STONE GUARD","ids":[2,20,2],"rule":"Two Medusas + one Ogre: 35 points."},
	{"name":"DEEP ROOTS","ids":[21,19,21],"rule":"Two Purple Worms + one Dryad: 35 points."},
	{"name":"TITAN COUNCIL","ids":[8,21,6]},
	{"name":"FEYBOUND PACT","ids":[6,16,7]},
	{"name":"ODD COMPANY","ids":[4,5,20]},
	{"name":"TOMB PATROL","ids":[1,15,17]},
	{"name":"MONSTER MASH","ids":[0,6,18]},
	{"name":"MUD BRIGADE","ids":[7,4,20]},
	{"name":"GRAVE ROOTS","ids":[19,21,8]},
	{"name":"DESERT COURT","ids":[1,3,15]},
	{"name":"ROYAL ESCORT","ids":[15,3,15],"rule":"Two Anubis Warriors + one Djinn: 35 points."},
	{"name":"DARK PACT","ids":[7,17,4]},
	{"name":"SWAMP RAIDERS","ids":[0,2,14]}
]
const MODIFIERS := [
	{"name":"WILD RALLY","rule":"+5 per FIRE card you play"},
	{"name":"ESCALATION","rule":"+8 when you extend the combo on the table"},
	{"name":"WAR BANDS","rule":"+10 when you play a named team"},
	{"name":"HOT STREAK","rule":"+10 for changing your last combo family"},
	{"name":"RISING BANNERS","rule":"Extensions: +4, +8, +12... capped at +20"},
	{"name":"FRESH BLOOD","rule":"+8 when starting a new combination"},
	{"name":"PRECISION","rule":"+8 when playing exactly two cards"},
	{"name":"HORDE","rule":"+12 when playing four or more cards"}
]
const RELICS := [
	{"name":"BATTLE FURY","rule":"First extension: +15"},
	{"name":"ANCIENT CHARM","rule":"First play of 3+ cards: +12"},
	{"name":"LUCKY TOKEN","rule":"Draw, then your next play: +10"}
]
const FAMILIES := ["set","pairs","type","run","rainbow","team"]
const FAMILY_NAMES := {"set":"MONSTER & RANK SETS","pairs":"PAIRS / ARMIES","type":"TYPE GATHERINGS","run":"MARCHES","rainbow":"ALLIANCES","team":"NAMED TEAMS"}
const FAMILY_HELP := {
	"set":"2+ copies of one monster, or Equal Footing: 4+ different monsters with the same rank.",
	"pairs":"Two or more different monster pairs, including larger armies.",
	"type":"Flush: 3 or more cards sharing a damage type. Duplicate monsters count. Scores 20 / 40 / 60 for 3 / 4 / 5 cards, then +20 per card.",
	"run":"3 or more consecutive ranks, such as ranks 1, 2 and 3.",
	"rainbow":"Equal numbers of all five damage types: Bullet, Fire, Energy, Rocket and Melee.",
	"team":"A specific team recipe from the field guide, such as FEYBOUND PACT (Owlbear + Satyr + Orc). Families may differ."
}
const PASSIVE_JOKERS := [
	{"name":"FIRE AFFINITY","rule":"+4 per Fire card played"},
	{"name":"CHAIN REACTION","rule":"+8 on every extension"},
	{"name":"TEAM SPIRIT","rule":"+10 on each named team"}
]
var match_powers := false
var upgrades := [{},{}]
var family_plays := [{},{}]
var passive_joker := [-1,-1]
var enhancements := {}
var power_panel := false
var extension_chain := 0
var mutation_last := ["",""]
var modifier := -1
var relic := -1
var relic_used := [false,false]
var drew_this_round := [false,false]
const PLACE_TRAVEL := 0.18
const PLACE_STAGGER := 0.08
const PLACE_SETTLE := 0.16
var audio_random := RandomNumberGenerator.new()
var random := RandomNumberGenerator.new()
var hands := [[],[]]
var stock: Array = []
var cpu_stock: Array = []
var specials = preload("res://scripts/special_cards.gd").new()
var autoplay = preload("res://scripts/ai_autoplay.gd").new()
var melds: Array = []
var scores := [0,0]
var rounds := [0,0]
var turns := [0,0]
var round_number := 1
var side := 0
var selected: Array = []
const HINT_CHEAT := "johnromerogod"
var cheat_buffer := ""
var cheat_hints := false
var hint_signature := ""
var hint_cards: Array = []
var hint_combos: Dictionary = {}
var hint_all: Array = []
var hint_best_gain := -1
var hint_best_value := -1.0e20
var hint_plan := {}
var target := -1
var discarded: Array = []
var clearing: Array = []
var dragging := false
var pressed_card := -1
var press_position := Vector2.ZERO
var drag_position := Vector2.ZERO
var drag_cards: Array = []
const CENTER := Rect2(330,250,950,300)
const PLAY_BUTTON := Rect2(330,885,150,48)
const DRAW_BUTTON := Rect2(490,885,140,48)
const DISCARD_BUTTON := Rect2(640,885,150,48)
const SORT_BUTTON := Rect2(800,885,85,48)
const GUIDE_BUTTON := Rect2(895,885,145,48)
const CLEAR_BUTTON := Rect2(1050,885,170,48)
const RADIO_BUTTON := Rect2(1230,885,55,48)
var guide := false
var guide_page := 0
var guide_index := true
var guide_tab := -1
var guide_offset := 0
var discovered := {}
var announcement := {}
var last_play := {}
const REVEAL_TIME := 3.2
const JOKER_BEAT := 1.4
const JOKER_HIT := 0.58
const JOKER_COUNT_SPEED := 2.75

func joker_counting() -> bool:
	var count: int=announcement.get("support_events",[]).size()
	return count>0 and banner_age>=1.7 and banner_age<1.7+count*JOKER_BEAT

func joker_count_delta(delta: float,held: bool) -> float:
	if not held or guide or power_panel or support.pending or support.library or progression.active or profile.open or not selection_check.is_empty() or deck_art!="": return delta
	var count: int=announcement.get("support_events",[]).size()
	var finish := 1.7+count*JOKER_BEAT
	if count==0 or banner_age>=finish: return delta
	# Split boundary frames so only Joker counting uses the faster clock.
	var before := clampf(1.7-banner_age,0,delta)
	var available := delta-before
	var fast_time := minf(available,maxf(0,finish-maxf(1.7,banner_age))/JOKER_COUNT_SPEED)
	return before+fast_time*JOKER_COUNT_SPEED+(available-fast_time)

func reveal_duration() -> float:
	return maxf(REVEAL_TIME,1.7+announcement.get("support_events",[]).size()*JOKER_BEAT+0.65)

const DRAW_PILE := Vector2(154,480)
const CPU_DRAW_PILE := Vector2(590,70)
var draw_flights: Array = []
var sound_cues: Array = []
var round_over := false
var result_winner := -1
var result_variant := 0
var result_counts := [0,0]
var result_age := 0.0
var result_art := {}
var result_sprite: Sprite2D
var finished := false
var message := ""
var round_message := ""
var age := 0.0
const FinalPlay = preload("res://scripts/final_play.gd")
var last_draw_used := [false,false]
var final_play_cache := {}
var final_turn_seen := [false,false]
var final_turn_owner := -1
var final_turn_age := 99.0
var round_intro := false
var round_intro_age := 0.0
var round_intro_beat := -1
const ROUND_INTRO_TIME := 11.8
var cpu_wait := 0.0
var flights: Array = []
var banner := ""
var banner_age := 99.0
var round_scores := [0,0]
var sort_mode := ""
var sort_notice_age := 99.0
var sort_age := 1.0
var sort_origins: Array = []
var lifts: Array = []

var cpu_card_back := "hellatro"
func choose_cpu_back() -> void:
	profile.ensure_loaded()
	var choices: Array = []
	for entry in profile.entries:
		if entry.id!=profile.selected: choices.append(entry.id)
	cpu_card_back = choices.pick_random() if not choices.is_empty() else "hellatro"
func start(g) -> void:
	autoplay.reset()
	cpu_mugshot.new_identity(self)
	tools_pinned = false
	tools_hover = 0.0
	tools_reveal = 0.0
	profile.ensure_loaded()
	choose_cpu_back()
	progression.reset()
	progression.enabled = not "--balance-test" in OS.get_cmdline_user_args()
	run.begin(progression.enabled)
	specials.reset(self)
	previous_boss = -1
	seen_reminders.clear()
	round_history.clear()
	support.reset()
	cheat_hints = false
	cheat_buffer = ""
	hint_signature = ""
	advice_signature = ""
	advice_age = 99.0
	advice_sound_cooldown = 0.0
	hint_cards.clear()
	random.randomize()
	audio_random.randomize()
	match_powers = true
	upgrades = [{},{}]
	family_plays = [{},{}]
	var passive := random.randi_range(0,PASSIVE_JOKERS.size()-1)
	passive_joker = [passive,passive]
	power_panel = false
	scores = [0,0]
	rounds = [0,0]
	round_number = 1
	finished = false
	discovered.clear()
	guide = false
	last_play.clear()
	g.frontend.at_home = false
	g.frontend.started = true
	g.ended = false
	g.busy = false
	g.modal = "hell_meld"
	g.hero_power.armed = false
	g.cancel_drag()
	next_round()
	support.offer(self)

func next_round() -> void:
	cpu_mugshot.reset_motion()
	selection_check.clear()
	deck_art = ""
	play_warning.clear()
	play_warning_age = 99.0
	sort_age = 1.0
	sort_origins.clear()
	sort_mode = ""
	sort_notice_age = 99.0
	break_used = [false,false]
	overcharge_used = [false,false]
	overcharge_ready = [false,false]
	overcharge_cards = [[],[]]
	reload_used = [false,false]
	power_fx_age = 99.0
	discard_uses = [0,0]
	boss_progress = [{},{}]
	boss_fx.clear()
	boss_outro_age = 99.0
	boss_losses = [0,0]
	boss_settled = false
	round_start_scores = scores.duplicate()
	round_intro = false
	round_award_owner = -1
	support.begin_round()
	enhancements.clear()
	if match_powers and not run.enabled:
		var gilded: int = POOL[random.randi_range(0,POOL.size()-1)]
		var charged: int = POOL[random.randi_range(0,POOL.size()-1)]
		while charged==gilded: charged = POOL[random.randi_range(0,POOL.size()-1)]
		enhancements[gilded] = "GILDED"
		enhancements[charged] = "CHARGED"
	modifier = random.randi_range(0,MODIFIERS.size()-1)
	relic = random.randi_range(0,RELICS.size()-1)
	boss = -1
	if round_number in [3,5]:
		boss = random.randi_range(0,Rules.BOSSES.size()-1)
		if boss<0: boss = random.randi_range(0,Rules.BOSSES.size()-1)
		if boss==previous_boss: boss = (boss+1)%Rules.BOSSES.size()
		previous_boss = boss
	extension_chain = 0
	mutation_last = ["",""]
	relic_used = [false,false]
	drew_this_round = [false,false]
	draw_flights.clear()
	sound_cues.clear()
	turns=[0,0]
	specials.prepare(self)
	hands = [[],[]]
	for i in 5:
		for owner in 2:
			hands[owner].append(draw_pile(owner).pop_back())
			specials.dealt(self,owner,hands[owner][-1])
			draw_flights.append({"owner":owner,"slot":i,"id":hands[owner][-1],"age":-(i*2+owner)*0.11})
	cue("DSSGCOCK",0,-22)
	cue("DSITEMUP",1.6,-20)
	table_completion.reset()
	melds.clear()
	selected.clear()
	flights.clear()
	target = -1
	discarded.clear()
	clearing.clear()
	cancel_drag()
	turns = [0,0]
	round_scores = [0,0]
	support.apply_contract(self)
	side = (round_number-1)%2
	cpu_wait = 2.0
	age = 0
	banner_age = 99
	lifts.clear()
	round_over = false
	final_turn_seen = [false,false]
	last_draw_used = [false,false]
	final_play_cache.clear()
	final_turn_owner = -1
	final_turn_age = 99.0
	result_winner = -1
	result_age = 0.0
	message = "Drag a combination into the table, or draw/refill to pass."

static func base_ids(ids: Array) -> Array:
	return Traits.bases(ids)

func draw_pile(owner: int) -> Array:
	return cpu_stock if owner==1 and specials.personal else stock

static func card_data(id: int) -> Dictionary:
	var raw: int=id
	id = Traits.base(id)
	if id==JOKER: return {"name":"WILD", "art":"FAMILY_WILD", "cost":0,"type":"WILD","family":"WILD"}
	var data: Dictionary=Roster.DATA.get(id,Cards.DATA[id])
	if preload("res://scripts/special_cards.gd").kind(raw)==27:
		data=data.duplicate()
		data.cost+=1
	return data

static func pattern(ids: Array, required_kind := "") -> Dictionary:
	ids = base_ids(ids)
	if not ids.has(JOKER):
		var result := plain_pattern(ids,required_kind)
		return result if required_kind=="" or result.get("kind", "")==required_kind else {}
	# One Joker in the deck. Its identity locks when played, so the centre stays readable.
	var best := {}
	for replacement in POOL:
		var resolved := ids.duplicate()
		resolved[resolved.find(JOKER)] = replacement
		var candidate := pattern(resolved,required_kind)
		if not candidate.is_empty() and candidate.points>best.get("points",-1):
			best = candidate
			best.resolved_ids = resolved
	return best

static func plain_pattern(ids: Array, required_kind := "", card_overrides: Array=[]) -> Dictionary:
	ids = base_ids(ids)
	if ids.size()<2: return {}
	var candidates: Array = []
	var counts := {}
	var types := {}
	var costs: Array = []
	for i in ids.size():
		var id: int=ids[i]
		var data: Dictionary=Roster.DATA.get(id,Cards.DATA[id]) if card_overrides.is_empty() else card_overrides[i]
		counts[id] = counts.get(id,0)+1
		types[data.type] = types.get(data.type,0)+1
		costs.append(data.cost)
	if ids.size()==2 and counts.has(19) and counts.has(21):
		candidates.append({"kind":"team","name":"ROOT AND SAND","points":16})
	if ids.size()==4 and types.size()==4:
		candidates.append({"kind":"rainbow","name":"FOUR REALMS","points":35})
	if ids.size()==3 and costs.filter(func(n): return n>=6).size()==1 and costs.filter(func(n): return n<=2).size()==2:
		candidates.append({"kind":"team","name":"HEAVY ESCORT","points":24})
	if ids.size()==3 and types.get("BULLET",0)==2 and types.get("FIRE",0)==1:
		candidates.append({"kind":"type","name":"WARBAND","points":25})
	for team in TEAMS:
		var required := {}
		for id in team.ids: required[id]=int(required.get(id,0))+1
		if counts.size()==required.size() and required.keys().all(func(id): return counts.get(id,0)>=required[id]):
			candidates.append({"kind":"team","name":team.name+(" REINFORCED" if ids.size()>team.ids.size() else ""),"points":35+15*(ids.size()-3)})
	if counts.size()==1:
		var n := ids.size()
		var name: String = card_data(ids[0]).name+" "+("DUO" if n==2 else ("PACK" if n==3 else "HORDE"))
		if ids[0]==0: name = "GOBLIN MISCHIEF" if n==2 else ("GOBLIN PACK" if n==3 else "GOBLIN HORDE")
		candidates.append({"kind":"set","name":name,"points":5*n*(n-1)})
	if counts.size()==2:
		var groups: Array = counts.values()
		groups.sort()
		if groups[0]>=2:
			var title := "DOUBLE TROUBLE"
			if groups[1]>=3: title = "FULL HOUSE"
			if groups[0]>=3: title = "TWIN LEGIONS"
			if groups[1]>=4: title = "WAR COUNCIL"
			candidates.append({"kind":"pairs","name":title,"points":25+20*(ids.size()-4)})
	if types.size()==5 and types.values().all(func(n): return n==ids.size()/5):
		var sets := ids.size()/5
		candidates.append({"kind":"rainbow","name":"GRAND ALLIANCE" if sets==1 else ("DOUBLE ALLIANCE" if sets==2 else "GRAND ALLIANCE x%d" % sets),"points":65+85*(sets-1)})
	if counts.size()>=3 and counts.values().all(func(n): return n>=2):
		var title: String="TRIPLE THREAT" if counts.size()==3 else "LEGION COUNCIL"
		if ids.size()>counts.size()*2: title+=" REINFORCED"
		candidates.append({"kind":"pairs","name":title,"points":25+20*(ids.size()-4)})
	if ids.size()==4 and counts.size()==4 and types.size()==2 and types.values().all(func(n): return n==2):
		candidates.append({"kind":"type","name":"TWIN ALLIANCE","points":40})
	if ids.size()==6 and counts.size()==6 and types.size()==3 and types.values().all(func(n): return n==2):
		candidates.append({"kind":"type","name":"TRIPLE ALLIANCE","points":75})
	var ranks := {}
	for cost in costs: ranks[cost] = ranks.get(cost,0)+1
	if ids.size()>=4 and counts.size()==ids.size() and ranks.size()==1:
		candidates.append({"kind":"set","name":"EQUAL FOOTING","points":30+15*(ids.size()-4)})
	var ordered: Array = ranks.keys()
	ordered.sort()
	if ordered.size()>=3 and ranks.values().all(func(n): return n==2):
		var sequence := true
		for i in range(1,ordered.size()):
			if ordered[i]!=ordered[i-1]+1: sequence = false
		if sequence: candidates.append({"kind":"run","name":"DOUBLE MARCH","points":70+30*(ordered.size()-3)})
	# Flushes count cards, including duplicate monsters; marches still need distinct identities.
	if ids.size()>=3 and types.size()==1:
		var title: String = Roster.display_type(types.keys()[0])
		var tier := " SMALL FLUSH" if ids.size()==3 else (" FLUSH" if ids.size()==4 else " FULL FLUSH")
		candidates.append({"kind":"type","name":title+tier,"points":20+20*(ids.size()-3)})
	if ids.size()>=3 and counts.size()==ids.size():
		costs.sort()
		var consecutive := true
		for i in range(1,costs.size()):
			if costs[i]!=costs[i-1]+1: consecutive = false
		if consecutive and ids.size()>=4 and types.size()==ids.size():
			candidates.append({"kind":"run","name":"FAMILY LADDER","points":55+25*(ids.size()-4)})
		if consecutive: candidates.append({"kind":"run","name":"MONSTER MARCH" if ids.size()==3 else ("GRAND PARADE" if ids.size()==4 else "ROYAL PROCESSION"),"points":20+20*(ids.size()-3)})
	var best := {}
	for candidate in candidates:
		if required_kind!="" and candidate.kind!=required_kind: continue
		if candidate.points>best.get("points",-1): best = candidate
	return best


func card_pattern(owner: int, raw: Array, required_kind: String, resolved: Array = [], locked_type := "") -> Dictionary:
	var ids := base_ids(raw) if resolved.is_empty() else base_ids(resolved)
	# Romero's existing identity stays locked. A new Romero may also complete a Prism Flush.
	if ids.has(JOKER):
		var best := {}
		for replacement in POOL:
			var trial := ids.duplicate()
			trial[trial.find(JOKER)] = replacement
			var candidate := card_pattern(owner,raw,required_kind,trial,locked_type)
			if candidate.get("points",-1)>best.get("points",-1): best = candidate
		return best
	var card_overrides: Array=[]
	for i in ids.size(): card_overrides.append(card_data(raw[i]) if ids[i]==Traits.base(raw[i]) else card_data(ids[i]))
	var result := Rules.special_pattern(self,owner,ids,required_kind,card_overrides)
	if not locked_type.is_empty() and "FLUSH" in result.get("name","") and card_data(ids[0]).type!=locked_type: result = {}
	if raw.any(func(id): return Traits.kind(id)==2 or specials.kind(id) in [6,7]) and ids.size()>=3 and required_kind in ["","type"]:
		for damage in ["FIRE","ENERGY","ROCKET","BULLET","MELEE"]:
			if not locked_type.is_empty() and locked_type!=damage: continue
			var fits:=true
			for i in raw.size():
				var printed: String=card_data(ids[i]).type
				var cycle: Array=["FIRE","ENERGY","ROCKET","BULLET","MELEE"]
				var flexible: bool=Traits.kind(raw[i])==2 or specials.kind(raw[i])==7
				if specials.kind(raw[i])==6: flexible=damage==cycle[(cycle.find(printed)+1)%5]
				if damage!=printed and not flexible: fits=false; break
			if fits:
				var points:=20+20*(ids.size()-3)
				if points>=result.get("points",-1): result={"kind":"type","name":"PRISMATIC "+damage+(" SMALL FLUSH" if ids.size()==3 else " FLUSH" if ids.size()==4 else " FULL FLUSH"),"points":points,"prism_type":damage}
	if not result.is_empty(): result.resolved_ids = ids
	return result

func evaluate(owner: int, indices: Array, destination := -1) -> Dictionary:
	if indices.is_empty(): return {}
	destination = -1 if melds.is_empty() else 0
	var ids: Array = []
	for index in indices: ids.append(hands[owner][index])
	if destination>=0:
		var old: Dictionary = melds[destination]
		# Keep every table card and its resolved Romero identity; any stronger family fits.
		var upgraded := card_pattern(owner,old.ids+ids,"",old.get("resolved_ids",base_ids(old.ids))+base_ids(ids),old.get("prism_type",""))
		if upgraded.is_empty(): return {}
		if upgraded.points<=old.points: return {}
		if old.has("resolved_ids") and not upgraded.has("resolved_ids"): upgraded.resolved_ids = old.resolved_ids+ids
		upgraded["gain"] = upgraded.points-old.points
		return score_play(owner,ids,upgraded,true)
	var result := card_pattern(owner,ids,"")
	if not result.is_empty(): result["gain"] = result.points
	if not result.is_empty():
		result.boss_families=Challenge.matching(self,owner,ids,result)
		result.overcharged_slots=[]
		for index in indices: result.overcharged_slots.append(ExtraPowers.charged(self,owner,index))
	return score_play(owner,ids,result,false) if not result.is_empty() else {}

func best_move(owner: int) -> Dictionary:
	var best := {"indices":[],"target":-1,"value":-1.0,"legal":[],"hints":{},"all":[]}
	# Group identical cards so large hands do not enumerate interchangeable copies.
	var order: Array=range(hands[owner].size())
	order.sort_custom(func(a,b): return hands[owner][a]<hands[owner][b] if hands[owner][a]!=hands[owner][b] else a<b)
	search(owner,[],0,best,order)
	if owner==0 and cheat_hints: preload("res://scripts/god_advisor.gd").advise(self,best)
	return best

func search(owner: int, indices: Array, first: int, best: Dictionary, order: Array) -> void:
	indices.sort()
	if not indices.is_empty():
		for destination in ([-1] if melds.is_empty() else [0]):
			var combo := evaluate(owner,indices,destination)
			if combo.is_empty(): continue
			var option := {"text":combo.name+" / +%d POINTS / " % combo.gain+("EXTEND" if destination>=0 else "NEW"),"gain":combo.gain,"names":"", "indices":indices.duplicate()}
			option.kind = combo.kind
			option.extension = destination>=0
			option.opponent_gain = int(combo.get("opponent_gain",0))
			option.boss_families = combo.get("boss_families",[]).duplicate()
			option.overcharge_bonus = int(combo.get("overcharge_bonus",0))
			option.charged_count = combo.get("overcharged_slots",[]).count(true)
			option.utility_value=combo.get("utility_value",0.0)
			option.special_notes=combo.get("special_notes",[])
			option.action = "play"
			if combo.get("opponent_gain",0)>0: option.text += " / OPPONENT +%d" % combo.opponent_gain
			if cheat_hints and owner==0:
				var card_names: Array[String] = []
				for member in indices:
					var label: String = card_data(hands[owner][member]).name
					var mark := Traits.kind(hands[owner][member])
					if mark>=0: label += " ["+Traits.NAMES[mark]+"]"
					if specials.is_card(hands[owner][member]): label+=" ["+specials.label(hands[owner][member])+"]"
					if hands[owner][member]==JOKER and combo.has("resolved_ids"):
						var resolved_index: int = combo.resolved_ids.size()-indices.size()+indices.find(member)
						label += " AS "+card_data(combo.resolved_ids[resolved_index]).name
					card_names.append(label)
				option.names = ", ".join(card_names)
				best.all.append(option)
			for index in indices:
				if not best.legal.has(index): best.legal.append(index)
				if cheat_hints and owner==0:
					if not best.hints.has(index): best.hints[index] = []
					best.hints[index].append(option)
			# Score comes first; preserve cards when two plays earn the same points.
			var value: float = (combo.gain-combo.get("opponent_gain",0)+combo.get("utility_value",0.0))*100-indices.size()
			if owner==1 and destination<0:
				for family in combo.get("boss_families",[combo.kind]):
					if Challenge.needed(self,owner,family): value += 12000
			if value>best.value:
				best.indices = indices.duplicate()
				best.target = destination
				best.value = value
	var tried := {}
	for cursor in range(first,order.size()):
		var index: int=order[cursor]
		var id: int=hands[owner][index]
		var identity: String = str(id)+":"+str(ExtraPowers.charged(self,owner,index))
		if tried.has(identity): continue
		tried[identity]=true
		search(owner,indices+[index],cursor+1,best,order)

func reject_play(g, indices: Array) -> void:
	play_warning = preload("res://scripts/play_warning.gd").describe(self,0,indices)
	play_warning_age = 0.0
	message = play_warning.title+". "+play_warning.body
	g.audio.play("BL_cancel",-16)

func play(owner: int, indices: Array, destination: int) -> bool:
	if table_completion.active: return false
	if specials.active() or progression.active or support.pending or round_over or owner!=side: return false
	destination = -1 if melds.is_empty() else 0
	var combo := evaluate(owner,indices,destination)
	if combo.is_empty(): return false
	play_warning.clear()
	var ids: Array = []
	var landing_meld: int = melds.size() if destination<0 else destination
	var previous_name: String = "" if destination<0 else melds[destination].name
	var previous_points: int = 0 if destination<0 else melds[destination].points
	var previous_count: int = 0 if destination<0 else melds[destination].ids.size()
	var landing_count := previous_count+indices.size()
	var played_ids: Array = []
	for index in indices: played_ids.append(hands[owner][index])
	var rolled_special: Dictionary=specials.score(self,owner,played_ids,combo,previous_count>0,true)
	combo.gain+=rolled_special.bonus-int(combo.get("special_bonus",0))
	combo.special_bonus=rolled_special.bonus
	combo.gain -= combo.get("support_bonus",0)
	var support_result: Dictionary = support.score(self,owner,played_ids,combo,previous_count>0,true)
	combo.gain = support_result.gain
	combo.support_events = support_result.events
	combo.support_bonus = support_result.bonus
	if previous_count==0: overcharge_ready[owner]=false
	combo.starter = owner if destination<0 else melds[destination].get("starter",1-owner)
	for index in indices:
		var id: int = hands[owner][index]
		ids.append(id)
		var slot := previous_count+ids.size()-1
		flights.append({"id":id,"meld":landing_meld,"slot":slot,"from":(drag_position+Vector2((ids.size()-1)*28,0) if dragging else hand_center(index,hands[0].size())) if owner==0 else Vector2(720,145),"to":center_card(slot,landing_count),"age":-(ids.size()-1)*PLACE_STAGGER})
	var sorted := indices.duplicate()
	sorted.sort()
	sorted.reverse()
	for index in sorted:
		ExtraPowers.remove(self,owner,index)
		hands[owner].remove_at(index)
	if destination<0:
		combo.ids = ids
		melds.append(combo)
		destination = melds.size()-1
	else:
		combo.ids = melds[destination].ids+ids
		melds[destination] = combo
	for family in combo.get("boss_families",[combo.kind]): Challenge.record(self,owner,family,previous_count>0)
	progression.record_play(owner,combo,previous_count>0)
	extension_chain = extension_chain+1 if previous_count>0 else 0
	mutation_last[owner] = combo.kind
	family_plays[owner][combo.kind] = family_plays[owner].get(combo.kind,0)+1
	if combo.relic_bonus>0: relic_used[owner] = true
	# Existing centre cards slide apart to make room for the new arrivals.
	var overtake: bool = round_scores[owner]<=round_scores[1-owner] and round_scores[owner]+combo.gain>round_scores[1-owner]
	scores[owner] += combo.gain
	round_scores[owner] += combo.gain
	combo.chips=progression.award_chips(owner,combo)
	scores[1-owner] += combo.get("opponent_gain",0)
	round_scores[1-owner] += combo.get("opponent_gain",0)
	banner = combo.name
	announcement = {"kind":combo.kind,"joker":ids.has(JOKER),"ids":combo.ids.duplicate(),"owner":owner,"gain":combo.gain,"upgrade":previous_count>0,"before":previous_name,"old_points":previous_points,"points":combo.points,"new":not discovered.has(combo.name),"base":combo.base_gain,"round_bonus":combo.round_bonus,"relic_bonus":combo.relic_bonus,"power_bonus":combo.power_bonus}
	announcement.card_bonus = combo.get("card_bonus",0)
	announcement.chips=combo.get("chips",0)
	announcement.special_bonus=combo.get("special_bonus",0)
	announcement.overcharge_bonus = combo.get("overcharge_bonus",0)
	announcement.curse_loss = combo.get("curse_loss",0)
	announcement.opponent_gain = combo.get("opponent_gain",0)
	announcement.run_bonus = combo.get("run_bonus",0)
	announcement.boss_penalty = combo.get("boss_penalty",0)
	announcement.overtake = overtake
	announcement.gibs = (combo.gain>=65 or combo.kind=="team") and (turns[owner]+round_number)%3==0
	announcement.support_events = combo.support_events
	announcement.support_bonus = combo.support_bonus
	preload("res://scripts/last_combo.gd").remember(self,combo,owner,ids,previous_points)
	discovered[combo.name] = true
	banner_age = 0
	for placed in ids.size():
		cue("BL_card1" if audio_random.randi_range(0,1)==0 else "BL_card3",PLACE_TRAVEL+placed*PLACE_STAGGER,1.0)
		cue("BL_multhit1" if audio_random.randi_range(0,1)==0 else "BL_multhit2",0.82+placed*0.10,-12)
	for beat in combo.support_events.size():
		cue("BL_whoosh1",1.7+beat*JOKER_BEAT+0.22,-24)
		cue("BL_coin"+str(1+mini(6,beat)),1.7+beat*JOKER_BEAT+JOKER_HIT,-22)
		cue("BL_multhit1" if beat%2==0 else "BL_multhit2",1.7+beat*JOKER_BEAT+JOKER_HIT,-20)
		var entry: Dictionary = combo.support_events[beat]
		if str(entry.get("text","")).begins_with("VARIANT"): cue("BL_polychrome1",1.7+beat*JOKER_BEAT+JOKER_HIT,-27)
	if combo.gain>=65: cue("BL_timpani",1.45,-23)
	cue("DSSGCOCK",0.12,-28)
	if combo.kind in ["rainbow","team","type"]: cue("DSPLASMA" if combo.kind=="rainbow" else "DSFIRSHT",1.05,-20)
	cue("DSBAREXP" if previous_count>0 or combo.gain>=65 else "DSPUNCH",0.72,-20 if combo.gain>=65 else -26)
	cue("DSGETPOW" if previous_count>0 else "DSITEMUP",1.45,-17)
	message = ("YOU" if owner==0 else "CPU")+" played "+combo.name+"."
	if combo.get("opponent_gain",0)>0: message += " Card effects: opponent +%d." % combo.opponent_gain
	specials.commit(self,owner,ids)
	selected.clear()
	target = -1
	end_action(owner)
	return true

func discard_selected(owner: int, indices: Array) -> bool:
	return HandDiscard.perform(self,owner,indices)

func draw_one(owner: int) -> bool:
	if table_completion.active: return false
	if specials.active() or progression.active or support.pending or round_over or side!=owner: return false
	var final_draw: bool = turns[owner]==9
	if final_draw and last_draw_used[owner]:
		if not draw_flights.is_empty(): return false
		message = ("YOU" if owner==0 else "CPU")+": Final turn finished."
		end_action(owner)
		return true
	if final_draw: last_draw_used[owner] = true
	play_warning.clear()
	extension_chain = 0
	progression.recap.draws[owner] += 1
	var joker_draw: int = support.on_draw(owner,draw_pile(owner).size())
	var refill: int=maxi(1,3-hands[owner].size())
	var draw_count: int=mini(draw_pile(owner).size(),refill+joker_draw-1)
	# The utility edition only activates if its extra card really existed.
	if joker_draw==2: support.stats[owner].edition_draw_ready=draw_count>refill
	drew_this_round[owner] = true
	ExtraPowers.sync(self,owner)
	for i in draw_count:
		hands[owner].append(draw_pile(owner).pop_back())
		specials.dealt(self,owner,hands[owner][-1])
		overcharge_cards[owner].append(false)
		draw_flights.append({"owner":owner,"slot":hands[owner].size()-1,"id":hands[owner][-1],"age":-i*0.12})
		cue("BL_card1" if audio_random.randi_range(0,1)==0 else "BL_card3",0.70+i*0.12,1.0)
	if draw_count>0:
		message=("You drew %d card(s) and passed." if owner==0 else "CPU drew %d card(s) and passed.") % draw_count
		if joker_draw==2 and draw_count>refill: message+=" Clown: +1 extra card."
	else: message = "Stock empty. Turn passed."
	if not melds.is_empty():
		var ids: Array = melds[0].ids
		for i in ids.size(): clearing.append({"id":ids[i],"from":center_card(i,ids.size()),"age":-i*0.04})
		discarded.append_array(ids)
		melds.clear()
		flights.clear()
		message += " Table cleared. Opponent leads a new combination."
		target = -1
	selected.clear()
	if final_draw:
		message = ("YOU" if owner==0 else "CPU")+" / LAST DRAW: %d card(s). Table cleared. Play your final combo; discards still work." % draw_count
		cpu_wait = 1.1
	else: end_action(owner)
	return true

func end_action(owner: int) -> void:
	turns[owner] += 1
	if turns[0]>=10 and turns[1]>=10:
		specials.settle(self)
		Challenge.settle(self)
		var winner := -1
		if round_scores[0]!=round_scores[1]: winner = 0 if round_scores[0]>round_scores[1] else 1
		finish_round(winner,"won on round points (%d : %d)" % [round_scores[0],round_scores[1]])
		return
	side = 1-owner
	if turns[side]>=10: side = owner
	cpu_wait = 1.35

func match_winner() -> int:
	if run.enabled and rounds[0]!=rounds[1]: return 0 if rounds[0]>rounds[1] else 1
	if scores[0]==scores[1]: return -1
	return 0 if scores[0]>scores[1] else 1

func finish_round(winner: int, reason: String) -> void:
	if round_over: return
	specials.settle(self)
	Challenge.settle(self)
	if boss>=0 or hands.any(func(hand): return hand.any(func(id): return specials.kind(id)==24)):
		winner = -1 if round_scores[0]==round_scores[1] else (0 if round_scores[0]>round_scores[1] else 1)
		reason = ("won the boss round (%d : %d)" if boss>=0 else "won on round points (%d : %d)") % [round_scores[0],round_scores[1]]
	round_over = true
	boss_outro_age = 0.0 if boss>=0 else 99.0
	round_award_owner = winner
	result_winner = winner
	result_age = 0.0
	if winner>=0:
		cue("DSGETPOW",reveal_duration() if banner_age<reveal_duration() else 0.8,-14)
		rounds[winner] += 1
		scores[winner] += 30
		round_message = ("YOU" if winner==0 else "CPU")+" "+reason+". +30 round-win points!"
	else: round_message = "Tied round. No round bonus."
	round_history.append({"points":[scores[0]-round_start_scores[0],scores[1]-round_start_scores[1]],"winner":winner,"boss_losses":boss_losses.duplicate(),"haunted_losses":specials.runtime.get("haunted_losses",[0,0]).duplicate()})
	finale_sound_step = -1
	finished = (rounds[0]>=3 or rounds[1]>=3 or round_number>=5) if run.enabled else round_number==5
	if finished:
		result_winner = match_winner()
		finale.choose_picture(result_winner)
		run.stage_end(self)
		progression.finalize(self)
		var winner_name := "YOU WIN" if result_winner==0 else ("CPU WINS" if result_winner==1 else "DRAW")
		round_message = winner_name+" / ROUNDS %d : %d / POINTS %d : %d" % [rounds[0],rounds[1],scores[0],scores[1]]

	if result_winner>=0:
		result_variant = result_counts[result_winner]%2
		result_counts[result_winner] += 1

var break_used := [false,false]
var advice_signature := ""
var advice_age := 99.0
var advice_sound_cooldown := 0.0
var break_age := 99.0
var hammer_owner := 0

const TOOLS_TAB := Rect2(34,335,240,45)
const TOOLS_AREA := Rect2(274,325,300,240)
var tools_pinned := false
var tools_hover := 0.0
var tools_reveal := 0.0
func tools_item(index: int) -> Rect2:
	var boxes := [Rect2(310,340,240,45),Rect2(310,395,240,40),Rect2(310,445,240,40),Rect2(310,495,240,40)]
	var rect: Rect2 = boxes[index]
	var enter := clampf((tools_reveal-index*0.08)/0.68,0,1)
	rect.position.x += 30*pow(1-enter,3)
	return rect
func tools_item_shown(index: int) -> bool: return index>=0 and index<4 and tools_reveal>index*0.08+0.05
func tools_visible() -> bool: return tools_pinned or tools_hover>0
func boss_advice() -> Array:
	if boss<0: return []
	var result: Array = []
	for family in Rules.BOSSES[boss].goals:
		result.append(("DONE / " if boss_progress[0].get(family,false) else "NEED / ")+Rules.GOAL_NAMES[family])
	return result
func draw_boss_advice(g) -> void:
	Challenge.hud(g,self)
func draw_tools(g) -> void:
	draw_boss_advice(g)
	var slide: float=smoothstep(0,1,support.drawer[0])
	if slide>=1.0: return
	var tab:=Rect2(TOOLS_TAB.position+Vector2(-320*slide,-12*sin(slide*PI)),TOOLS_TAB.size)
	g.button(tab,"TOOLS / PINNED" if tools_pinned else "TOOLS / HOVER",slide<0.01)
	if slide>0.01: return
	g.ui_help.offer(tab,"TABLE TOOLS","Hover to see all controls. Click to pin open; click again to unpin.")
	if tools_reveal<=0.01: return
	var height := 212*(1-pow(1-tools_reveal,3))
	g.draw_rect(Rect2(298,330,264,height),Color("091619"))
	g.draw_rect(Rect2(298,330,264,height),Color("b78038"),false,2)
	g.draw_line(Vector2(298,330+height),Vector2(562,330+height),Color("ffc66a"),3)
	var labels := ["MAIN MENU","COMBINATIONS","MATCH POWERS","JOKER COLLECTION"]
	for i in labels.size():
		if tools_item_shown(i): g.button(tools_item(i),labels[i],true)
func can_break(owner: int) -> bool:
	return side==owner and not round_over and not melds.is_empty() and not break_used[owner] and draw_flights.is_empty() and banner_age>=reveal_duration() and break_age>=HammerTiming.DURATION
func break_table(owner: int) -> bool:
	if not can_break(owner): return false
	break_used[owner] = true
	var penalty: int = mini(10,maxi(0,round_scores[owner]))
	round_scores[owner] -= penalty
	scores[owner] -= penalty
	for meld in melds:
		for i in meld.ids.size(): clearing.append({"id":meld.ids[i],"from":center_card(i,meld.ids.size()),"age":-HammerTiming.CLEAR_AT,"hammer":true})
		discarded.append_array(meld.ids)
	melds.clear()
	flights.clear()
	selected.clear()
	cancel_drag()
	target = -1
	extension_chain = 0
	break_age = 0.0
	hammer_owner = owner
	support.player_drawer_open = false
	cue("DSBAREXP",HammerTiming.HIT_AT,-8)
	message = ("You broke" if owner==0 else "CPU broke")+" the table! -%d points. Start a new combo; same turn." % penalty
	cpu_wait = HammerTiming.DURATION
	return true
func tick(g, delta: float) -> void:
	chip_stacks.tick(g,self,delta)
	autoplay.manage(g,self,delta)
	if specials.active():
		if is_instance_valid(result_sprite): result_sprite.visible=false
		specials.shop_age+=delta
		return
	if deck_art!="":
		deck_art_age += delta
		return
	if not selection_check.is_empty(): return
	cpu_mugshot.tick(self,delta)
	power_fx_age += delta
	sort_age = minf(1.0,sort_age+delta)
	sort_notice_age+=delta
	play_warning_age += delta
	for event in boss_fx: event.age += delta
	boss_fx = boss_fx.filter(func(event): return event.age<2.3)
	var pointer: Vector2 = g.get_global_mouse_position()
	if not dragging and (TOOLS_TAB.has_point(pointer) or (tools_visible() and TOOLS_AREA.has_point(pointer))): tools_hover = 0.25
	else: tools_hover = maxf(0,tools_hover-delta)
	tools_reveal = move_toward(tools_reveal,1.0 if tools_visible() else 0.0,delta*5.5)
	break_age += delta
	g.position = Vector2(sin(break_age*105),cos(break_age*87))*26*pow(maxf(0,1-(break_age-HammerTiming.HIT_AT)/0.35),2) if g.screen_shake and g.modal=="hell_meld" and break_age>=HammerTiming.HIT_AT else Vector2.ZERO
	if is_instance_valid(result_sprite): result_sprite.visible = false
	if progression.active or progression.recap_open or profile.open:
		support.set_player_drawer(g,false)
		if g.modal=="hell_meld": progression.tick(g,delta)
		return
	if is_instance_valid(result_sprite): result_sprite.visible = false
	if g.modal!="hell_meld" or guide or power_panel or support.pending or support.library or round_intro:
		support.set_player_drawer(g,false)
	support.update_drawers(g.get_global_mouse_position(),delta,g.modal=="hell_meld" and not support.pending and not support.library and not guide and not power_panel and not dragging)
	if support.pending:
		var before: float = support.draft_age
		support.draft_age += delta
		for i in support.offers.size():
			if before<i*0.65+1 and support.draft_age>=i*0.65+1:
				g.audio.play("BL_polychrome1" if int(support.VARIANT_TIER.get(support.offers[i],0))>=3 else "BL_holo1" if support.rarity(support.offers[i])!="COMMON" else "BL_card1",-22)
		return
	if support.library: return
	if support.player_drawer_open: return
	if g.modal!="hell_meld": return
	if guide or power_panel: return
	if round_intro:
		if boss>=0 and round_intro_age<=-5.5: g.audio.play("BL_gong",-23)
		# Animate the current page, but never advance it on a timer.
		if round_intro_age<0: round_intro_age = minf(-0.001,round_intro_age+delta)
		elif round_intro_age<6.6:
			var end: float = (floori(round_intro_age/3.3)+1)*3.3-0.001
			round_intro_age = minf(end,round_intro_age+delta)
		else: round_intro_age += delta
		return
	advice_age+=delta
	advice_sound_cooldown=maxf(0,advice_sound_cooldown-delta)
	if boss>=0 and not round_over and tools_reveal<=0.05:
		var next_advice: String=str([round_number,boss,boss_advice()])
		if next_advice!=advice_signature:
			advice_signature=next_advice
			advice_age=0
			if advice_sound_cooldown<=0:
				g.audio.play("BL_highlight2",-20)
				advice_sound_cooldown=3.0
	var signature := str([overcharge_cards,overcharge_ready,overcharge_used,reload_used,hands[0],melds,side,round_over,cheat_hints,support.slots,support.stats,support.editions,support.edition_levels,support.drained,upgrades,modifier,relic,relic_used,drew_this_round,enhancements,mutation_last,round_scores,run.stage,boss,boss_progress,turns,break_used,last_draw_used,discard_uses,stock.size(),cpu_stock.size(),specials.growth,specials.runtime,can_break(0)])
	if signature!=hint_signature:
		hint_signature = signature
		hint_cards = []
		hint_combos = {}
		hint_all = []
		hint_best_gain = -1
		hint_best_value = -1.0e20
		hint_plan = {}
		if cheat_hints and side==0 and not round_over:
			var moves := best_move(0)
			hint_cards = moves.indices.duplicate()
			hint_combos = moves.hints
			hint_all = moves.all
			hint_plan = moves.get("plan",{})
			if not hint_all.is_empty(): hint_best_value = hint_all[0].value
			for option in hint_all: hint_best_gain = maxi(hint_best_gain,option.gain)
	if draw_flights.is_empty() and not round_over:
		support.reminder_age = minf(support.REMINDER_TIME,support.reminder_age+delta)
	age += delta
	var count_delta := joker_count_delta(delta,g.modal=="hell_meld" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	for sound in sound_cues:
		sound.delay -= count_delta
		if sound.delay<=0: g.audio.play(sound.key,sound.volume)
	sound_cues = sound_cues.filter(func(c): return c.delay>0)
	for card in draw_flights: card.age += delta
	draw_flights = draw_flights.filter(func(c): return c.age<0.85)
	for card in clearing: card.age += delta
	clearing = clearing.filter(func(c): return c.age<0.75)
	while lifts.size()<hands[0].size(): lifts.append(0.0)
	for i in hands[0].size(): lifts[i] = lerpf(float(lifts[i]),32.0 if selected.has(i) else 0.0,1-exp(-delta*15))
	banner_age += count_delta
	if not guide and not power_panel and banner_age>=reveal_duration() and draw_flights.is_empty():
		if table_completion.tick(g,self,delta): return
	if round_over and banner_age>=reveal_duration():
		if boss_outro_active():
			if boss_outro_age==0: g.audio.play("BL_timpani" if Challenge.complete(self,0) else "DSBAREXP",-18)
			boss_outro_age += delta
		else: result_age += delta
		if finished:
			var step := mini(round_history.size(),int(maxf(0,result_age-0.5)/2.0))
			if step!=finale_sound_step:
				finale_sound_step = step
				g.audio.play("DSBAREXP" if step<round_history.size() else "DSGETPOW",-18)
	final_turn_age += delta
	if not round_over and turns[side]==9 and not final_turn_seen[side] and banner_age>=reveal_duration() and draw_flights.is_empty():
		final_turn_seen[side] = true
		final_turn_owner = side
		final_turn_age = 0.0
		g.audio.play("DSGETPOW",-16)
		if side==1 or autoplay.enabled: cpu_wait = maxf(cpu_wait,2.5)
	for flight in flights: flight.age += delta
	flights = flights.filter(func(f): return f.age<PLACE_TRAVEL+PLACE_SETTLE)
	if (side==1 or autoplay.enabled) and not round_over and not guide and banner_age>=reveal_duration() and draw_flights.is_empty():
		cpu_wait -= delta
		if cpu_wait<=0:
			var owner: int=side
			autoplay.actions[owner]+=1
			preload("res://scripts/ai_autoplay.gd").act(self,owner)
	if finished: g.ended = true

func hand_center(index: int, count: int) -> Vector2:
	var step := minf(135,880.0/maxi(1,count-1))
	var x: float = (index-(count-1)/2.0)*step
	return Vector2(835+x,770+pow(absf(x)/600,2)*28)

func draw_sort_notice(g) -> void:
	if sort_notice_age>=2.2: return
	var t:=sort_notice_age
	var enter:=clampf(t/0.32,0,1)
	var fade:=smoothstep(0,0.12,t)*(1-smoothstep(1.8,2.2,t))
	var pop:=1+2.7*pow(enter-1,3)+1.7*pow(enter-1,2)
	var tint: Color={"value":Color("d5afff"),"type":Color("8ce9ce"),"monster":Color("ffd182")}.get(sort_mode,Color("d5afff"))
	g.draw_set_transform(Vector2(835,596+12*pow(1-enter,2)),0,Vector2.ONE*lerpf(0.86,1.0,pop))
	var title: String="SORTED BY "+{"value":"VALUE","type":"SUIT","monster":"MONSTER"}.get(sort_mode,"VALUE")
	var detail: String={"value":"LOW TO HIGH","type":"MATCHING DAMAGE TYPES TOGETHER","monster":"MATCHING MONSTERS TOGETHER"}.get(sort_mode,"LOW TO HIGH")
	var width: float=g.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,27).x
	g.draw_string_outline(g.font,Vector2(-width/2,1),title,HORIZONTAL_ALIGNMENT_LEFT,-1,27,5,Color(0.02,0.08,0.065,fade*0.8))
	g.label_at(Vector2(-width/2,-2),title,27,Color(tint,fade))
	width=g.font.get_string_size(detail,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
	g.label_at(Vector2(-width/2,19),detail,15,Color(0.88,0.96,0.91,fade))
	var sweep:=clampf(t/0.7,0,1)
	var shine:=sin(sweep*PI)*fade
	g.draw_line(Vector2(-115,-29),Vector2(115,-29),Color(tint,fade*0.35),1)
	g.draw_line(Vector2(-115+230*sweep-15,-29),Vector2(-115+230*sweep+15,-29),Color(1,1,1,shine),2)
	for i in 8:
		var x: float=-160+i*45
		var lift:=maxf(0,t-i*0.035)
		var a:=maxf(0,1-lift/0.85)*fade
		var point:=Vector2(x,-12-sin(i*2.7)*11-lift*22)
		g.draw_line(point-Vector2(2,0),point+Vector2(2,0),Color(tint,a),1)
		g.draw_line(point-Vector2(0,2),point+Vector2(0,2),Color(1,1,1,a*0.7),1)
	g.draw_set_transform(Vector2.ZERO)

func next_sort_mode() -> String:
	return {"value":"type","type":"monster","monster":"value"}.get(sort_mode,"value")

func sort_hand(mode: String) -> void:
	if sort_age<0.75 or dragging or not draw_flights.is_empty(): return
	var order: Array = range(hands[0].size())
	var types: Array=preload("res://scripts/card_suits.gd").ORDER
	order.sort_custom(func(a,b):
		var ca: Dictionary = card_data(hands[0][a])
		var cb: Dictionary = card_data(hands[0][b])
		if hands[0][a]==JOKER or hands[0][b]==JOKER:
			return hands[0][a]!=JOKER and hands[0][b]==JOKER
		if mode=="monster" and ca.name!=cb.name: return ca.name<cb.name
		if mode=="type" and ca.type!=cb.type: return types.find(ca.type)<types.find(cb.type)
		if ca.cost!=cb.cost: return ca.cost<cb.cost
		if hands[0][a]!=hands[0][b]: return hands[0][a]<hands[0][b]
		return a<b)
	var old_hand: Array = hands[0].duplicate()
	ExtraPowers.sync(self,0)
	var old_charges: Array = overcharge_cards[0].duplicate()
	var old_selected: Array = selected.duplicate()
	var old_lifts: Array = lifts.duplicate()
	selected.clear()
	lifts.clear()
	sort_origins.clear()
	for i in order.size():
		var source: int = order[i]
		hands[0][i] = old_hand[source]
		overcharge_cards[0][i] = old_charges[source]
		sort_origins.append(hand_center(source,order.size()))
		lifts.append(old_lifts[source] if source<old_lifts.size() else 0.0)
		if old_selected.has(source): selected.append(i)
	sort_age = 0.0
	sort_mode = mode
	sort_notice_age = 0.0
	cue("BL_cardFan2",0.0,5.0)
	for slide in 2:
		cue("BL_cardSlide1" if audio_random.randi_range(0,1)==0 else "BL_cardSlide2",0.06+slide*0.16,1.0)
	hint_signature = ""

func sorted_card_center(index: int) -> Vector2:
	var target := hand_center(index,hands[0].size())
	if index>=sort_origins.size() or sort_age>=0.75: return target
	var t := clampf((sort_age-index*0.015)/0.52,0,1)
	var ease := 1-pow(1-t,3)
	return (sort_origins[index] as Vector2).lerp(target,ease)+Vector2(0,-sin(t*PI)*24)

func center_card(index: int, count: int) -> Vector2:
	return Vector2(805+(index-(count-1)/2.0)*minf(145,790.0/maxi(1,count-1)),410)

func cancel_drag() -> void:
	dragging = false
	pressed_card = -1
	drag_cards.clear()

func reconcile_drag(active: bool, button_down: bool) -> void:
	if pressed_card<0:
		if dragging: cancel_drag()
		return
	if not active or not button_down or side!=0 or round_over or guide or power_panel or progression.active or progression.recap_open or profile.open or support.pending or support.library:
		cancel_drag()

func finish_drag(g, pos: Vector2) -> void:
	if pressed_card<0: return
	var card := pressed_card
	var was_dragging := dragging
	var indices := drag_cards.duplicate()
	# Clear first, including on an invalid drop or a changed menu/turn state.
	cancel_drag()
	if g.modal!="hell_meld" or side!=0 or round_over or guide or power_panel or progression.active or progression.recap_open or profile.open or support.pending or support.library: return
	if card>=hands[0].size() or indices.any(func(index): return index<0 or index>=hands[0].size()): return
	if was_dragging:
		if CENTER.has_point(pos):
			var first_flight := flights.size()
			if not play(0,indices,-1): reject_play(g,indices)
			else:
				for i in range(first_flight,flights.size()): flights[i].from = pos+Vector2((i-first_flight)*28,0)
	elif selected.has(card): selected.erase(card)
	else:
		selected.append(card)
		var head=g.get_node_or_null("TipHead")
		if head!=null: head.remind_selection()

func hand_hit(pos: Vector2) -> int:
	if sort_age<0.75: return -1
	for i in range(hands[0].size()-1,-1,-1):
		var center := hand_center(i,hands[0].size())-Vector2(0,float(lifts[i]) if i<lifts.size() else 0.0)
		if Rect2(center-Vector2(77,105),Vector2(155,210)).has_point(pos): return i
	return -1

func card_explanation(id: int,visual_owner := -1) -> String:
	var data: Dictionary=card_data(id)
	var detail: String="Rank %d, %s damage type. Combine matching monsters, damage types or consecutive ranks; see the field guide for teams." % [data.cost,data.type]
	if data.cost>=6: detail+=" The gold skull stamp marks a HEAVY: rank 6 or higher. One Heavy with two rank 1–2 monsters can form Heavy Escort (24 base points)."
	if preload("res://scripts/card_suits.gd").NAMES.has(data.type): detail+=" Suit: "+preload("res://scripts/card_suits.gd").NAMES[data.type]+". Three or more matching suits can make a Flush."
	if id==JOKER: detail="Romero is a WILD monster card: replaces one missing monster, then keeps that identity while on the table. Support Jokers occupy separate slots."
	if specials.is_card(id): detail+=" "+specials.label(id)+": "+specials.description(self,id)
	var mark:=Traits.kind(id)
	if mark>=0: detail+=" "+Traits.NAMES[mark]+": "+Traits.HELP[mark]+" Only this copy is affected."
	if enhancements.has(id): detail+=" "+enhancements[id]+(": +4 points when played." if enhancements[id]=="GILDED" else ": +8 points when extending the combo on the table.")
	if visual_owner>=0 and support.drained[visual_owner].has(id): detail+=" This player's copies are drained this round: their enhancement is inactive. The opponent's copies are unaffected."
	return detail

func draw_card(g, id: int, center: Vector2, size: Vector2, tilt := 0.0, chosen := false, electric := false, visual_owner := -1, hoverable := true) -> void:
	var local: Vector2 = (g.get_global_mouse_position()-center)/size
	var hovered: bool = hoverable and Rect2(center-size/2,size).has_point(g.get_global_mouse_position()) and not support.pending and not support.library and not power_panel
	if hovered and g.card_finish.hover_card(g,self,id,Rect2(center-size/2,size),false,visual_owner,0,-1,chosen,electric,tilt):
		var d: Dictionary=card_data(id)
		g.ui_help.offer(Rect2(center-size/2,size),d.name,card_explanation(id,visual_owner))
		return
	g.draw_set_transform_matrix(preload("res://scripts/card_tilt.gd").pose(center,local.x,hovered,tilt,g.clock,id+center.x*0.01,local.y))
	var rect := Rect2(-size/2,size)
	var d: Dictionary = card_data(id)
	var mark := Traits.kind(id)
	var print = preload("res://scripts/card_print.gd")
	var print_bg := Color("342151") if id==JOKER else Color("111e20")
	if specials.is_card(id): print_bg=Color(preload("res://scripts/special_card_fx.gd").PALETTES[specials.kind(id)][0])
	var paper: bool=id!=JOKER and mark<0 and not specials.is_card(id) and not enhancements.has(id)
	if paper: preload("res://scripts/monster_card_surface.gd").draw(g,rect,d.type,chosen)
	else: g.draw_style_box(card_style(chosen),rect)
	if id==JOKER: print.wild_surface(g,rect,g.clock)
	Traits.draw(g,id,rect,age)
	preload("res://scripts/special_card_fx.gd").draw(g,id,rect,g.clock)
	if mark in [0,1,2,3]:
		g.card_finish.surface(g,rect.grow(-5),[0,1,2,3][mark],0.6)
	var inactive: bool=visual_owner>=0 and enhancements.has(id) and support.drained[visual_owner].has(id)
	g.ui_help.offer(Rect2(center-size/2,size),d.name,card_explanation(id,visual_owner))
	var family_texture: Texture2D=Roster.texture(id)
	var frames: Array = [family_texture] if family_texture!=null else g.art.textures.get(d.art,[])
	if not frames.is_empty():
		var tex: Texture2D = frames[int(age*2)%frames.size()]
		if family_texture==null: tex=g.card_finish.outline(tex)
		if inactive: tex=g.card_finish.portrait(tex,true)
		var dimensions: Vector2 = tex.get_size()
		dimensions *= minf(size.x*(0.74 if paper else 0.78)/dimensions.x,size.y*(0.52 if specials.is_card(id) or id==JOKER else 0.63)/dimensions.y)
		var portrait_center_y: float=-size.y*0.25+dimensions.y/2
		if family_texture!=null and id!=JOKER: dimensions*=Roster.PORTRAIT_SCALE
		var sprite_rect := Rect2(Vector2(-dimensions.x/2,portrait_center_y-dimensions.y/2),dimensions)
		if specials.is_card(id):
			for offset in [Vector2(-2,0),Vector2(2,0),Vector2(0,2)]:
				g.draw_texture_rect(tex,Rect2(sprite_rect.position+offset,dimensions),false,Color(0,0,0,0.32))
		g.draw_texture_rect(tex,sprite_rect,false)
	if inactive: g.card_finish.effect(g,rect.grow(-5),6,0.48)
	if not paper:
		print.shade(g,Rect2(rect.position+Vector2(4,4),Vector2(size.x-8,42)),print_bg)
		print.shade(g,Rect2(Vector2(rect.position.x+4,rect.end.y-56),Vector2(size.x-8,52)),print_bg,false)
	if enhancements.has(id):
		var enhanced_color := Color("ffd679") if enhancements[id]=="GILDED" else Color("6adfff")
		g.draw_rect(rect.grow(-3),enhanced_color,false,2)
		print.text(g,Vector2(-size.x/2+8,size.y/2-35),enhancements[id]+(" / DRAINED" if inactive else ""),12 if size.x>120 else 8,print.tint(Color("94a09e") if inactive else enhanced_color,print_bg))
	if id==JOKER or enhancements.has(id):
		var perimeter := 2*(size.x+size.y)
		for spark in 20:
			var distance := fposmod(age*95+spark*perimeter/20,perimeter)
			var point := Vector2.ZERO
			if distance<size.x: point = Vector2(distance,0)
			elif distance<size.x+size.y: point = Vector2(size.x,distance-size.x)
			elif distance<2*size.x+size.y: point = Vector2(2*size.x+size.y-distance,size.y)
			else: point = Vector2(0,perimeter-distance)
			var color := Color.from_hsv(fposmod(age*0.2+spark/20.0,1),0.8,1)
			if id!=JOKER: color = Color("ffdf70") if enhancements[id]=="GILDED" else Color("6aeaff")
			g.draw_rect(Rect2(point-size/2-Vector2(2,2),Vector2(4,4)),color)
	if mark>=0:
		print.text(g,Vector2(-size.x/2+8,size.y/2-35),Traits.NAMES[mark],12 if size.x>120 else 8,print.tint(Traits.COLORS[mark],print_bg))
	if specials.is_card(id):
		print.text(g,Vector2(-size.x/2+8,size.y/2-35),specials.label(id),12 if size.x>120 else 8,print.tint(specials.tint(id),print_bg))
	var card_font: Font=preload("res://scripts/card_typography.gd").face()
	var font_size: int = g.readable_size(17) if size.x>120 else 12
	while font_size>8 and card_font.get_string_size(d.name,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>size.x-16: font_size -= 1
	print.text(g,rect.position+Vector2(8,23),d.name,font_size,Color("202824") if paper else print.ink(print_bg),not paper,card_font)
	var stat_size: int=g.readable_size(15) if size.x>120 else 11
	var stat_text: String="WILD" if id==JOKER else "%d / %s" % [d.cost,Roster.display_type(d.type)]
	while stat_size>9 and card_font.get_string_size(stat_text,HORIZONTAL_ALIGNMENT_LEFT,-1,stat_size).x>size.x-16: stat_size-=1
	var stat_point:=Vector2(-size.x/2+8,size.y/2-14)
	if paper:
		# Plain ink reads clearly at hand size; colored suit pips carry the family color.
		print.text(g,stat_point,stat_text,stat_size,Color("202824"),false,card_font)
	else: print.text(g,stat_point,stat_text,stat_size,print.tint(g.TYPE_COLORS.get(d.type,Color("ffe594")),print_bg),true,card_font)
	if id==JOKER:
		for suit in 5:
			preload("res://scripts/card_suits.gd").draw(g,preload("res://scripts/card_suits.gd").ORDER[suit],Vector2((suit-2)*size.x*0.15,size.y/2-42),size.x*0.075,Color.from_hsv(suit/5.0,0.35,1))
	preload("res://scripts/card_suits.gd").corners(g,rect,d.type,d.cost,paper)
	preload("res://scripts/heavy_stamp.gd").draw(g,rect,d.cost)
	if hovered: g.draw_line(rect.position+Vector2(5,3),rect.position+Vector2(size.x-5,3),Color(1,1,1,0.65),2)
	if electric:
		ExtraPowers.border(g,rect.grow(2),age+id)
	g.draw_set_transform(Vector2.ZERO)

func card_style(chosen: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("17312e") if chosen else Color("111e20")
	style.border_color = Color("ffd979") if chosen else Color("889c8d")
	style.set_border_width_all(3 if chosen else 2)
	style.set_corner_radius_all(8)
	style.shadow_color = Color(0,0,0,0.6)
	style.shadow_size = 7
	style.shadow_offset = Vector2(3,5)
	return style

func combo_caption(combo: Dictionary) -> Dictionary:
	var kind: String=combo.get("kind","")
	var title: String=Roster.migrate_combo(combo.get("name","")).trim_suffix(" REINFORCED")
	if kind=="team":
		var recipe: Array=[]
		for team in TEAMS:
			if team.name==title: recipe=team.ids; break
		if title=="ROOT AND SAND": recipe=[19,21]
		if title=="HEAVY ESCORT": return {"label":"NAMED TEAM","recipe":"Recipe: one rank 6+ monster + two rank 1–2 monsters","detail":"This team follows ranks; monster families may differ."}
		if recipe.is_empty(): return {}
		var counts: Dictionary={}
		for id in recipe: counts[id]=int(counts.get(id,0))+1
		var parts: Array[String]=[]
		for id in counts: parts.append((str(counts[id])+"× " if counts[id]>1 else "")+card_data(id).name.capitalize())
		var extra: int=combo.get("ids",combo.get("resolved_ids",recipe)).size()-recipe.size()
		var detail: String="Specific monsters form this team; their families may differ."
		if extra>0: detail="REINFORCED: %d extra copies of these team members (+15 base each)." % extra
		return {"label":"NAMED TEAM","recipe":"Recipe: "+" + ".join(parts),"detail":detail}
	if kind in ["type","rainbow"]:
		var families: Dictionary={}
		for id in combo.get("resolved_ids",combo.get("ids",[])):
			var family: String=combo.get("prism_type",card_data(id).type)
			families[family]=int(families.get(family,0))+1
		var parts: Array[String]=[]
		for family in families: parts.append(str(families[family])+"× "+Roster.display_type(family).capitalize())
		return {"label":"FAMILY COMBO","recipe":"Families: "+" + ".join(parts),"detail":"Match the family pattern; the individual monsters can vary."}
	return {}

func draw(g) -> void:
	if specials.active():
		if is_instance_valid(result_sprite): result_sprite.visible=false
		preload("res://scripts/stage_card_shop.gd").draw(g,self)
		return
	if profile.open:
		profile.draw(g)
		return
	if progression.recap_open:
		progression.draw_recap(g,self)
		return
	if progression.active:
		if guide: draw_guide(g)
		else: progression.draw(g,self)
		return
	if support.pending and not guide:
		support.draw(g,self)
		return
	if round_intro and not guide and not power_panel:
		draw_round_intro(g)
		return
	g.draw_rect(Rect2(0,0,1440,940),Color(0.015,0.07,0.055,0.10))
	if boss>=0:
		var tint := Color.from_hsv(fmod(g.clock*0.12,1.0),0.5,1.0)
		g.label_at(Vector2(340,143),"BOSS / "+Rules.BOSSES[boss].name,24,tint)
		g.ui_help.offer(Rect2(330,115,420,38),Rules.BOSSES[boss].name,Rules.BOSSES[boss].rule+" Separate checklists for both players. The penalty is applied only at round end.")
	for i in hands[1].size():
		if draw_flights.any(func(c): return c.owner==1 and c.slot==i): continue
		draw_back(g,cpu_card(i),Vector2(56,82),0.0,cpu_card_back,ExtraPowers.charged(self,1,i))
	preload("res://scripts/deck_stack.gd").draw(g,self,1)
	preload("res://scripts/hellatro_ui.gd").panel(g,CENTER,Color(0.04,0.12,0.12,0.23),Color("a8b69c") if dragging else Color(0.5,0.7,0.65,0.22))
	if melds.is_empty():
		if break_age>=HammerTiming.DURATION:
			g.label_at(Vector2(535,365),"DROP A COMBINATION HERE",26,g.MUTED)
			g.label_at(Vector2(510,410),"Extend what is left, or draw and pass.",18,g.MUTED)
	else:
		var meld: Dictionary = melds[0]
		var caption:=combo_caption(meld)
		if caption.is_empty(): animated_combo_title(g,meld.name+" / "+str(meld.points)+" POINTS",Vector2(355,285),23,1.0,false)
		else:
			var tint:=Color("edb6c3") if caption.label=="NAMED TEAM" else Color("9acfe7")
			var badge:=Rect2(350,261,116,22)
			g.draw_rect(badge,Color(tint,0.12))
			g.label_at(badge.position+Vector2(6,17),caption.label,16,tint)
			animated_combo_title(g,meld.name+" / "+str(meld.points)+" POINTS",Vector2(480,279),23,1.0,false)
			g.label_at(Vector2(355,301),caption.recipe,20,Color("e6decb"))
			g.label_at(Vector2(355,540),caption.detail,16,tint)
			g.ui_help.offer(Rect2(350,258,915,47),caption.label,caption.recipe+". "+caption.detail)
		var table_hover_index: int=-1
		for slot in range(meld.ids.size()-1,-1,-1):
			var card_pose: Dictionary=celebration_pose(slot,meld.ids.size())
			var card_size: Vector2=Vector2(145,205)*card_pose.scale
			if Rect2(card_pose.center-card_size/2,card_size).has_point(g.get_global_mouse_position()):
				table_hover_index=slot
				break
		for i in (0 if table_completion.active else meld.ids.size()):
			if flights.any(func(f): return f.slot==i and f.age<PLACE_TRAVEL+PLACE_SETTLE): continue
			var impact := clampf((banner_age-0.72)/0.38,0,1)
			var shake := Vector2(sin(banner_age*85),cos(banner_age*69))*(1-impact)*9*float(g.screen_shake) if banner_age>=0.72 else Vector2.ZERO
			var pose := celebration_pose(i,meld.ids.size())
			var charges: Array = meld.get("overcharged_slots",[])
			draw_card(g,meld.ids[i],pose.center+shake,Vector2(145,205)*pose.scale*(1+sin(impact*PI)*0.12),pose.tilt,false,i<charges.size() and charges[i],-1,i==table_hover_index)
	table_completion.draw(g)
	cpu_mugshot.draw(g,self)
	if progression.enabled:
		chip_stacks.draw(g,self,1,Vector2(400,205),1.1)
		chip_stacks.draw(g,self,0,Vector2(400,590),1.1)
	if not melds.is_empty() and melds[0].ids.has(JOKER):
		var slot: int = melds[0].ids.find(JOKER)
		var identity: int = melds[0].get("resolved_ids",melds[0].ids)[slot]
		g.label_at(Vector2(340,575),"ROMERO PLAYS AS: "+card_data(identity).name,14,Color("ffe594"))
	draw_sort_notice(g)
	for i in hands[0].size():
		if dragging and drag_cards.has(i): continue
		if draw_flights.any(func(c): return c.owner==0 and c.slot==i): continue
		var center := sorted_card_center(i)
		if i<lifts.size(): center.y -= float(lifts[i])
		var hint := hint_cards.has(i) and cheat_hints and side==0 and not round_over and banner_age>=reveal_duration() and draw_flights.is_empty()
		var wiggle := sin(age*11+i*0.7) if hint else 0.0
		center.y += wiggle*5
		draw_card(g,hands[0][i],center,Vector2(155,210),(i-(hands[0].size()-1)/2.0)*0.018+wiggle*0.035,selected.has(i) or hint,ExtraPowers.charged(self,0,i),0,i==hand_hit(g.get_global_mouse_position()))
		if hint and hands[0][i]==JOKER:
			var badge := Rect2(center+Vector2(-76,78),Vector2(152,27))
			g.draw_rect(badge,Color("102824"))
			g.draw_rect(badge,Color("80f5bf"),false,2)
			g.label_at(badge.position+Vector2(8,19),"CAN EXTEND" if not melds.is_empty() else "CAN COMBINE",14,Color("80f5bf"))
	if cheat_hints and side==0 and not round_over and banner_age>=reveal_duration():
		var hovered := hand_hit(g.get_global_mouse_position())
		if hint_combos.has(hovered):
			offer_combo_hints(g,Rect2(hand_center(hovered,hands[0].size())-Vector2(85,135),Vector2(170,250)),hint_combos[hovered])
	g.button(PLAY_BUTTON,"PLAY SELECTION",side==0 and not selected.is_empty() and not round_over and banner_age>=reveal_duration())
	g.button(DRAW_BUTTON,FinalPlay.label(self,0),side==0 and not round_over and draw_flights.is_empty() and banner_age>=reveal_duration() and FinalPlay.can_press(self,0))
	g.ui_help.offer(DRAW_BUTTON,"FINAL PLAY" if turns[0]==9 else "DRAW / PASS",FinalPlay.help(self,0)+("\n\n"+g.ui_help.disabled_reason(FinalPlay.label(self,0)) if side!=0 or round_over or not draw_flights.is_empty() or banner_age<reveal_duration() else ""))
	var discard_reason := HandDiscard.issue(self,0,selected)
	g.button(DISCARD_BUTTON,"DISCARD LOCKED" if discard_reason.begins_with("Negative cards") else "DISCARD / %d" % (HandDiscard.LIMIT-discard_uses[0]),discard_reason.is_empty())
	g.ui_help.offer(DISCARD_BUTTON,"REPLACE SELECTED CARDS","Discard selected cards and draw exactly the same number. Two uses per round. Keeps your turn and the current table. "+discard_reason)
	g.button(SORT_BUTTON,"SORT",sort_age>=0.75 and not dragging and draw_flights.is_empty())
	g.ui_help.offer(SORT_BUTTON,"SORT HAND","Cycle Value, Suit (damage type), then Monster. Monster groups identical monsters alphabetically, including special copies. Next: "+{"value":"VALUE","type":"SUIT","monster":"MONSTER"}[next_sort_mode()]+". Selected cards stay selected."+("\n\n"+g.ui_help.disabled_reason("SORT") if sort_age<0.75 or dragging or not draw_flights.is_empty() else ""))
	g.button(GUIDE_BUTTON,"FIELD GUIDE")
	g.button(CLEAR_BUTTON,"CLEAR SELECTION")
	if cheat_hints:
		g.label_at(Vector2(1135,610),"GOD HINTS / HOVER",14,Color("ffe594"))
		offer_combo_hints(g,Rect2(1125,585,250,35),hint_all)
	for flight in flights:
		if flight.age<0 or flight.age>=PLACE_TRAVEL+PLACE_SETTLE: continue
		var t := 1-pow(1-clampf(flight.age/PLACE_TRAVEL,0,1),3)
		var center: Vector2 = flight.from.lerp(flight.to,t)+Vector2(0,-sin(t*PI)*35)
		var pop: float=1.0+0.10*sin(clampf((flight.age-PLACE_TRAVEL)/PLACE_SETTLE,0,1)*PI)
		draw_card(g,flight.id,center,Vector2(155,210).lerp(Vector2(145,205),t)*pop,sin(t*PI)*0.09,true,announcement.get("overcharge_bonus",0)>0)
	for card in clearing:
		if card.age<0:
			if card.get("hammer",false): draw_card(g,card.id,card.from,Vector2(145,205))
			continue
		var t := smoothstep(0,1,clampf(card.age/0.7,0,1))
		draw_card(g,card.id,card.from.lerp(Vector2(1550,520),t)+Vector2(0,-sin(t*PI)*65),Vector2(145,205)*(1-t*0.5),t*0.45)
	if dragging:
		for i in drag_cards.size(): draw_card(g,hands[0][drag_cards[i]],drag_position+Vector2(i*28,-sin(age*5)*3),Vector2(155,210),(i-(drag_cards.size()-1)/2.0)*0.05,true,ExtraPowers.charged(self,0,drag_cards[i]),0)
	for card in draw_flights:
		if card.age<0: continue
		var progress := smoothstep(0,1,clampf(card.age/0.85,0,1))
		var destination := hand_center(card.slot,hands[0].size()) if card.owner==0 else cpu_card(card.slot)
		var origin: Vector2 = DRAW_PILE if card.owner==0 else CPU_DRAW_PILE
		var center: Vector2 = origin.lerp(destination,progress)+Vector2(0,-sin(progress*PI)*(110 if card.owner==0 else 30))
		var size := (Vector2(100,144) if card.owner==0 else Vector2(64,92)).lerp(Vector2(155,210) if card.owner==0 else Vector2(56,82),progress)
		if card.owner==0 and progress>0.55:
			size.x *= maxf(0.08,(progress-0.55)/0.45)
			draw_card(g,card.id,center,size,-sin(progress*PI)*0.18,true,ExtraPowers.charged(self,0,card.slot))
		else: draw_back(g,center,size,sin(progress*PI)*0.18,cpu_card_back if card.owner==1 else "",ExtraPowers.charged(self,card.owner,card.slot))
	effects.draw(g,self)
	preload("res://scripts/play_warning.gd").draw(g,self)
	preload("res://scripts/hellatro_ui.gd").sidebar(g,self)
	if banner_age<reveal_duration():
		draw_combo_projectiles(g)
		draw_announcement(g)
	if guide: draw_guide(g)
	if table_completion.active: return
	if boss_outro_active():
		preload("res://scripts/boss_presentation.gd").outro(g,self)
		return
	if finished and round_over and banner_age>=reveal_duration():
		finale.draw(g,self)
		return
	if round_over and banner_age>=reveal_duration() and not guide:
		if not power_panel:
			if boss>=0: draw_boss_reaction(g)
			else: draw_result_popup(g)
		draw_result_frame(g,Rect2(550,310,850,270))
		g.label_at(Vector2(585,370),"MATCH COMPLETE" if finished else "ROUND COMPLETE",32,g.ORANGE)
		g.label_at(Vector2(585,420),round_message,16,g.INK)
		effects.draw_tally(g,self)
		var losses: Array=specials.runtime.get("haunted_losses",[0,0])
		var note: String="BOSS / YOU -%d / CPU -%d" % boss_losses if boss>=0 else ""
		if losses[0]+losses[1]>0: note+="  HAUNTED / YOU -%d / CPU -%d" % losses
		if note!="": g.label_at(Vector2(585,473),note,15,Color("ffc5ba"))
		g.button(Rect2(590,480,350,60),"PLAY AGAIN" if finished else "NEXT ROUND")
		g.button(Rect2(980,480,350,60),"MAIN MENU")

	if power_panel: draw_powers(g)
	if not power_panel and not guide: support.draw(g,self)
	if not power_panel and not guide and not round_over: preload("res://scripts/table_hammer.gd").power(g,self)
	if not power_panel and not guide and not round_over: ExtraPowers.draw(g,self)
	preload("res://scripts/selection_check.gd").draw(g,self)
	if not power_panel and not guide and not support.pending and not support.library and not round_intro and not round_over: draw_tools(g)
	if round_intro and not support.pending and not guide: draw_round_intro(g)
	if not guide and not power_panel and not round_over and not support.player_drawer_open and deck_art=="": draw_final_turn(g)
	preload("res://scripts/deck_art_preview.gd").draw(g,self)

func draw_final_turn(g) -> void:
	if final_turn_owner<0 or final_turn_owner!=side or turns[side]!=9 or final_turn_age>=2.7: return
	var enter: float=1.0-pow(1.0-clampf(final_turn_age/0.3,0,1),3)
	var alpha: float=enter*(1.0-smoothstep(2.1,2.7,final_turn_age))
	var accent := Color("ffd16c") if side==0 else Color("ff8957")
	var center:=Vector2(720,410+(1.0-enter)*45)
	var box:=Rect2(center-Vector2(340,85),Vector2(680,170))
	for ring in range(4,0,-1):
		g.draw_rect(box.grow(ring*5),Color(accent,alpha*0.035*(5-ring)),false,2)
	var style:=StyleBoxFlat.new()
	style.bg_color=Color(0.035,0.065,0.08,alpha*0.96)
	style.border_color=Color(accent,alpha)
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	g.draw_style_box(style,box)
	for direction in [-1,1]:
		var start:=center+Vector2(direction*300,-57)
		g.draw_line(start,start+Vector2(-direction*125*enter,0),Color(accent,alpha),4)
		g.draw_line(start+Vector2(0,114),start+Vector2(-direction*125*enter,114),Color(accent,alpha),4)
	var title_size: int=roundi(54+8*sin(enter*PI))
	centered_at(g,"FINAL PLAY",center+Vector2(0,6),title_size,Color(accent,alpha))
	centered_at(g,"YOUR LAST TURN" if side==0 else cpu_mugshot.display_name(self)+" / LAST TURN",center+Vector2(0,45),23,Color(1,0.96,0.85,alpha))

func draw_result_frame(g, rect: Rect2) -> void:
	var trim := Color("e9a344")
	g.draw_rect(Rect2(rect.position+Vector2(7,9),rect.size),Color(0,0,0,0.65))
	g.draw_rect(rect.grow(6),Color("080c0c"))
	g.draw_rect(rect,Color("303a3a"))
	g.draw_rect(rect.grow(-5),Color("0b1718"))
	g.draw_rect(rect.grow(-1),Color("65716b"),false,2)
	g.draw_rect(rect.grow(-7),trim.darkened(0.4),false,1)
	# Riveted corner plates and bright angular brackets.
	for corner in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,1)]:
		var point: Vector2 = rect.position+rect.size*corner
		var inward: Vector2 = Vector2.ONE-corner*2
		var plate := Rect2(point+Vector2(-23 if corner.x>0 else 0,-23 if corner.y>0 else 0),Vector2(23,23))
		g.draw_rect(plate,Color("424c47"))
		g.draw_circle(point+inward*12,3,Color("0b1010"))
		g.draw_circle(point+inward*11,1,Color("b4b6a0"))
		g.draw_line(point+Vector2(inward.x*37,0),point,trim,3)
		g.draw_line(point,point+Vector2(0,inward.y*37),trim,3)
	# Short animated energy strip, kept within the top metal rail.
	var travel := fposmod(result_age*100.0,rect.size.x-160.0)
	var start := rect.position+Vector2(45+travel,2)
	g.draw_line(start,start+Vector2(55,0),Color("ffe3a0"),3)
	g.draw_line(rect.position+Vector2(30,95),rect.position+Vector2(rect.size.x-30,95),Color("3c4942"),1)

func boss_remark() -> String:
	if boss>=0:
		return "You cleared my checklist. No penalty!" if Challenge.complete(self,0) else "Checklist unfinished. I take %d%% of your round score." % Challenge.penalty_percent(self,0)
	return "A draw? Hell demands a rematch!"

func draw_boss_reaction(g) -> void:
	# Fit the entire monster inside the left column, with room for its horns/feet.
	var arrival := 1.0-pow(1.0-clampf(result_age/0.9,0,1),3)
	var top := lerpf(960.0,320.0,arrival)
	preload("res://scripts/presentation_fx.gd").vortex(g,Vector2(720,380),250,g.clock,Color("e975ff"),1.0)
	g.frontend.draw_monster(g,["BOSS","CYBR","FATT"][boss],Rect2(30,top,390,560))
	if result_age<0.65: return
	var box := Rect2(30,150,400,145)
	g.draw_rect(box,Color("101e22"))
	g.draw_rect(box,Color("ffb35f"),false,2)
	g.label_at(box.position+Vector2(15,28),Rules.BOSSES[boss].name,19,g.ORANGE)
	var line := ""
	var y := 60
	for word in boss_remark().split(" "):
		if g.font.get_string_size(line+word,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x>365:
			g.label_at(box.position+Vector2(15,y),line,18,g.INK)
			y += 25
			line = ""
		line += word+" "
	g.label_at(box.position+Vector2(15,y),line,18,g.INK)

func draw_result_popup(g) -> void:
	if result_winner<0: return
	var key := "%s-win-%d" % ["player" if result_winner==0 else "cpu",result_variant+1]
	if not result_art.has(key):
		result_art[key] = load("res://assets/results/"+key+".png")
	var texture: Texture2D = result_art[key]
	if texture==null: return
	# Rise from below the viewport, leaving the result text and buttons clear.
	var progress := clampf(result_age/0.8,0.0,1.0)
	var eased := 1.0-pow(1.0-progress,3.0)
	var size := texture.get_size()*(880.0/texture.get_height())
	var top := lerpf(960.0,80.0,eased)
	draw_outlined_result(g,texture,Vector2(20,top),880.0/texture.get_height())

func draw_outlined_result(g, texture: Texture2D, pos: Vector2, art_scale: float) -> void:
	if not is_instance_valid(result_sprite):
		result_sprite = Sprite2D.new()
		result_sprite.centered = false
		var outline := ShaderMaterial.new()
		outline.shader = load("res://assets/shaders/result_outline.gdshader")
		result_sprite.material = outline
		g.add_child(result_sprite)
	result_sprite.texture = texture
	result_sprite.position = pos
	result_sprite.scale = Vector2.ONE*art_scale
	result_sprite.material.set_shader_parameter("source_pixels_per_screen_pixel",1.0/art_scale)
	result_sprite.visible = true

func handle(g, event: InputEvent) -> void:
	if table_completion.active: return
	if autoplay.feed(g,self,event): return
	if autoplay.enabled and event is InputEventMouseButton and event.pressed: autoplay.timer=0
	if specials.active():
		preload("res://scripts/stage_card_shop.gd").handle(g,self,event)
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed and pressed_card>=0:
		finish_drag(g,event.position)
		return
	if profile.open:
		profile.handle(event)
		return
	if progression.recap_open:
		if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE: progression.recap_open = false
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			if Rect2(350,780,300,50).has_point(event.position): profile.open = true
			if Rect2(790,780,300,50).has_point(event.position): progression.recap_open = false
		return
	if guide:
		preload("res://scripts/guide_catalog.gd").handle(g,self,event)
		return
	if progression.active:
		progression.handle(g,self,event)
		return
	if deck_art!="":
		if (event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE) or (event is InputEventMouseButton and event.pressed):
			deck_art=""
			g.audio.play("BL_cardSlide2",-18)
		return
	if event is InputEventKey and event.keycode==KEY_SPACE and not event.pressed:
		support.set_player_drawer(g,false)
		return
	if not selection_check.is_empty():
		if (event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE) or (event is InputEventMouseButton and event.pressed): selection_check.clear()
		return
	if joker_counting() and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: return
	if break_age<HammerTiming.DURATION: return
	if power_fx_age<1.4: return
	if boss_outro_active():
		if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_ESCAPE]: boss_outro_age = 4.2
		if event is InputEventMouseButton and event.pressed and Rect2(1030,748,240,49).has_point(event.position): boss_outro_age = 4.2
		return
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if preload("res://scripts/boss_presentation.gd").open_goal_guide(g,self,event.position): return
	if round_intro and not support.pending and not guide:
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and Rect2(1120,810,180,45).has_point(event.position): advance_round_intro()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and not round_over and not power_panel and not support.pending and not support.library and support.drawer[0]<0.01:
		if Rect2(DRAW_PILE-Vector2(55,80),Vector2(115,170)).has_point(event.position) and not stock.is_empty():
			cancel_drag()
			profile.ensure_loaded()
			deck_art=profile.selected
			deck_art_age=0.0
			g.ui_help.reset()
			g.audio.play("BL_card1",-16)
			return
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and side==0 and not round_over and not power_panel and not support.pending and not support.library and not support.player_drawer_open and draw_flights.is_empty() and banner_age>=reveal_duration():
		cancel_drag()
		selection_check=preload("res://scripts/selection_check.gd").inspect(self)
		g.audio.play("BL_button",-20)
		return
	if not power_panel and not guide and not round_over and not support.pending and not support.library and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and preload("res://scripts/hellatro_ui.gd").sidebar_details_visible(self) and preload("res://scripts/last_combo.gd").RECT.has_point(event.position):
		if preload("res://scripts/last_combo.gd").open(g,self): return
	if preload("res://scripts/hellatro_ui.gd").sidebar_details_visible(self) and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and Rect2(159,860,114,42).has_point(event.position):
		g.unlock_shop.open(g)
		return
	if support.player_drawer_open and support.drawer[0]>0.1 and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for which in 2:
			if ExtraPowers.rect(self,which).has_point(event.position):
				ExtraPowers.activate(self,0,which)
				return
	if support.player_drawer_open and support.drawer[0]>0.1 and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and preload("res://scripts/table_hammer.gd").power_rect(self).has_point(event.position):
		break_table(0)
		return
	if not power_panel and not guide and support.handle(g,self,event): return
	if event is InputEventKey and event.pressed and not event.echo and event.unicode>=32:
		cheat_buffer = (cheat_buffer+String.chr(event.unicode).to_lower()).right(HINT_CHEAT.length())
		if cheat_buffer==HINT_CHEAT:
			cheat_hints = not cheat_hints
			cheat_buffer = ""
			hint_signature = ""
			message = "ROMERO GOD: combo hints "+("ON. Playable cards wiggle." if cheat_hints else "OFF.")
			g.audio.play("DSGETPOW" if cheat_hints else "DSSWTCHN",-16)
			return
	if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		if pressed_card>=0: cancel_drag()
		elif power_panel:
			power_panel = false
		elif guide: guide = false
		else: g.frontend.open(g)
		return
	if event is InputEventMouseMotion and pressed_card>=0:
		drag_position = event.position
		if not dragging and press_position.distance_to(drag_position)>9:
			dragging = true
			drag_cards = selected.duplicate() if selected.has(pressed_card) else [pressed_card]
		return
	if not (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT): return
	var pos: Vector2 = event.position
	if not event.pressed:
		return
	if power_panel:
		if preload("res://scripts/hellatro_ui.gd").sidebar_details_visible(self) and Rect2(35,802,238,42).has_point(pos): progression.recap_open = true; return
		if preload("res://scripts/hellatro_ui.gd").sidebar_details_visible(self) and Rect2(35,860,114,42).has_point(pos):
			g.frontend.open(g)
			g.modal = "options"
			return
		if Rect2(600,790,240,50).has_point(pos): power_panel = false
		return
	if guide:
		if Rect2(190,760,210,50).has_point(pos): guide_page = posmod(guide_page-1,GUIDE_PAGES)
		elif Rect2(1040,760,210,50).has_point(pos): guide_page = (guide_page+1)%GUIDE_PAGES
		elif Rect2(600,760,240,50).has_point(pos): guide = false
		return
	if round_over:
		if banner_age<reveal_duration(): return
		if finished:
			if not finale.done(self):
				if Rect2(1120,820,220,40).has_point(pos): result_age = finale.duration(self)
				return
			if not profile.pending_score.is_empty() and (Rect2(550,800,340,55).has_point(pos) or Rect2(960,800,340,55).has_point(pos)):
				g.frontend.show_scores(g)
				return
			if Rect2(1040,705,280,48).has_point(pos): progression.recap_open = true
			elif Rect2(550,800,340,55).has_point(pos):
				if run.enabled and result_winner!=1: run.continue_stage(g,self)
				else: start(g)
			elif Rect2(960,800,340,55).has_point(pos): g.frontend.open(g)
			return
		if Rect2(590,480,350,60).has_point(pos):
			if finished: start(g)
			else: continue_round()
		elif Rect2(980,480,350,60).has_point(pos): g.frontend.open(g)
		return
	if preload("res://scripts/hellatro_ui.gd").sidebar_details_visible(self) and Rect2(35,802,238,42).has_point(pos): progression.recap_open = true; return
	if preload("res://scripts/hellatro_ui.gd").sidebar_details_visible(self) and Rect2(35,860,114,42).has_point(pos):
		g.frontend.open(g)
		g.modal = "options"
		return
	if support.drawer[0]<0.01 and TOOLS_TAB.has_point(pos):
		tools_pinned = not tools_pinned
		tools_hover = 0.25
		return
	if support.drawer[0]<0.01 and tools_visible() and TOOLS_AREA.has_point(pos):
		if tools_item_shown(0) and tools_item(0).has_point(pos):
			cancel_drag()
			g.frontend.open(g)
		elif tools_item_shown(1) and tools_item(1).has_point(pos): open_guide_contents()
		elif tools_item_shown(2) and tools_item(2).has_point(pos): power_panel = true
		elif tools_item_shown(3) and tools_item(3).has_point(pos): support.library = true
		return
	if side==0 and banner_age>=reveal_duration() and draw_flights.is_empty():
		if PLAY_BUTTON.has_point(pos):
			if sort_age>=0.75 and not play(0,selected.duplicate(),-1): reject_play(g,selected.duplicate())
		elif DRAW_BUTTON.has_point(pos) or Rect2(DRAW_PILE-Vector2(55,80),Vector2(115,170)).has_point(pos):
			if sort_age>=0.75:
				draw_one(0)
		elif DISCARD_BUTTON.has_point(pos):
			discard_selected(0,selected.duplicate())
		elif SORT_BUTTON.has_point(pos):
			sort_hand(next_sort_mode())
		elif GUIDE_BUTTON.has_point(pos):
			open_guide_contents()
		elif CLEAR_BUTTON.has_point(pos): selected.clear()
		else:
			pressed_card = hand_hit(pos)
			press_position = pos
			drag_position = pos

func centered(g, text: String, y: float, size: int, color: Color) -> void:
	g.draw_string_outline(g.font,Vector2(-g.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,3,Color(0,0,0,color.a))
	g.draw_string(g.font,Vector2(-g.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func animated_combo_title(g, text: String, origin: Vector2, size: int, alpha := 1.0, align_center := true) -> void:
	var width: float = g.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var x: float = origin.x-width/2.0 if align_center else origin.x
	for i in text.length():
		var letter := text.substr(i,1)
		var phase: float = g.clock*3.0-i*0.38
		var lift := sin(phase)*2.5
		var shine := pow(maxf(0.0,sin(phase*0.7)),8.0)
		var tint := Color("efac4d").lerp(Color("fff6c5"),shine)
		tint.a = alpha
		var point := Vector2(x,origin.y+lift)
		g.draw_string_outline(g.font,point,letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color(0,0,0,alpha))
		g.draw_string(g.font,point+Vector2(0,2),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(0.55,0.12,0.02,alpha*0.7))
		g.draw_string(g.font,point,letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)
		x += g.font.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

func draw_announcement(g) -> void:
	if announcement.is_empty(): return
	var t := banner_age-0.72
	if t<0: return
	var upgraded: bool = announcement.upgrade
	var tint := Color("ffb05c") if announcement.owner==1 else Color("8fffe0")
	var fade := clampf((reveal_duration()-banner_age)/0.4,0,1)
	var punch := 1.0+pow(1-clampf(t/0.28,0,1),2)*(0.65 if upgraded else 0.4)
	var force := 1.0 if upgraded else 0.55
	if t<0.3: g.card_finish.effect(g,Rect2(Vector2(805,410)-Vector2.ONE*(150+t*500),Vector2.ONE*(300+t*1000)),12,(1-t/0.3)*0.65*force,tint)
	for i in 40 if upgraded else 22:
		var angle := i*2.39996
		var distance := 70+t*(160+(i%5)*55)
		var pos := Vector2(720,390)+Vector2(cos(angle)*1.7,sin(angle))*distance
		var alpha := clampf(1-t/1.1,0,1)
		g.draw_rect(Rect2(pos,Vector2(5+i%4,5+i%4)),Color(tint,alpha))
	g.draw_set_transform(Vector2(720+sin(t*74)*maxf(0,1-t/0.3)*minf(14,announcement.gain/7.0)*float(g.screen_shake),220),0,Vector2.ONE*punch)
	g.draw_rect(Rect2(-540,-10,1080,155),Color(0.025,0.045,0.04,0.96*fade))
	g.draw_line(Vector2(-540,-10),Vector2(540,-10),Color(tint,fade),4 if upgraded else 2)
	for i in 16 if upgraded else 8:
		var angle := i*TAU/(16 if upgraded else 8)
		var origin := Vector2(cos(angle)*490,sin(angle)*65+60)
		g.draw_line(origin,origin+Vector2(cos(angle),sin(angle))*minf(t*75,40),Color(tint,fade*(1-clampf(t/1.4,0,1))),3)
	centered(g,("CPU" if announcement.owner==1 else "YOU")+(" / COMBO UPGRADED!" if upgraded else " / COMBO PLAYED!"),16,18,Color(tint,fade))
	var title_size := 44 if upgraded else 36
	while g.font.get_string_size(banner,HORIZONTAL_ALIGNMENT_LEFT,-1,title_size).x>1020: title_size -= 1
	animated_combo_title(g,banner,Vector2(0,58),title_size,fade)
	var support_events: Array = announcement.get("support_events",[])
	var initial_gain: int = announcement.gain-announcement.get("support_bonus",0)
	var gain := int(round(effects.gain_shown(self)))
	var joker_time := banner_age-1.7
	centered(g,"+%d POINTS" % gain,102,38 if upgraded else 32,Color(tint,fade))
	var detail := "%d TOTAL" % announcement.points
	if upgraded: detail = "%d > %d / HALF INCREASE: +%d BASE" % [announcement.old_points,announcement.points,announcement.base]
	if announcement.get("round_bonus",0)>0 or announcement.get("relic_bonus",0)>0 or announcement.get("power_bonus",0)>0:
		detail = ("%d HALF BASE + %d ROUND + %d RELIC + %d POWERS" if upgraded else "%d BASE + %d ROUND + %d RELIC + %d POWERS") % [announcement.base,announcement.round_bonus,announcement.relic_bonus,announcement.get("power_bonus",0)]
	elif announcement.new: detail += " / FIRST SIGHTING"
	if announcement.get("special_bonus",0)!=0: detail+=" / SPECIAL %+d" % announcement.special_bonus
	if announcement.get("card_bonus",0)>0: detail += " + %d CARDS" % announcement.card_bonus
	if announcement.get("overcharge_bonus",0)>0: detail += " + %d OVERCHARGE" % announcement.overcharge_bonus
	if announcement.get("curse_loss",0)>0: detail += " - %d CURSE" % announcement.curse_loss
	if announcement.get("opponent_gain",0)>0: detail += " / RIVAL +%d CARDS" % announcement.opponent_gain
	if announcement.get("support_bonus",0)>0: detail += " + %d JOKERS" % announcement.support_bonus
	if announcement.get("run_bonus",0)>0: detail += " / RUN +%d" % announcement.run_bonus
	if announcement.get("boss_penalty",0)>0: detail += " / BOSS -%d" % announcement.boss_penalty
	centered(g,detail,130,14,Color(0.85,0.88,0.8,fade))
	if not support_events.is_empty() and joker_time>=0:
		var event: Dictionary = support_events[mini(support_events.size()-1,int(joker_time/JOKER_BEAT))]
		centered(g,support.DATA[event.id][1]+" / "+event.text,160,19,Color("ffe594")*Color(1,1,1,fade))
	g.draw_set_transform(Vector2.ZERO)

func open_family_guide(g, family: String) -> bool:
	var titles := {"set":"IDENTICAL MONSTERS","pairs":"TWO ARMIES","type":"DAMAGE TYPE FLUSHES","run":"THE MONSTER MARCH","rainbow":"ALLIANCES","team":"NAMED TEAMS"}
	if not titles.has(family): return false
	var pages := guide_pages()
	for i in pages.size():
		if pages[i].title!=titles[family]: continue
		cancel_drag()
		support.set_player_drawer(g,false)
		guide_page = i
		guide_index = false
		guide_tab = preload("res://scripts/guide_catalog.gd").category(pages[i])
		guide = true
		g.ui_help.reset()
		g.audio.play("BL_button",-20)
		return true
	return false

func guide_pages() -> Array:
	var pages := [
		{"title":"IDENTICAL MONSTERS", "ids":[0,0,0], "rule":"2+ copies of ONE monster. Add another copy to upgrade.", "path":"GOBLIN MISCHIEF 10 > GOBLIN PACK 30 > GOBLIN INFERNO 60", "tip":"Adding one Goblin earns 10 base points: half the 20-point increase."},
		{"title":"TWO ARMIES", "ids":[0,0,2,2,2], "rule":"Two monster identities, at least TWO copies of each.", "path":"DOUBLE TROUBLE 25 > FULL HOUSE 45 > TWIN LEGIONS 65", "tip":"A pair can become two pairs. Four copies in either army: WAR COUNCIL."},
		{"title":"DAMAGE TYPE FLUSHES", "ids":[0,0,18], "rule":"3+ cards with the SAME damage type. Duplicate monsters count.", "path":"SMALL FLUSH 20 > FLUSH 40 > FULL FLUSH 60 / then +20 per card", "tip":"Uses Type upgrades. Keep every table card. Add cards to make any valid combo with a higher base value."},
		{"title":"THE MONSTER MARCH", "ids":[0,2,19], "rule":"3+ DIFFERENT monsters with consecutive printed costs.", "path":"MONSTER MARCH 20 > GRAND PARADE 40 > ROYAL PROCESSION 60", "tip":"Add a cost at either end. Costs are ranks here, not energy payments."},
		{"title":"GRAND ALLIANCE", "ids":[0,1,2,5,8], "rule":"FIVE cards: one FIRE, BULLET, MELEE, ENERGY and ROCKET.", "path":"GRAND ALLIANCE / 65 POINTS / A COMPLETE FIVE-CARD FINISH", "tip":"Extend with another complete set of five types for DOUBLE ALLIANCE."},
		{"title":"READ THE TABLE", "ids":[0,0,0,0], "rule":"Keep all table cards and add cards to make any stronger combo. Extensions earn HALF the base increase, rounded down. Bonuses stay full.", "path":"GOBLIN PAIR: 10 > GOBLIN PACK: 30 / extension earns +10 base", "tip":"Draw whenever you want: take at least one card, refill to three if low, clear the table and pass."}
	]
	pages.append({"title":"EQUAL FOOTING","family":"set","ids":[4,1,0,10],"rule":"FOUR or more DIFFERENT monsters with the SAME printed rank. Damage types can differ. Duplicate monsters do not count.","path":"4 MONSTERS: 30 BASE / 5: 45 / then +15 per extra distinct monster","tip":"Uses Set upgrades and completes a Set boss goal on a fresh play. Add a different monster of the same rank to extend: +7 base points. The highest-scoring valid combo wins overlaps."})
	pages.append({"title":"COMBO COMPLETE / AUTOMATIC CLEAR","ids":[],"rule":"When no possible card additions can make a stronger combo, the table dissolves after scoring. Your points stay earned.","path":"NO TURN OR POWER COST / THE NEXT PLAYER CAN START A NEW COMBO","tip":"The check includes both decks, Wild cards, rule Jokers and recoverable discards. Having no extension in your current hand alone does not clear the table."})
	pages.append({"title":"NAMED TEAMS","ids":[6,16,7],"rule":"Named Teams follow a specific recipe. Feybound Pact needs Owlbear + Satyr + Orc. Their families do not have to match.","path":"NAMED TEAM: specific monsters / FAMILY COMBO: matching family pattern","tip":"Reinforced means extra copies of the listed team members (+15 base each). Heavy Escort uses a rank recipe instead. A Wild card can fill one missing monster."})
	for team in TEAMS:
		pages.append({"title":team.name,"family":"team","ids":team.ids,"rule":team.get("rule","Play these named monsters together: 35 points. Their families may differ."),"path":"NAMED TEAM / Reinforced: extra copies of these members, +15 base each.","tip":"Match the pictured monsters, including required duplicates. Family matching belongs to family combos such as Flushes. A Wild card can fill one missing member."})
	pages.append({"title":"ROUND MODIFIERS","ids":[0,7,18],"rule":"One random rule per round, shared by BOTH players.","path":"WILD RALLY: +5 per new Fire card / ESCALATION: +8 per extension", "tip":"WAR BANDS: +10 per named-team play. Bonuses do not inflate table combo value."})
	pages.append({"title":"ROUND CHARMS","ids":[],"rule":"Both sides receive the same relic, with ONE use each per round.","path":"BATTLE FURY: first extension +15 / ANCIENT CHARM: first 3+ card play +12", "tip":"LUCKY TOKEN: draw, then play for +10. Automatic trigger; resets next round."})
	pages.append({"title":"DOUBLE ALLIANCE","ids":[1,8,14,16,7],"rule":"Add a SECOND complete set: one card of EACH damage type.","path":"GRAND ALLIANCE 65 > DOUBLE ALLIANCE 150 > x3 235", "tip":"Play all five together. Each complete added set scores +85 base points."})
	pages.append({"title":"TRIPLE THREAT","family":"pairs","ids":[7,7,6,6,8,8],"rule":"Two copies of each of THREE MONSTERS: 65 base points. Here: 2 Orcs + 2 Owlbears + 2 Death Knights. Damage types don't matter.","path":"ARMY / THREE MATCHING MONSTER PAIRS","tip":"Triple Alliance is different: six different monsters, with 2 cards of each of 3 damage types. More monster pairs form Legion Council."})
	pages.append({"title":"TRIPLE THREAT REINFORCED","family":"pairs","ids":[7,7,7,6,6,8,8],"rule":"Three matching monster pairs, plus extra copies of those same monsters. Here: 3 Orcs + 2 Owlbears + 2 Death Knights.","path":"65 BASE + 20 PER EXTRA CARD / THIS EXAMPLE: 85 BASE","tip":"This is an Army, not Triple Alliance. On an existing table, you earn half the base increase; bonuses are added normally."})
	pages.append({"title":"DOUBLE MARCH","family":"run","ids":[0,0,2,2,19,19],"rule":"Two cards of each consecutive rank, with at least THREE ranks. Example: 1, 1, 2, 2, 3, 3.","path":"70 BASE / +30 PER EXTRA PAIRED RANK","tip":"You can double an existing March by adding its missing ranks together. Duplicate monsters can form the paired ranks."})
	pages.append({"title":"WILD CARD / THE JOKER","ids":[0,JOKER],"rule":"One Wild card in the 81-card deck. Wild: fills ONE missing monster.","path":"The highest-scoring legal identity is chosen automatically when played.","tip":"His identity then locks for this pile. Wild cards earn no Wild Rally bonus."})
	pages.append({"title":"ROUND BONUSES","ids":[],"rule":"Each round has an automatic bonus and a one-use relic. The same rules apply to both players.","path":"HOT STREAK rewards a change of combo family. RISING BANNERS rewards extensions: +4, +8, +12, up to +20.","tip":"No between-round upgrade choices. Buy a Combo Upgrade pack in the shop if you want a permanent family bonus."})
	pages.append({"title":"TRADING POST & PACKS","ids":[],"rule":"Both players get 5 chips per round, plus up to 5 from combos. Base gain 10+: +1; 40+: +2; 75+: +3. Extensions use their reduced base gain.","path":"Standard / Rare / Legendary packs. Rare unlocks at stage 2; Legendary at stage 4. Preview packs before buying. Reserve one shop Joker for free; its edition and price stay through rerolls and later shops until bought or released.","tip":"Joker packs: 5/9/13 chips. Edition: 4/6/9 chips. Combo: 4/6/10 chips. Five green chips combine into one yellow; five yellow into one red. Stage Card Shop Supply stays separate."})
	pages.append({"title":"JOKER EDITIONS","ids":[],"rule":"Editions activate only when their own Joker scores, grows or changes the rules. Golden adds 30% of its bonus (round up, max +6); utility triggers give +6.","path":"Bloodstained / Golden / Plasma / Holographic / Haunted / Infernal / Frozen / Void", "tip":"Plasma: +2 per NEW card (max +6) when its Joker activates. Draw effects ready the next scoring play that round. One edition per Joker. Edition bonuses require their host to activate."})
	pages.append({"title":"NAMED JOKER VARIANTS","ids":[],"rule":"Every base Joker has four hidden variants. Find them in run offers and packs; the collection shows only base Jokers.","path":"Rare / Epic / Legendary / Mythic unlock at stages 2 / 3 / 4 / 6. Discovery odds rise with stage depth.","tip":"Variants keep their own ability and can also receive an edition. One Joker from each base family may be held at a time."})
	pages.append({"title":"ENDLESS RUNS","ids":[],"rule":"Win best-of-five stages to keep your build. First to 3 round wins advances. At round 5: round wins decide, then points; exact draws replay the stage.","path":"Stage 2: stronger Twin Alliance + Rare packs. Stage 3: Twin Trinity. Stage 4: Chaos March + Legendary packs.","tip":"CPU gains +3 per scoring play per stage after the first. Both sides gain +2 per extra stage on extensions or 4+ cards. Saves automatically. Run score is cumulative; losing ends the run."})
	pages.append({"title":"BOSS ROUNDS","ids":[],"rule":"Rounds 3 and 5: complete your own checklist before both players finish their 10 turns. Start new combos; extensions do not count. The CPU has the same goals.","sections":[
		{"title":"THE TAX COLLECTOR / TWO OBJECTIVES","body":"Score a Monster Set AND a March during this round. A pair or Equal Footing counts as a Set. Start both on a clear table; extensions do not count.","color":"ffbf7b"},
		{"title":"THE GATEKEEPER / TWO OBJECTIVES","body":"Score a Type Combo AND a Named Team. A Flush counts as a Type Combo; ROOT AND SAND is an easy two-card team.","color":"8ce2d4"},
		{"title":"THE GLUTTON / THREE OBJECTIVES","body":"Score a Monster Set, an Army AND a Type Combo. Two pairs or a Full House count as an Army.","color":"d0abef"}
	]})
	pages.append({"title":"STAGE COMBO REWARDS","ids":[],"rule":"These rewards open as you progress through an endless run. You do not need a special Joker.","sections":[
		{"title":"STAGE 2 / STRONGER TWIN ALLIANCE","body":"Four different monsters, two of each damage type: 45 base points. The same pattern earns 40 before stage 2.","color":"8ce2d4"},
		{"title":"STAGE 3 / TWIN TRINITY","body":"Three of one monster + three of another: 90 base points. Look for its own illustrated page in this guide.","color":"ffbf7b"},
		{"title":"STAGE 4 / CHAOS MARCH","body":"Four or more ranks with exactly one gap: 55 base points, then +20 per extra card. See the next pages for examples.","color":"c9a3f1"}
	]})
	pages.append({"title":"TWIN TRINITY","ids":[0,0,0,2,2,2],"unlock":3,"rule":"Play THREE copies of one monster and THREE copies of another. Six cards in total.","path":"90 BASE POINTS / uses Pairs & Armies upgrades","tip":"Before stage 3, these same cards form Twin Legions for 65 base points. Twin Trinity itself is exactly six cards."})
	pages.append({"title":"CHAOS MARCH","ids":[0,2,17,6],"unlock":4,"rank_row":[1,2,3,4,5],"missing_rank":3,"rule":"Play 4 or more different ranks in order, leaving exactly ONE rank out. Damage types can be mixed.","path":"55 BASE POINTS for 4 cards / +20 per extra card / uses March upgrades","tip":"Example: 1 > 2 > skip 3 > 4 > 5. No repeated ranks or second gap. Unlocks at stage 4."})
	pages.append({"title":"FULL HOUSE","ids":[0,0,0,2,2],"rule":"Exactly three of one monster and two of another. Uses Army upgrades.","path":"FULL HOUSE 45 > TWIN LEGIONS 65 (3+3) / WAR COUNCIL 65 (4+2)", "tip":"Counts as the Pairs / Armies family for Jokers and upgrades."})
	pages.append({"title":"TWIN ALLIANCE","ids":[1,3,0,7],"rule":"Four DIFFERENT monsters: two of one damage type and two of another.","path":"40 BASE POINTS / 45 from stage 2 in endless runs / uses Type Gathering upgrades", "tip":"Add two different monsters of a third damage type to make Triple Alliance: 75 base. Extending 45 > 75 earns +15 base."})
	pages.append({"title":"TRIPLE ALLIANCE","ids":[18,20,6,16,8,17],"rule":"Six DIFFERENT monsters: two of each of THREE damage types. Any three damage types work.","path":"75 BASE POINTS / TYPE COMBO / uses Type Gathering upgrades","tip":"Example: 2 Fire + 2 Energy + 2 Rocket. Add a third type to Twin Alliance; keep all four cards already on the table."})
	pages.append({"title":"FAMILY LADDER","ids":[4,3,19,17],"rule":"A March of 4+ cards with no repeated damage type.","path":"FAMILY LADDER 55 / +25 per added rank / uses March upgrades", "tip":"An ordinary March can become a Ladder. Highest base score wins overlaps."})
	pages.append({"title":"ROOT AND SAND","ids":[21,19],"rule":"Purple Worm + Dryad. Exactly two cards.","path":"16 BASE POINTS / Named Teams upgrades","tip":"A compact team. Use a break to lead it when the table is blocked."})
	pages.append({"title":"FOUR REALMS","ids":[0,8,2,19],"rule":"Exactly four cards, each from a different monster family.","path":"35 BASE POINTS / Grand Alliance upgrades","tip":"Add the missing fifth family to form Grand Alliance."})
	pages.append({"title":"HEAVY ESCORT","ids":[8,0,7],"rule":"One Heavy (rank 6+) and two rank 1–2 monsters. Exactly three cards.","path":"24 BASE POINTS / Named Teams upgrades","tip":"The gold skull stamp marks Heavy monsters. Rank 6 counts too; a rank upgrade can turn a rank-5 monster into a Heavy."})
	pages.append({"title":"WARBAND","ids":[21,15,0],"rule":"Exactly two Bullet monsters + one Fire monster.","path":"25 BASE POINTS / Type Gathering upgrades","tip":"Add a different Fire monster for Twin Alliance: two Bullet + two Fire, all four monsters different."})
	pages.append({"title":"BREAK THE TABLE","ids":[],"rule":"Hold Space to reveal your Jokers and hammer. Click the hammer to smash the table cards and keep your turn.","path":"Once per round for each player. Costs 10 round points, or your remaining round points if fewer.","tip":"Then play a fresh combo. No cards are drawn. The CPU has the same ability and 3D hammer strike."})
	pages.append({"title":"OVERCHARGE","ids":[0,0,0,0],"rule":"Hold Space and click the lightning bolt. It charges ONLY the cards in your hand right now. Cards drawn or replaced afterwards stay ordinary, even if they're the same monster.","path":"Next NEW combo only. Each charged card adds 50% of its equal share of the base score. All 4 charged in a 60-base combo: +30. Only 2 charged: +15. Round down once; no cap.","tip":"Costs 8 round points, once per round for each player. Extensions get no boost and keep the remaining charge. Your next new combo ends the charge. Other bonuses aren't multiplied."})
	pages.append({"title":"RELOAD","ids":[],"rule":"Need more options? Hold Space and click Reload to draw two cards. You keep your turn, and the current combo stays on the table.","path":"Costs 8 round points. Once per round for you and once for the CPU. Needs at least two cards left in the stock.","tip":"Reload isn't Draw / Pass: it doesn't clear the table or activate draw-triggered bonuses. You can still play or take another action afterwards."})
	pages.append({"title":"CHECK YOUR SELECTED CARDS","ids":[0,0,0],"rule":"Click the cards you want to play, then RIGHT-CLICK to check them. You'll see their combo, group and expected points, or why they don't fit the table.","path":"This checks only the cards you selected. Nothing is played, spent or revealed. The game waits while you read; click or press Esc to close.","tip":"With cards already on the table, the check tests an extension. Chance Jokers use averages. Overcharge, card effects and current bonuses are included; end-of-round boss penalties settle later."})
	pages.append({"title":"OVERLAPPING BOSS OBJECTIVES","ids":[19,19,19],"rule":"Three Dryads are a Monster Set AND an Energy Flush. A new play counts toward both matching boss objectives, even though the higher-scoring Set supplies its name and base points.","path":"Points are awarded once. Boss progress checks the actual played cards, including Romero's chosen identity. The same rule applies to you and the CPU.","tip":"Only a new combo on an empty table completes objectives. Extensions never count. Right-click your selected cards to see which boss goals they satisfy."})
	pages.append({"title":"SUITS & MATCHING CARDS","family":"type","ids":[0,7,18],"rule":"Suits are the five damage types. Three or more matching suits qualify for a Flush; a higher-scoring Monster Set or Named Team can supply the displayed name instead.","path":"Hearts = Fire / Diamonds = Rocket / Spades = Bullet / Clubs = Melee / Stars = Energy","tip":"Sort by suit to group matching symbols. These three Hearts make a Fire Flush. Prismatic cards can fill a suit for a Flush; their printed symbol stays visible. Rules and points are unchanged for you and the CPU."})
	pages.append({"title":"RARE CARD COPIES / STAGE 2+","ids":[],"rule":"Just 3 or 4 cards in each 81-card round deck have a special effect. Most cards stay ordinary.","path":"Golden: +4 played / Amethyst: +8 on a NEW combo / Prismatic: wild damage type for Flushes", "tip":"One effect per copy. The shared deck gives both players the same odds. Hover a marked card before playing."})
	pages.append({"title":"CURSES & LEECH MARKS","ids":[],"rule":"Cursed: lose half that card's equal share of this play's base gain, rounded up. Your Joker bonuses are safe.","path":"Leech-marked: your opponent gains 4 points when you play the card. Same rule for CPU.", "tip":"Only newly played cards trigger. No repeated curse or leech charge for cards already on the table. Bad effects are 15% of specials."})
	pages.append({"title":"DISCARD / DRAW REPLACEMENTS","ids":[],"rule":"Select unwanted cards, then press Discard. Every selected card is replaced by one new card from the deck. Cursed and Leech-marked cards cannot be discarded.","path":"Two discard actions per round, for BOTH players. Discarding three cards uses one action and draws three cards.","tip":"Keeps your turn and the table. This is separate from Draw / Pass and does not trigger its bonuses. The deck must contain enough replacements."})
	pages.append({"title":"FINAL PLAY / LAST DRAW","ids":[],"rule":"Your tenth turn is your Final Play. Last Draw refills your hand once and clears the table WITHOUT ending this turn.","path":"After Last Draw, play one final combo, use remaining discards, or choose Finish Turn. Finishing is your choice, even if cards could be played.","tip":"Finish Turn doesn't draw again or play any cards. It is available once the draw animation ends. The round ends after both players finish. Right-click selected cards if you want to check them."})
	var categories := {
		"IDENTICAL MONSTERS":"set", "TWO ARMIES":"pairs", "DAMAGE TYPE FLUSHES":"type",
		"THE MONSTER MARCH":"run", "GRAND ALLIANCE":"rainbow", "DOUBLE ALLIANCE":"rainbow",
		"TWIN TRINITY":"pairs", "CHAOS MARCH":"run", "FULL HOUSE":"pairs",
		"TWIN ALLIANCE":"type", "TRIPLE ALLIANCE":"type", "FAMILY LADDER":"run", "ROOT AND SAND":"team",
		"FOUR REALMS":"rainbow", "HEAVY ESCORT":"team",
		"WARBAND":"type", "BUNNY HOP / MARINE DAISY":"run"
	}
	for page in pages:
		if page.title=="STAGE COMBO REWARDS":
			page.rule = "Stage rewards work without a special Joker. Click any pictured recipe to see a larger example."
			page.examples = []
			for stage in [2,3,4]:
				var example: Dictionary = preload("res://scripts/guide_catalog.gd").stage_example(stage)
				example.name = "STAGE %d / " % stage+example.name
				page.examples.append(example)
		if categories.has(page.title): page.family = categories[page.title]
	pages.append({"title":"SPECTATE / JOHNROMEROAI","ids":[],"rule":"Type JOHNROMEROAI during Ogre & Odds to let the AI play your side against the opponent. Type it again to take control.","path":"Both sides use the CPU play policy. The player AI chooses drafts, buys upgrades, uses powers and discards, and advances rounds and stage-card shops.","tip":"Guide and inspection screens pause it. Animations keep playing normally. Automation stops when your run loses; it never starts a replacement run or enters a high-score name."})
	pages.append({"title":"PERSONAL DECKS & STAGE CARD SHOP","ids":[],"rule":"You and your opponent start with identical 81-card decks. Each draws from their own deck. Purchases are added to their buyer's deck for every future round.","path":"After clearing a stage: six shared offers, 12 Supply each, up to two purchases each. Prices are identical, copies are separate, and unused Supply expires. Standard costs 4, Rare 6, Legendary 8.","tip":"29 effect types combine with 20 monsters and three strengths: 1,740 possible offers. Thief is excluded. Pickpocket only swaps ordinary cards temporarily; purchases are never stolen. Both players still receive ten turns."})
	for effect in specials.NAMES.size():
		var example: int=specials.token(0,effect,0,effect+1)
		pages.append({"title":"SPECIAL CARD / "+specials.NAMES[effect],"ids":[example,0],"rule":specials.description(self,example),"path":"Keep the monster's normal identity. Unless this effect says otherwise, its rank and damage type stay unchanged. Bonus effects apply only to the newly played cards, including extensions.","tip":"Special effects belong to individual copies. Hover a card for its exact strength. Right-click a selection for its expected points. God hints and CPU choices include special-card effects; chance effects use averages until played."})
	pages.append_array(preload("res://scripts/guide_catalog.gd").stage_pages())
	if not last_play.is_empty(): pages.append(preload("res://scripts/last_combo.gd").page(self))
	return pages

func open_guide_contents() -> void:
	cancel_drag()
	guide = true
	guide_index = true
	guide_tab = -1
	guide_offset = 0

func draw_guide(g) -> void:
	var pages := guide_pages()
	if guide_index:
		preload("res://scripts/guide_catalog.gd").draw(g,self,pages)
		return
	guide_page = posmod(guide_page,pages.size())
	preload("res://scripts/field_guide.gd").draw(g,self,pages[guide_page],pages.size())

func cue(key: String, delay: float, volume: float) -> void:
	sound_cues.append({"key":key,"delay":delay,"volume":volume})

func cpu_card(index: int) -> Vector2:
	return Vector2(660+index*minf(32,220.0/maxi(1,hands[1].size())),75)

func draw_back(g, center: Vector2, size: Vector2, tilt := 0.0, back_id := "", electric := false) -> void:
	var local: Vector2 = (g.get_global_mouse_position()-center)/size
	var hover := Rect2(center-size/2,size).has_point(g.get_global_mouse_position())
	g.draw_set_transform_matrix(preload("res://scripts/card_tilt.gd").pose(center,local.x,hover,tilt,g.clock,center.x*0.01,local.y))
	g.draw_style_box(card_style(false),Rect2(-size/2,size))
	# Preserve the complete supplied artwork, fitting it inside the card border.
	profile.draw_back(g,Rect2(-size/2+Vector2(2,2),size-Vector2(4,4)),back_id)
	if electric: ExtraPowers.border(g,Rect2(-size/2,size),age+center.x*0.01)
	g.draw_set_transform(Vector2.ZERO)

func score_play(owner: int, ids: Array, combo: Dictionary, extension: bool) -> Dictionary:
	# Bonuses belong to this action, never to the shared centre's base value.
	combo.raw_base_gain = combo.gain
	if extension: combo.gain = floori(combo.gain/2.0)
	var bonus := 0
	if modifier==0:
		for id in ids:
			if card_data(id).type=="FIRE": bonus += 5
	elif modifier==1 and extension: bonus = 8
	elif modifier==2 and combo.kind=="team": bonus = 10
	elif modifier==3 and mutation_last[owner]!="" and mutation_last[owner]!=combo.kind: bonus = 10
	elif modifier==4 and extension: bonus = mini(20,4*(extension_chain+1))
	elif modifier==5 and not extension: bonus = 8
	elif modifier==6 and ids.size()==2: bonus = 8
	elif modifier==7 and ids.size()>=4: bonus = 12
	var relic_bonus := 0
	if not relic_used[owner]:
		if relic==0 and extension: relic_bonus = 15
		elif relic==1 and ids.size()>=3: relic_bonus = 12
		elif relic==2 and drew_this_round[owner]: relic_bonus = 10
	var power_bonus := int(upgrades[owner].get(combo.kind,0))*5
	for id in ids:
		if support.enhancement(self,owner,id)=="GILDED": power_bonus += 4
		elif support.enhancement(self,owner,id)=="CHARGED" and extension: power_bonus += 8
	if passive_joker[owner]==0:
		for id in ids:
			if card_data(id).type=="FIRE": power_bonus += 4
	elif passive_joker[owner]==1 and extension: power_bonus += 8
	elif passive_joker[owner]==2 and combo.kind=="team": power_bonus += 10
	combo.power_bonus = power_bonus
	combo.base_gain = combo.gain
	var charged_count: int = combo.get("overcharged_slots",[]).count(true)
	combo.overcharge_bonus = floori(combo.base_gain*0.5*charged_count/maxi(1,ids.size())) if overcharge_ready[owner] and not extension else 0
	combo.round_bonus = bonus
	combo.relic_bonus = relic_bonus
	var run_bonus := run.combo_bonus(ids,extension)+(run.pressure() if owner==1 else 0)
	combo.run_bonus = run_bonus
	var special_score: Dictionary=specials.score(self,owner,ids,combo,extension)
	var trait_score := Traits.score(ids,combo.base_gain,extension)
	if special_score.cleanse: trait_score.loss=0; trait_score.rival=0
	combo.special_bonus=special_score.bonus
	combo.utility_value=special_score.utility
	combo.special_notes=special_score.notes
	combo.card_bonus = trait_score.bonus
	combo.curse_loss = trait_score.loss
	combo.opponent_gain = trait_score.rival+special_score.rival
	combo.gain += bonus+relic_bonus+power_bonus+run_bonus+trait_score.bonus-trait_score.loss+combo.overcharge_bonus+special_score.bonus
	combo.boss_penalty = Rules.boss_loss(boss,combo.gain,ids.size(),extension,mutation_last[owner]==combo.kind)
	combo.gain -= combo.boss_penalty
	var result: Dictionary = support.score(self,owner,ids,combo,extension)
	combo.support_bonus = result.bonus
	combo.gain = result.gain
	combo.chips=progression.chip_reward(owner,combo)
	combo.utility_value+=combo.chips*3.0
	return combo

func celebration_pose(index: int, count: int) -> Dictionary:
	var center := center_card(index,count)
	var tilt := sin(index*2.1)*0.025
	var scale := 1.0
	var t := banner_age-0.95
	if t<0 or banner_age>=reveal_duration() or announcement.is_empty():
		return {"center":center,"tilt":tilt,"scale":scale}
	var envelope := sin(clampf(t/(reveal_duration()-0.95),0,1)*PI)
	var phase := t*TAU*1.7+index*0.8
	for beat in announcement.get("support_events",[]).size():
		if beat%maxi(1,count)!=index: continue
		var hit: float=preload("res://scripts/joker_strikes.gd").contact(self,beat)
		center+=Vector2(sin((banner_age-1.7-beat*JOKER_BEAT-JOKER_HIT)*55)*7,hit*7)*hit
		tilt+=sin((banner_age-1.7-beat*JOKER_BEAT-JOKER_HIT)*36)*0.08*hit
	var kind: String = announcement.get("kind", "")
	if kind=="rainbow":
		var angle := index*TAU/count+t*TAU*0.65
		var orbit := Vector2(720+cos(angle)*430,425+sin(angle)*65)
		center = center.lerp(orbit,envelope)
		tilt += sin(angle)*0.22*envelope
		scale -= 0.2*envelope
	elif kind=="team":
		center += Vector2(sin(phase)*20,-absf(sin(phase))*60)*envelope
		tilt += sin(phase)*0.18*envelope
	elif kind=="run":
		center += Vector2(sin(t*5)*20,sin(phase)*50)*envelope
		tilt += cos(phase)*0.16*envelope
	elif kind=="pairs":
		center += Vector2(sin(phase)*28,-absf(sin(phase))*40)*envelope
		tilt += sin(phase)*0.25*envelope
	else:
		center += Vector2(sin(phase)*12,sin(phase)*35)*envelope
		scale += sin(phase)*0.07*envelope
	if announcement.get("joker",false) and index<announcement.get("ids",[]).size() and announcement.ids[index]==JOKER:
		tilt += TAU*smoothstep(0,1,clampf(t/1.65,0,1))
		center.y -= 35*envelope
	return {"center":center,"tilt":tilt,"scale":scale}

func draw_combo_projectiles(g) -> void:
	var t := banner_age-0.8
	if t<0 or announcement.is_empty(): return
	var kind: String = announcement.get("kind", "")
	var special: bool = kind in ["rainbow","team","type","run","pairs"] or announcement.get("joker",false) or announcement.get("upgrade",false)
	if not special: return
	var fade := minf(clampf(t/0.2,0,1),clampf((reveal_duration()-banner_age)/0.45,0,1))
	var count := 16 if kind=="rainbow" else 8
	for i in count:
		var effect := "PLSS"
		var tint := Color("70dfff")
		if kind=="rainbow" or kind=="team":
			effect = ["BAL1","PLSS","MISL","BAL2"][i%4]
			tint = [Color("ff7b32"),Color("70dfff"),Color("ffcf80"),Color("8aff70")][i%4]
		elif announcement.get("ids",[]).size()>0:
			var type: String = card_data(announcement.ids[0]).type
			effect = {"FIRE":"BAL1","ENERGY":"PLSS","ROCKET":"MISL","BULLET":"PUFF","MELEE":"BAL2","WILD":"PLSS"}.get(type,"PLSS")
			tint = g.TYPE_COLORS.get(type,Color("ffe594"))
		var phase := i*TAU/count+t*3.4
		var position := Vector2(720+cos(phase)*560,410+sin(phase)*145)
		var direction := Vector2(-sin(phase)*560,cos(phase)*145).normalized()
		if kind=="team" or kind=="run":
			var travel := fposmod(t*0.7+i/float(count),1.0)
			position = Vector2(100+travel*1240,360+(i%3)*65+sin(travel*PI)*50)
			direction = Vector2(1,cos(travel*PI)*0.13).normalized()
		for tail in 5:
			var point := position-direction*(tail+1)*13
			g.draw_rect(Rect2(point-Vector2.ONE*3,Vector2.ONE*(6-tail*0.7)),Color(tint,fade*(1-tail/5.0)*0.65))
		var frames: Array = g.art.effect_textures.get(effect,[])
		if not frames.is_empty():
			var tex: Texture2D = frames[0 if effect=="MISL" else int(t*14+i)%mini(2,frames.size())]
			var size: Vector2 = tex.get_size()
			size *= 36.0/maxf(size.x,size.y)
			g.draw_set_transform(position,direction.angle() if effect=="MISL" else 0)
			g.draw_texture_rect(tex,Rect2(-size/2,size),false,Color(1,1,1,fade))
			g.draw_set_transform(Vector2.ZERO)
		else:
			g.draw_circle(position,9,Color(tint,fade*0.3))
			g.draw_rect(Rect2(position-Vector2(3,3),Vector2(6,6)),Color(tint,fade))
	# A final ring bursts outward as the cards return to their places.
	if t>1.5:
		var burst := (t-1.5)/0.8
		for i in 28:
			var angle := i*TAU/28
			var position := Vector2(720,430)+Vector2(cos(angle)*1.8,sin(angle))*(90+burst*220)
			g.draw_rect(Rect2(position,Vector2(5,5)),Color(1,0.65,0.2,fade*(1-clampf(burst,0,1))))


func boss_outro_active() -> bool:
	return boss>=0 and round_over and banner_age>=reveal_duration() and boss_outro_age<4.2 and not guide and not power_panel

func continue_round() -> void:
	if not round_over or finished: return
	power_panel = false
	round_number += 1
	next_round()
	support.offer(self)

func draw_powers(g) -> void:
	g.draw_menu_backdrop()
	g.draw_rect(Rect2(0,0,1440,940),Color(0,0,0,0.88))
	g.ui_help.reset()
	g.menu_frame(Rect2(120,80,1200,780))
	g.label_at(Vector2(160,137),"MATCH POWERS",32,g.ORANGE)
	g.label_at(Vector2(930,132),("STAGE %d / " % run.stage if run.enabled else "")+"ROUND %d / 5" % round_number,18,g.MUTED)
	var bonus_rect := Rect2(160,165,1120,115)
	var bonus_style := card_style(false)
	bonus_style.bg_color = Color("34251a")
	bonus_style.border_color = Color("d38d46")
	g.draw_style_box(bonus_style,bonus_rect)
	var joker: int = passive_joker[0]
	var symbol := "+4" if joker==0 else ("+8" if joker==1 else "+10")
	g.label_at(Vector2(185,237),symbol,44,Color("ffd482"))
	if joker>=0:
		g.label_at(Vector2(325,203),PASSIVE_JOKERS[joker].name,23,g.ORANGE)
		g.label_at(Vector2(325,235),PASSIVE_JOKERS[joker].rule,20,g.INK)
	g.label_at(Vector2(325,260),"BOTH PLAYERS / AUTOMATIC / ALL MATCH",12,g.MUTED)
	g.ui_help.offer(bonus_rect,"SHARED MATCH BONUS","Both players earn the bonus whenever the condition is met. This is separate from your personal support Jokers.")
	for column in 2:
		var panel := Rect2(160+column*575,305,545,445)
		var style := card_style(false)
		style.bg_color = Color("14232b") if column==0 else Color("242139")
		style.border_color = Color("547b8b") if column==0 else Color("8a759e")
		g.draw_style_box(style,panel)
	if run.enabled:
		draw_trait_legend(g)
	else:
		g.label_at(Vector2(180,342),"ENHANCED THIS ROUND",20,Color("9de5ed"))
		g.label_at(Vector2(180,367),"Both players / every copy of these monsters",12,g.MUTED)
		var row := 0
		for id in enhancements:
			var x := 305+row*250
			var gilded: bool = enhancements[id]=="GILDED"
			var tint := Color("ffdc78") if gilded else Color("8de9fa")
			g.draw_circle(Vector2(x,505),100,Color(tint,0.04+sin(age*2)*0.01))
			draw_card(g,id,Vector2(x,507),Vector2(160,220))
			g.label_at(Vector2(x-90,650),enhancements[id]+(" / +4" if gilded else " / +8"),18,tint)
			g.label_at(Vector2(x-90,676),"WHEN PLAYED" if gilded else "WHEN EXTENDING",13,g.INK)
			g.ui_help.offer(Rect2(x-105,395,210,300),card_data(id).name,enhancements[id]+(": +4 whenever you play this monster." if gilded else ": +8 when you add this monster to the combo on the table.")+" Applies to both players. Enhanced species change next round.")
			row += 1
		g.label_at(Vector2(180,726),"New enhanced monsters are chosen next round.",12,g.MUTED)
	g.label_at(Vector2(755,342),"ROUND POWERS",20,Color("d6b3f2"))
	if modifier>=0:
		g.label_at(Vector2(755,380),MODIFIERS[modifier].name+" / ACTIVE",18,g.ORANGE)
		g.label_at(Vector2(755,407),MODIFIERS[modifier].rule,14,g.INK)
	if relic>=0:
		g.label_at(Vector2(755,451),RELICS[relic].name,18,Color("9de5ed"))
		g.label_at(Vector2(755,478),RELICS[relic].rule+" / ONCE EACH PER ROUND",12,g.INK)
		for owner in 2: draw_relic_status(g,owner,Rect2(755+owner*250,492,230,32))
	g.label_at(Vector2(755,560),"YOUR COMBO UPGRADES / REST OF RUN",17,Color("d6b3f2"))
	if boss>=0:
		g.label_at(Vector2(755,549),"BOSS / "+Rules.BOSSES[boss].name,14,Color("ff7979"))
		g.ui_help.offer(Rect2(755,530,505,30),Rules.BOSSES[boss].name,Rules.BOSSES[boss].rule)
	var upgrade_row := 0
	for family in FAMILY_NAMES:
		var box := Rect2(755,576+upgrade_row*25,505,23)
		var amount := int(upgrades[0].get(family,0))*5
		g.draw_rect(box,Color("39304b") if amount>0 else Color("1c1d2b"))
		g.label_at(box.position+Vector2(10,17),FAMILY_NAMES[family],12,g.INK if amount>0 else g.MUTED)
		g.label_at(box.position+Vector2(440,17),"+%d" % amount,14,g.INK if amount>0 else g.MUTED)
		g.ui_help.offer(box,FAMILY_NAMES[family],FAMILY_HELP[family]+" Upgrade: +%d points." % amount)
		upgrade_row += 1
	g.button(Rect2(600,790,240,50),"BACK TO TABLE")

func draw_trait_legend(g) -> void:
	g.label_at(Vector2(180,342),"RARE CARD COPIES",22,Color("ffd979"))
	g.label_at(Vector2(180,374),"3-4 temporary traits per personal deck / stage 2+",17,g.INK)
	var descriptions := ["+4 points when played","+8 when starting a new combo","Matches a Flush damage type","Half this card's base share is lost","Opponent gains 4 when played"]
	for mark in Traits.NAMES.size():
		var y := 417+mark*53
		g.label_at(Vector2(180,y),Traits.NAMES[mark],20,Traits.COLORS[mark])
		g.label_at(Vector2(180,y+23),descriptions[mark],16,g.INK)
		g.ui_help.offer(Rect2(175,y-24,510,50),Traits.NAMES[mark],Traits.HELP[mark]+" Only this copy; both players use the same rules.")
	g.label_at(Vector2(180,708),"85% helpful / 15% curses or leech marks",16,g.MUTED)
	if run.stage<2: g.label_at(Vector2(180,735),"No special copies during stage 1.",16,g.INK)

func prepare_reminders() -> void:
	intro_cards.clear()
	var match_key := "match:"+str(passive_joker[0])
	if match_powers and not seen_reminders.has(match_key):
		intro_cards.append("match")
		seen_reminders[match_key] = true
	if run.enabled and run.stage>=2 and not seen_reminders.has("rare"):
		intro_cards.append("rare")
		seen_reminders.rare = true

func start_round_intro() -> void:
	prepare_reminders()
	round_intro = match_powers or boss>=0
	round_intro_age = -5.5 if boss>=0 else (6.6 if intro_cards.is_empty() else (3.3 if intro_cards.size()==1 else 0.0))
	round_intro_beat = -1
	support.player_drawer_open = false

func advance_round_intro() -> void:
	if round_intro_age<0:
		round_intro_age = 6.6 if intro_cards.is_empty() else (3.3 if intro_cards.size()==1 else 0.0)
	elif round_intro_age<6.6:
		var index := mini(intro_cards.size()-1,int(round_intro_age/3.3))
		round_intro_age = 6.6 if index>=intro_cards.size()-1 else 3.3
	else: round_intro = false
	cue("BL_button",0,-20)

func draw_round_intro(g) -> void:
	if boss>=0 and round_intro_age<0.0:
		Challenge.intro(g,self)
		return
	g.draw_menu_backdrop()
	g.menu_frame(Rect2(100,75,1240,800))
	if round_intro_age>=6.6:
		centered_at(g,"ROUND %d / YOUR BONUS + CHARM" % round_number,Vector2(720,150),32,g.ORANGE)
		centered_at(g,"Automatic effects / same for both players / no choices needed",Vector2(720,197),23,g.INK)
		draw_round_power_reveal(g)
		return
	var card: String = intro_cards[mini(intro_cards.size()-1,int(round_intro_age/3.3))] if not intro_cards.is_empty() else "rare"
	if card=="match" and passive_joker[0]>=0:
		var info: Dictionary = PASSIVE_JOKERS[passive_joker[0]]
		centered_at(g,"YOUR MATCH BONUS",Vector2(720,180),32,g.ORANGE)
		centered_at(g,info.name,Vector2(720,315),46,Color("ffe3a3"))
		centered_at(g,info.rule,Vector2(720,415),32,g.INK)
		centered_at(g,"Applies automatically to BOTH players for this match.",Vector2(720,515),25,g.INK)
		centered_at(g,"You will only see this reminder when the bonus is new.",Vector2(720,610),22,g.MUTED)
	else:
		centered_at(g,"NEW IN STAGE 2 / RARE CARD COPIES",Vector2(720,155),32,g.ORANGE)
		centered_at(g,"Each personal deck gets 3 or 4 temporary traits. Stage-shop purchases stay in your deck.",Vector2(720,220),23,g.INK)
		for mark in 5:
			draw_card(g,Traits.make_card([0,5,19,2,15][mark],mark,mark),Vector2(320+mark*200,430),Vector2(158,215))
		centered_at(g,"Golden +4 / Amethyst +8 on a new combo / Prismatic helps a Flush",Vector2(720,610),23,g.INK)
		centered_at(g,"Cursed loses part of its base share / Leech gives your opponent +4",Vector2(720,651),23,g.INK)
		centered_at(g,"One effect on ONE copy. Hover a marked card for its exact rule.",Vector2(720,711),22,g.MUTED)
	g.button(Rect2(1120,810,180,45),"NEXT")

func centered_at(g, text: String, position: Vector2, size: int, color: Color) -> void:
	g.label_at(position-Vector2(g.font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,0),text,size,color)

func relic_status(owner: int) -> String:
	if relic_used[owner]: return "USED"
	if relic==2 and not drew_this_round[owner]: return "DRAW TO READY"
	return "READY"

func draw_relic_status(g, owner: int, rect: Rect2) -> void:
	var status := relic_status(owner)
	var tint := Color("63706c") if status=="USED" else (Color("ffd482") if status=="DRAW TO READY" else Color("76e9d8"))
	var glow: float = 0.1 if status=="USED" else 0.3+sin(age*3)*0.12
	for ring in 3: g.draw_rect(rect.grow(ring*2),Color(tint,glow/(ring+2)),false,2)
	g.draw_rect(rect,Color("13232a"))
	g.label_at(rect.position+Vector2(7,rect.size.y*0.68),("YOU: " if owner==0 else "CPU: ")+status,14,tint)
	g.ui_help.offer(rect,RELICS[relic].name,RELICS[relic].rule+". Once per player each round. "+status)

func draw_round_power_reveal(g) -> void:
	preload("res://scripts/round_reveal.gd").draw(g,self)

func offer_combo_hints(g, rect: Rect2, options: Array) -> void:
	var ordered := options.duplicate()
	ordered.sort_custom(preload("res://scripts/god_advisor.gd").better)
	var content: Array = [{"text":"Wiggling cards mark ONE recommended legal play. Other combinations are listed separately. Boss penalties, net points and hand setup count; chance uses averages and future draws are unknown.","color":Color("a9b8bd")}]
	if not hint_plan.is_empty():
		var plan_label: String = "BREAK THE TABLE, THEN " if hint_plan.action=="break" else "RECOMMENDED: "
		if hint_plan.action=="overcharge": plan_label="OVERCHARGE FIRST, THEN "
		content.append({"text":plan_label+hint_plan.text,"color":Color("ffda86"),"rainbow":hint_plan.action=="play"})
		content.append({"text":hint_plan.names+"\n"+hint_plan.reason,"color":Color("ffda86")})
	for option in ordered:
		if not hint_plan.is_empty() and hint_plan.action=="play" and option.indices==hint_plan.indices: continue
		var recommended: bool = is_equal_approx(float(option.value),hint_best_value)
		var badges: String = ("BEST LEGAL / " if recommended else "")+("HIGHEST POINTS / " if option.gain==hint_best_gain else "")
		content.append({"text":badges+option.text+"\n"+option.names+("\n"+option.reason if not option.reason.is_empty() else ""),"color":Color("e5ebdf"),"rainbow":recommended})
	if ordered.is_empty(): content.append({"text":"No legal play on the current table. "+("Follow the plan above." if not hint_plan.is_empty() else ("Reload can draw two unknown cards for 8 points without passing. " if ExtraPowers.ready(self,0,1) else "")+"Try a discard (negative cards cannot be discarded), or Draw / Pass. Last Draw keeps your final turn open."),"color":Color("ffc078")})
	g.ui_help.offer_sections(rect,"AVAILABLE COMBOS / %d" % ordered.size(),content)
