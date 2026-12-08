extends RefCounted
# Explicit Variant-only snapshots; no scenes, resources or executable objects in saves.
const MELD_KEYS := ["cpu_stock","cpu_name","cpu_portrait","cpu_portrait_index","overcharge_cards","overcharge_used","overcharge_ready","reload_used","last_play","last_draw_used","discard_uses","boss_progress","boss_losses","boss_settled","seen_reminders","intro_cards","break_used","cpu_card_back","boss","previous_boss","round_award_owner","round_history","round_start_scores","match_powers","upgrades","family_plays","passive_joker","enhancements","power_panel","extension_chain","mutation_last","modifier","relic","relic_used","drew_this_round","hands","stock","melds","scores","rounds","turns","round_number","side","discarded","discovered","round_over","result_winner","finished","message","round_message","round_scores","round_intro","round_intro_age"]
const SUPPORT_KEYS := ["slots","stats","drained","pending","offers","chosen","swap_slot","edition_levels","editions","offer_editions","last_table_family"]
const SHOP_KEYS := ["reservations","combo_chips","enabled","active","credits","funded_round","offers","rerolls","packs_bought","pack_kind","pack_choices","pack_swap","pack_tier","apply_edition","upgrade_target","message","recorded","earned_backs","new_record","recap"]
var path := "user://hellatro_run.cfg"
var enabled := false
var stage := 1
var banked := 0
var alive := true
var timer := 0.0
var last_hash := 0
var coin_run_id := ""
func begin(active: bool) -> void:
	enabled = active
	stage = 1
	banked = 0
	alive = true
	last_hash = 0
	coin_run_id=str(Time.get_unix_time_from_system())+"-"+str(Time.get_ticks_usec())
func score(m) -> int: return banked+int(m.scores[0])
func slot_limit(m) -> int: return mini(5,(stage-1)*5+m.round_number) if enabled else mini(5,m.round_number)
func available() -> bool:
	return FileAccess.file_exists(path)
func snapshot(obj, keys: Array) -> Dictionary:
	var data := {}
	for key in keys: data[key] = obj.get(key)
	return data.duplicate(true)
func migrate_combo_names(value: Variant) -> Variant:
	if value is String:
		value=preload("res://scripts/monster_families.gd").migrate_combo(value)
		return value
	if value is Array:
		var result: Array=[]
		for entry in value: result.append(migrate_combo_names(entry))
		return result
	if value is Dictionary:
		var result: Dictionary={}
		for key in value: result[migrate_combo_names(key)]=migrate_combo_names(value[key])
		return result
	return value

func restore(obj, data: Dictionary, keys: Array) -> void:
	for key in keys:
		if data.has(key): obj.set(key,migrate_combo_names(data[key]))
func save_run(m) -> void:
	if not enabled or not alive: return
	if coin_run_id=="": coin_run_id=str(Time.get_unix_time_from_system())+"-"+str(Time.get_ticks_usec())
	m.profile.credit_run(coin_run_id,score(m))
	var data := {"version":1,"roster_version":1,"coin_run_id":coin_run_id,"stage":stage,"banked":banked,"rng":m.random.state,"special_cards":m.specials.snapshot(),"meld":snapshot(m,MELD_KEYS),"support":snapshot(m.support,SUPPORT_KEYS),"shop":snapshot(m.progression,SHOP_KEYS)}
	var signature := hash(data)
	if signature==last_hash: return
	var cfg := ConfigFile.new()
	cfg.set_value("run","state",data)
	if cfg.save(path+".tmp")==OK:
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path))==OK: last_hash = signature
	m.profile.ensure_loaded()
	if score(m)>m.profile.best_run:
		m.profile.best_run = score(m)
		m.profile.save()
func autosave(g,m,delta: float) -> void:
	if not enabled or not alive or g.modal!="hell_meld": return
	timer += delta
	if timer<0.5: return
	timer = 0
	save_run(m)
func resume(g,m) -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(path)!=OK: return false
	var data = cfg.get_value("run","state",{})
	if not data is Dictionary or data.get("version",0)!=1 or not data.has("meld"): return false
	# start initializes transient state; the saved authoritative state is restored below.
	m.start(g)
	enabled = true
	alive = true
	stage = int(data.stage)
	banked = int(data.banked)
	restore(m,data.meld,MELD_KEYS)
	if not data.meld.has("cpu_portrait_index"):m.cpu_portrait_index=-1
	restore(m.support,data.support,SUPPORT_KEYS)
	m.support.prune_retired()
	restore(m.progression,data.shop,SHOP_KEYS)
	coin_run_id=str(data.get("coin_run_id",coin_run_id))
	if not data.has("coin_run_id"): m.profile.credit_run(coin_run_id,score(m),true)
	m.random.state = data.rng
	if data.has("special_cards"): m.specials.restore(data.special_cards)
	if int(data.get("roster_version",0))<1:
		# Back up pre-family saves and complete both players' future decks equally.
		var backup:=path+".before-families"
		if not FileAccess.file_exists(backup):
			var original:=FileAccess.get_file_as_bytes(path)
			var file:=FileAccess.open(backup,FileAccess.WRITE)
			if file!=null: file.store_buffer(original)
		for owner in 2:
			for added in [9,10,11]:
				if not m.base_ids(m.specials.decks[owner]).has(added):
					for copy in 4: m.specials.decks[owner].append(added)
		# A legacy March may no longer fit the new ranks. Preserve scores and turns.
		if not m.melds.is_empty():
			var old: Dictionary=m.melds[0]
			var combo: Dictionary=m.card_pattern(int(old.get("starter",0)),old.ids,"",old.get("resolved_ids",[]),old.get("prism_type",""))
			if combo.is_empty(): m.discarded.append_array(old.ids); m.melds.clear()
			else:
				for key in ["name","kind","points"]: old[key]=combo[key]
	if not data.has("special_cards"): m.specials.personal=false # Personal decks begin next round.
	if m.round_intro and not data.meld.has("intro_cards"):
		m.prepare_reminders()
		if m.round_intro_age>=0 and m.intro_cards.is_empty(): m.round_intro_age = 6.6
	# Old saves did not record checklist progress: exempt the current boss round.
	if m.boss>=0 and not data.meld.has("boss_progress"):
		for owner in 2:
			for family in m.Rules.BOSSES[m.boss].goals: m.boss_progress[owner][family] = true
	m.progression.pack_age = 4.0
	m.progression.preview_pack = -1
	m.progression.recap_open = false
	m.support.draft_age = 5.0
	m.guide = false
	# Old saves may be paused at the now-removed route picker. Return to the round result.
	if m.round_over: m.power_panel = false
	m.selected.clear()
	m.announcement.clear()
	m.banner_age = 99.0
	m.boss_outro_age = 99.0
	m.boss_fx.clear()
	m.result_age = 99.0
	m.draw_flights.clear()
	m.flights.clear()
	m.sound_cues.clear()
	m.cpu_wait = 1.35
	m.finale.choose_picture(m.result_winner)
	g.ended = m.finished
	last_hash = 0
	return true
func stage_end(m) -> void:
	if not enabled: return
	m.profile.credit_run(coin_run_id,score(m))
	m.profile.ensure_loaded()
	m.profile.best_run = maxi(m.profile.best_run,score(m))
	m.profile.last_run_score = score(m)
	m.profile.last_run_stage = stage
	if m.result_winner==0:
		m.profile.highest_stage = maxi(m.profile.highest_stage,stage+1)
	elif m.result_winner==1:
		m.profile.pending_score = {"score":score(m),"stage":stage,"date":Time.get_date_string_from_system()}
		alive = false
		if FileAccess.file_exists(path): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	m.profile.save()
func continue_stage(g,m) -> void:
	if not enabled or not m.finished or m.result_winner==1: return
	if m.result_winner==0 and int(m.specials.shop.get("completed_stage",0))!=stage:
		m.specials.open_shop(m)
		g.audio.play("BL_cardSlide1",-12)
		save_run(m)
		return
	banked += int(m.scores[0])
	if m.result_winner==0:
		stage += 1
		m.cpu_mugshot.new_identity(m)
	m.scores = [0,0]
	m.rounds = [0,0]
	m.round_number = 1
	m.round_history.clear()
	m.finished = false
	m.progression.recorded = false
	m.progression.funded_round = 0
	m.progression.recap_open = false
	m.progression.earned_backs.clear()
	m.power_panel = false
	g.ended = false
	m.next_round()
	m.support.offer(m)
	save_run(m)
func pressure() -> int: return (stage-1)*3 if enabled else 0
func combo_bonus(ids: Array, extension: bool) -> int:
	if not enabled or stage<2: return 0
	return (stage-1)*2 if (extension or ids.size()>=4) else 0
