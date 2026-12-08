extends RefCounted
const Rules=preload("res://scripts/poker_rules.gd")
const Jokers=preload("res://scripts/poker_jokers.gd")
const Scoring=preload("res://scripts/poker_scoring.gd")
const AI=preload("res://scripts/poker_ai.gd")
const View=preload("res://scripts/poker_view.gd")
const Shop=preload("res://scripts/poker_shop.gd")
const Upgrades=preload("res://scripts/poker_upgrades.gd")
const Solo=preload("res://scripts/poker_solo_boss.gd")
const Rivals=preload("res://scripts/poker_stage_rivals.gd")
const Sales=preload("res://scripts/poker_joker_sales.gd")
const Vouchers=preload("res://scripts/poker_vouchers.gd")
const Review=preload("res://scripts/poker_round_review.gd")
const PLAYS_PER_ROUND=4
const DISCARDS_PER_ROUND=4
const REWARD_COUNT_DELAY=0.45
const REWARD_COIN_INTERVAL=0.25
const RESULT_TALLY_DURATION=1.8
const DROP_INTERVAL=0.08
const DROP_TRAVEL=0.28
const SHUFFLE_TIME=1.65
const SAVE_KEYS=["stage","round_number","wins","scores","plays","discards","money","jokers","editions","progress","levels","decks","piles","hands","used","last_kind","total_plays","discarded_since","boss_id","side","phase","run_score","alive","pending","count_index","count_age","result","offers","bought","shop_counts","rerolls","next_uid","opponent","avatar","best_score","highest_stage"]
var path="user://poker_run.cfg"
var profile_path="user://poker_profile.cfg"
var rng=RandomNumberGenerator.new()
var shop_seed=0
var boss_emblem=preload("res://scripts/boss_emblem_motion.gd").new()
var stage=1
var round_number=1
var wins=[0,0]
var scores=[0,0]
var plays=[0,0]
var discards=[4,4]
var money=[8,8]
var jokers=[[],[]]
var editions=[{},{}]
var joker_boosts=[{},{}]
var progress=[{},{}]
var levels=[[],[]]
var decks=[[],[]]
var piles=[[],[]]
var hands=[[],[]]
var used=[[],[]]
var last_kind=[-1,-1]
var total_plays=[0,0]
var discarded_since=[0,0]
var boss_id=-1
var solo_boss=false
var boss_chatter=null
var rival_chatter=null
var boss_target=0
var boss_defeat_age=99.0
var boss_intro=false
var boss_intro_age=0.0
var last_hand_warning=""
var last_warning_owner=0
var side=0
var phase=""
var run_score=0
var alive=false
var pending={}
var count_index=0
var count_age=0.0
var result={}
var round_log=[]
var review_complete=true
var review_open=false
var review_selected=0
var review_scroll=0
var offers=[[],[]]
var bought=[[],[]]
var shop_counts=[0,0]
var rerolls=[0,0]
var next_uid=1000
var rival_rules_version=0
var rival_style=""
var rival_stage=1
var opponent="OGRE GORE"
var avatar=20
var best_score=0
var highest_stage=1
var high_scores: Array=[]
var pending_score: Dictionary={}
var score_name="PLAYER"
var age=0.0
var selected=[]
var joker_selected=-1
var sale_id=-1
var sale_fx={}
var vouchers=[[],[]]
var voucher_offers=[{},{}]
var voucher_state={}
var pack_state={}
var deck_full=false
var details_held=false
var details_mouse_held=false
var details_slide=0.0
var score_fire_heat=0.0
var score_fire_owner=0
var recent_hand_scores=[[],[]]
var last_hand_points=0
var last_hand_values=Vector2.ZERO
var last_hand_name="READY TO PLAY"
var joker_motion={}
var joker_swap_age=99.0
var purchase_target=-1
var paused=false
var help_open=false
var help_from_home=false
var confirm_new=false
var autoplay=false
var hints=false
var cheat_buffer=""
var message=""
var cpu_wait=0.6
var deal_age=1.0
var sort_by_suit=false
var sort_enabled=false
var sort_age=99.0
var pressed_card=-1
var press_position=Vector2.ZERO
var drag_position=Vector2.ZERO
var dragging=false
var sweeping=false
var sweep_adding=true
var sweep_seen={}
var sweep_boxes=[]
var sweep_from=Vector2.ZERO
var preview_cache={}
var preview_key=""
var hint_key=""
var hint_indices=[]
var hand_motion=preload("res://scripts/poker_hand_motion.gd").new()
var travel=preload("res://scripts/poker_card_travel.gd").new()
var receipt={}
var purchase_age=99.0
var purchase_serial=0
var play_age=1.0
var outgoing={}
var clear_age=99.0
var sound_cues=[]
var sound_age=0.0
var shuffle_age=99.0
var result_age=99.0
var income_sound_count=0
var resource_flash=[{"plays":99.0,"discards":99.0},{"plays":99.0,"discards":99.0}]
var _available=-1
var _profile_loaded=false

func load_profile() -> void:
    if _profile_loaded:return
    _profile_loaded=true
    var file=ConfigFile.new()
    if file.load(profile_path)==OK:
        best_score=int(file.get_value("poker","best",0))
        highest_stage=int(file.get_value("poker","stage",1))
        high_scores=file.get_value("poker","high_scores",[])
        pending_score=file.get_value("poker","pending_score",{})
        score_name=str(file.get_value("poker","score_name","PLAYER"))

func save_profile() -> void:
    var file=ConfigFile.new()
    for pair in [["best",best_score],["stage",highest_stage],["high_scores",high_scores],["pending_score",pending_score],["score_name",score_name]]:
        file.set_value("poker",pair[0],pair[1])
    file.save(profile_path)

func submit_score(player_name: String) -> void:
    if pending_score.is_empty():return
    score_name=player_name.strip_edges().left(16)
    if score_name.is_empty():score_name="PLAYER"
    var row=pending_score.duplicate(true);row.name=score_name
    high_scores.append(row)
    high_scores.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.stage>b.stage)
    if high_scores.size()>10:high_scores.resize(10)
    pending_score.clear();save_profile()

func available() -> bool:
    load_profile()
    if _available<0:
        var file=ConfigFile.new()
        _available=int(file.load(path)==OK and bool(file.get_value("poker","alive",false)))
    return _available==1

func enter(g, fresh: bool=false, seed: int=0) -> void:
    load_profile()
    g.hell_meld.profile.ensure_loaded()
    if fresh or not load_run():begin(g,seed)
    g.modal="poker"
    # Older saved shops shared their entire inventory, including sealed packs.
    if phase=="shop" and offers[0]==offers[1] and shop_counts[1]==0:
        offers[1]=make_offers(g,1)
    Shop.repair_packs(self)
    g.frontend.at_home=false
    g.frontend.hub="poker"
    paused=false
    details_held=false;details_mouse_held=false;details_slide=0
    help_from_home=false
    g.ui_help.reset()

func begin(g, seed: int=0) -> void:
    Review.reset(self)
    boss_emblem.reset()
    if seed==0:rng.randomize()
    else:rng.seed=seed
    shop_seed=rng.seed
    pack_state={};deck_full=false
    boss_intro=false;boss_intro_age=0;last_hand_warning=""
    solo_boss=false;boss_target=0
    boss_defeat_age=99.0
    if boss_chatter!=null:boss_chatter.reset()
    if rival_chatter!=null:rival_chatter.reset()
    stage=1;round_number=1;wins=[0,0];scores=[0,0];plays=[0,0]
    vouchers=[[],[]];voucher_offers=[{},{}];voucher_state={}
    sale_id=-1;sale_fx={}
    money=[8,8];jokers=[[],[]];editions=[{},{}];joker_boosts=[{},{}];progress=[{},{}]
    levels=[[],[]]
    for owner in 2:
        for i in Rules.NAMES.size():levels[owner].append(1)
    decks=[Rules.deck(),Rules.deck()]
    piles=[[],[]];hands=[[],[]];used=[[],[]]
    last_kind=[-1,-1];total_plays=[0,0];discarded_since=[0,0]
    next_uid=1000;run_score=0;alive=true;pending={};result={};recent_hand_scores=[[],[]]
    sound_cues.clear();shuffle_age=99;result_age=99;income_sound_count=0
    Rivals.spawn(self)
    details_held=false;details_mouse_held=false;details_slide=0;joker_motion.clear();joker_swap_age=99
    autoplay=false;hints=false;selected.clear();joker_selected=-1
    hand_motion.reset();receipt={};purchase_age=99;play_age=1;outgoing={};clear_age=99
    travel.reset()
    paused=false;help_open=true;help_from_home=false;confirm_new=false
    prepare_shop(g)

func save() -> void:
    if phase=="":return
    var data={"version":1,"mode":"poker","rng":rng.state,"discard_rules":2}
    data.sort_by_suit=sort_by_suit;data.sort_enabled=sort_enabled
    data.vouchers=vouchers;data.voucher_offers=voucher_offers;data.voucher_state=voucher_state
    data.pack_state=pack_state
    data.round_log=round_log;data.review_complete=review_complete
    data.recent_hand_scores=recent_hand_scores
    data.shop_seed=shop_seed
    data.rival_rules_version=rival_rules_version;data.rival_style=rival_style;data.rival_stage=rival_stage
    data.boss_intro=boss_intro
    data.solo_boss=solo_boss;data.boss_target=boss_target
    data.boss_defeat_age=boss_defeat_age
    data.joker_boosts=joker_boosts
    for key in SAVE_KEYS:data[key]=get(key)
    var file=ConfigFile.new()
    file.set_value("poker","alive",alive)
    file.set_value("poker","state",data)
    file.save(path)
    _available=int(alive)

func load_run() -> bool:
    boss_emblem.reset()
    sale_id=-1;sale_fx={}
    if not available():return false
    var file=ConfigFile.new()
    if file.load(path)!=OK:return false
    var data=file.get_value("poker","state",{})
    if not data is Dictionary or data.get("version",0)!=1 or data.get("mode","")!="poker":return false
    for key in SAVE_KEYS:
        if not data.has(key):return false
    for key in ["hands","decks","piles","jokers","money","levels","scores","plays"]:
        if not data[key] is Array or data[key].size()!=2:return false
    var saved_vouchers=Vouchers.owned(data)
    for owner in 2:
        if data.hands[owner].size()>8+int("hand" in saved_vouchers[owner]) or data.jokers[owner].size()>5 or data.levels[owner].size()!=Rules.NAMES.size():return false
        for id in data.jokers[owner]:
            if id not in Jokers.IDS:return false
        for c in data.hands[owner]+data.decks[owner]+data.piles[owner]:
            if not c is Dictionary or int(c.get("rank",0)) not in range(2,15) or int(c.get("suit",-1)) not in range(4):return false
    if data.phase not in ["shop","play","counting","round_result","stage_result","game_over"]:return false
    for key in SAVE_KEYS:set(key,data[key])
    Review.restore(self,data)
    rival_rules_version=int(data.get("rival_rules_version",0));rival_style=str(data.get("rival_style",""));rival_stage=int(data.get("rival_stage",stage))
    vouchers=saved_vouchers
    voucher_offers=data.get("voucher_offers",[{},{}]);voucher_state=data.get("voucher_state",{})
    if not voucher_offers is Array or voucher_offers.size()!=2:voucher_offers=[{},{}]
    for owner in 2:
        if not voucher_offers[owner] is Dictionary or not Vouchers.DATA.has(voucher_offers[owner].get("id","")):voucher_offers[owner]={}
    if not voucher_state is Dictionary or not Vouchers.DATA.has(voucher_state.get("id","")) or phase!="shop":voucher_state={}
    if not voucher_state.is_empty():
        voucher_state.age=clampf(float(voucher_state.get("age",0)),0,99)
        voucher_state.redeemed=bool(voucher_state.get("redeemed",false)) or voucher_state.id in vouchers[0]
        voucher_state.reveal_age=clampf(float(voucher_state.get("reveal_age",0)),0,99)
    solo_boss=bool(data.get("solo_boss",false))
    boss_defeat_age=clampf(float(data.get("boss_defeat_age",99)),0,99)
    if solo_boss and result.get("solo_boss",false):result.boss=boss().name
    boss_target=maxi(1,int(data.get("boss_target",Solo.target(stage)))) if solo_boss else 0
    joker_boosts=data.get("joker_boosts",[{},{}])
    if not joker_boosts is Array or joker_boosts.size()!=2:joker_boosts=[{},{}]
    for owner in 2:
        if not joker_boosts[owner] is Dictionary:joker_boosts[owner]={}
    boss_intro=bool(data.get("boss_intro",phase=="play" and boss_id>=0)) and phase=="play" and boss_id>=0
    boss_intro_age=0;last_hand_warning=""
    shop_seed=int(data.get("shop_seed",hash(opponent)))
    if phase=="shop" and not data.has("voucher_offers"):Vouchers.generate(self)
    recent_hand_scores=[[],[]]
    var history=data.get("recent_hand_scores",[[],[]])
    if history is Array and history.size()==2:
        for owner in 2:
            if history[owner] is Array:
                for points in history[owner]:
                    if (points is int or points is float) and points>0:recent_hand_scores[owner].append(points)
                recent_hand_scores[owner]=recent_hand_scores[owner].slice(-8)
    pack_state=data.get("pack_state",{}) if data.get("pack_state",{}) is Dictionary and phase=="shop" else {}
    Shop.migrate(self)
    sort_by_suit=bool(data.get("sort_by_suit",false));sort_enabled=bool(data.get("sort_enabled",false))
    if sort_enabled:hands[0].sort_custom(_card_before)
    # Existing shop offers use the same balance prices as newly generated ones.
    for owner in 2:
        for item in offers[owner]:
            if item.get("type","")=="joker":item.cost=Jokers.price(item.id)+(2 if item.get("edition",0)>0 else 0)
    rng.state=int(data.rng)
    if not opponent.contains(" THE "):
        var identity=preload("res://scripts/fantasy_opponents.gd").create(hash(opponent),"GOBLIN" if avatar==0 else "ORC" if avatar==7 else "OGRE")
        opponent=identity.name;avatar=identity.id
    if int(data.get("discard_rules",1))<2:
        for owner in 2:discards[owner]+=1
    sound_cues.clear();shuffle_age=99;result_age=99;income_sound_count=maxi(result.get("income",[0,0])[0],result.get("income",[0,0])[1])
    if is_boss_defeating():preload("res://scripts/poker_boss_victory.gd").queue_remaining(self)
    selected.clear();pressed_card=-1;dragging=false;purchase_target=-1;joker_selected=-1
    paused=false;help_open=false;confirm_new=false;autoplay=false;hints=false
    preview_key="";preview_cache={};cpu_wait=0.6;deal_age=0
    hand_motion.reset();hand_motion.sync(self,false,true);receipt={};purchase_age=99;play_age=1;outgoing={};clear_age=99
    travel.reset()
    Shop.repair_packs(self)
    return true

func go_home(g) -> void:
    sale_id=-1
    details_held=false;details_mouse_held=false;details_slide=0
    save()
    g.frontend.at_home=true
    g.frontend.hub="poker"
    g.frontend.started=false
    g.modal="home"
    paused=false;help_open=false;pressed_card=-1;dragging=false
    g.ui_help.reset()

func show_help(g, from_home: bool=false) -> void:
    help_open=true;help_from_home=from_home
    g.modal="poker"
    g.ui_help.reset()

func boss() -> Dictionary:
    if solo_boss:
        var value=Rules.BOSSES[Solo.decree(stage)].duplicate()
        value.rule=str(value.rule).replace(" Both players follow this rule.","").replace(" for each player","")
        return value
    return Rules.BOSSES[boss_id] if boss_id>=0 else {}

func context(owner: int) -> Dictionary:
    return {"levels":levels[owner],"jokers":jokers[owner],"editions":editions[owner],"joker_boosts":joker_boosts[owner],"progress":progress[owner],"boss":boss(),"used":used[owner],"last_kind":last_kind[owner],"play_limit":play_limit(owner),"round_play":plays[owner]+1,"total_play":total_plays[owner]+1,"discarded":discarded_since[owner],"discards_left":discards[owner],"money":money[owner],"behind":scores[owner]<(boss_target if solo_boss else scores[1-owner])}

func preview(indices: Array) -> Dictionary:
    if indices.is_empty():return {}
    var key=str([indices,hands[0],context(0)])
    if key!=preview_key:
        preview_key=key
        var cards=[];var kept=[]
        for i in hands[0].size():
            if i in indices:cards.append(hands[0][i])
            else:kept.append(hands[0][i])
        preview_cache=Scoring.score(cards,kept,context(0),null,false)
    return preview_cache

func best_hint() -> Array:
    var key=str([hands[0],context(0)])
    if hint_key!=key:
        hint_key=key
        hint_indices=AI.best(hands[0],context(0)).indices
    return hint_indices

func draw_to(owner: int, audible: bool=true, delay: float=0.08) -> void:
    var count=0
    var added=[]
    while hands[owner].size()<hand_limit(owner) and not piles[owner].is_empty():
        var card=piles[owner].pop_back()
        hands[owner].append(card);added.append(card);count+=1
    if owner==0 and sort_enabled:hands[0].sort_custom(_card_before)
    travel.deal(owner,added,delay)
    if audible and owner==0:
        for i in count:queue_sound("BL_card3",delay+travel.DEAL_TIME+i*travel.DEAL_GAP,-13,1.0+i*0.015)
    deal_age=0

func start_round() -> void:
    Review.reset(self)
    sale_id=-1;sale_fx={}
    boss_emblem.reset()
    if boss_chatter!=null:boss_chatter.reset()
    if rival_chatter!=null:rival_chatter.reset()
    boss_intro=boss_id>=0;boss_intro_age=0;last_hand_warning=""
    score_fire_heat=0;score_fire_owner=0;last_hand_points=0;last_hand_values=Vector2.ZERO;last_hand_name="READY TO PLAY"
    hand_motion.reset()
    travel.reset()
    sound_cues.clear();shuffle_age=99;result_age=99
    outgoing={};clear_age=99
    receipt={};purchase_age=99
    scores=[0,0];plays=[0,0];used=[[],[]];last_kind=[-1,-1];discarded_since=[0,0]
    discards=[discard_limit(0),discard_limit(1)]
    for owner in 2:
        if solo_boss and owner==1:
            hands[owner]=[];piles[owner]=[]
            continue
        progress[owner].erase(347)
        progress[owner].erase(349)
        piles[owner]=decks[owner].duplicate(true)
        for i in range(piles[owner].size()-1,0,-1):
            var other=rng.randi_range(0,i)
            var saved=piles[owner][i];piles[owner][i]=piles[owner][other];piles[owner][other]=saved
        hands[owner]=[]
        draw_to(owner)
    side=0 if solo_boss else (round_number+stage)%2
    phase="play";pending={};selected.clear();joker_selected=-1;purchase_target=-1
    cpu_wait=0.75;preview_key="";sort_age=99
    hand_motion.sync(self)
    message="Your turn. Select up to five cards." if side==0 else opponent+" is choosing a hand."
    save()

func play(owner: int, indices: Array) -> bool:
    if (solo_boss and owner!=0) or boss_intro or phase!="play" or side!=owner or plays[owner]>=play_limit(owner) or indices.is_empty() or indices.size()>5:return false
    var seen={}
    for i in indices:
        if not i is int or i<0 or i>=hands[owner].size() or seen.has(i):return false
        seen[i]=true
    var cards=[];var kept=[]
    for i in hands[owner].size():
        if seen.has(i):cards.append(hands[owner][i])
        else:kept.append(hands[owner][i])
    var scored=Scoring.score(cards,kept,context(owner),rng,true)
    if scored.is_empty():return false
    Review.record(self,owner,cards,scored)
    var origins=[]
    var origin_angles=[];var origin_sizes=[]
    for i in hands[owner].size():
        if seen.has(i):
            origins.append(hand_motion.rect(self,i).position if owner==0 else View.rival_hand_rect(i).position)
            origin_angles.append(hand_motion.angle(self,i) if owner==0 else 0.0)
            origin_sizes.append(hand_motion.rect(self,i).size if owner==0 else View.rival_hand_rect(i).size)
    pending={"owner":owner,"hand_level":levels[owner][scored.kind],"cards":cards.duplicate(true),"result":scored,"old_score":scores[owner],"origins":origins,"origin_angles":origin_angles,"origin_sizes":origin_sizes,"fire_threshold":fire_threshold(owner)}
    score_fire_heat=0;score_fire_owner=owner
    play_age=0
    outgoing={};clear_age=99
    scores[owner]+=scored.score
    if owner==0:run_score+=scored.score
    money[owner]+=scored.cash
    for id in scored.updates:progress[owner][id]=scored.updates[id]
    for i in cards.size():queue_sound("BL_card1",DROP_TRAVEL+i*DROP_INTERVAL,-9,1.0+i*0.025)
    resource_flash[owner].plays=0
    plays[owner]+=1
    if scored.score>0:total_plays[owner]+=1
    if scored.score>0:
        if scored.kind not in used[owner]:used[owner].append(scored.kind)
        last_kind[owner]=scored.kind
    discarded_since[owner]=0
    hands[owner]=kept
    draw_to(owner,owner==0,DROP_TRAVEL+(cards.size()-1)*DROP_INTERVAL+0.14)
    selected.clear();pressed_card=-1;dragging=false;preview_key=""
    phase="counting";count_index=0;count_age=0
    message=("YOU" if owner==0 else opponent)+" / "+scored.name
    save()
    return true

func discard(owner: int, indices: Array) -> bool:
    if (solo_boss and owner!=0) or boss_intro or phase!="play" or side!=owner or discards[owner]<=0 or indices.is_empty() or indices.size()>5:return false
    var seen={}
    for i in indices:
        if not i is int or i<0 or i>=hands[owner].size() or seen.has(i):return false
        seen[i]=true
    if piles[owner].is_empty():return false
    travel.discard(self,owner,indices)
    var kept=[]
    for i in hands[owner].size():
        if not seen.has(i):kept.append(hands[owner][i])
    hands[owner]=kept
    resource_flash[owner].discards=0
    queue_sound("BL_cardFan2",0,-9)
    for i in indices.size():queue_sound("BL_cardSlide1",i*travel.TOSS_GAP,-12,0.98+i*0.025)
    discards[owner]-=1;discarded_since[owner]+=1
    draw_to(owner,true,0.20+(indices.size()-1)*travel.TOSS_GAP)
    selected.clear();preview_key="";cpu_wait=0.65
    message=("You" if owner==0 else opponent)+" discarded %d cards. The scoring play is still available." % indices.size()
    save()
    return true

func current_event() -> Dictionary:
    if phase!="counting" or pending.is_empty() or count_index>=pending.result.events.size():return {}
    return pending.result.events[count_index]

func event_duration(e: Dictionary) -> float:
    if e.kind=="final":return 1.85
    if e.kind=="joker":return 0.90 if e.active else 0.25
    return 0.65 if e.kind in ["card","retrigger","held"] else 0.60

func impact_at(e: Dictionary) -> float:
    return 0.20 if e.kind in ["card","joker","retrigger","held"] else 0.10

func event_progress(e: Dictionary) -> float:
    return smoothstep(impact_at(e),minf(event_duration(e)-0.12,impact_at(e)+0.30),count_age)

func play_count_sound(g,e: Dictionary) -> void:
    if not e.get("active",true):return
    var pitch=clampf(0.96+count_index*0.035,1.0,1.45)
    if e.kind=="final":
        if pending.result.score<=0:g.audio.play("BL_cancel",-14)
        else:g.audio.play("BL_chips2",-9);g.audio.play("BL_coin1",-12)
    elif e.kind in ["joker","retrigger","held"]:
        g.audio.play("BL_multhit2" if "×" in e.label else "BL_multhit1" if "MULT" in e.label else "BL_chips2",-9 if "×" in e.label else -11,pitch)
    elif e.kind=="card":g.audio.play("BL_multhit2" if "×" in e.label else "BL_multhit1" if "MULT" in e.label else "BL_chips1",-12,pitch)
    if solo_boss and e.kind=="final" and pending.result.score>0:g.audio.play("FX_heavy_impact",-14,0.9)
    if solo_boss and e.kind=="final" and boss_chatter!=null:boss_chatter.react(self,pending.result.score)

func reward_coins_at_age() -> int:
    return maxi(0,floori((result_age-REWARD_COUNT_DELAY)/REWARD_COIN_INTERVAL))

func shown_result_score(owner: int) -> int:
    var value=int(result.get("scores",[0,0])[owner])
    if solo_boss and owner==1:return value
    var progress=clampf((result_age-0.25-owner*0.15)/RESULT_TALLY_DURATION,0,1)
    return roundi(value*smoothstep(0,1,progress))

func shown_score(owner: int) -> int:
    if phase!="counting" or pending.owner!=owner:return scores[owner]
    var e=current_event()
    return pending.old_score+(roundi(pending.result.score*smoothstep(0,1,count_age/event_duration(e))) if e.get("kind","")=="final" else 0)

func count_values() -> Vector2:
    if pending.is_empty():
        return Vector2(outgoing.result.chips,outgoing.result.mult) if not outgoing.is_empty() and clear_age<0.5 else Vector2.ZERO
    if phase!="counting":return Vector2(pending.result.chips,pending.result.mult)
    var e=current_event()
    if e.is_empty():return Vector2(pending.result.chips,pending.result.mult)
    var previous=pending.result.events[maxi(0,count_index-1)]
    return Vector2(previous.chips,previous.mult).lerp(Vector2(e.chips,e.mult),event_progress(e))

func finish_count() -> void:
    if not solo_boss and rival_chatter!=null:rival_chatter.react(self,pending.owner,pending.result.score)
    if solo_boss and boss_chatter!=null:boss_chatter.react(self,pending.result.score)
    last_hand_warning=pending.result.get("warning","");last_warning_owner=pending.owner
    remember_hand_score(pending.owner,pending.result.score)
    last_hand_points=pending.result.score
    last_hand_values=Vector2(pending.result.chips,pending.result.mult)
    last_hand_name=pending.result.name
    outgoing=pending
    pending={}
    clear_age=0
    phase="play"
    if solo_boss:
        if scores[0]>=boss_target or plays[0]>=play_limit(0):settle_round();return
        side=0;message="Reach "+boss().name+"'s target. Choose your next hand.";cpu_wait=0.75;save();return
    if plays[0]>=play_limit(0) and plays[1]>=play_limit(1):settle_round();return
    side=1-side
    if plays[side]>=play_limit(side):side=1-side
    cpu_wait=0.75
    message="Your turn. Select up to five cards." if side==0 else opponent+" is choosing a hand."
    save()

func request_new(g) -> void:
    if alive and phase!="game_over":confirm_new=true
    else:enter(g,true)

func settle_round() -> void:
    if solo_boss:Solo.settle(self);return
    var penalties=[0,0]
    if boss().get("kind","")=="variety":
        for owner in 2:
            if used[owner].size()<2:
                penalties[owner]=floori(scores[owner]*0.25)
                scores[owner]-=penalties[owner]
                if owner==0:run_score-=penalties[owner]
    var winner=-1 if scores[0]==scores[1] else 0 if scores[0]>scores[1] else 1
    var income=[0,0]
    if winner>=0:
        wins[winner]+=1
        for owner in 2:
            income[owner]=5+mini(5,int(money[owner]/5))+(2 if owner==winner else 0)
            money[owner]+=income[owner]
    result={"winner":winner,"scores":scores.duplicate(),"penalties":penalties,"income":income,"boss":boss().get("name",""),"round":round_number}
    phase="round_result"
    if winner==0:preload("res://scripts/poker_defeat.gd").prepare(result)
    if wins.max()>=3:
        if wins[0]>=3:result.qualifier=true
        else:phase="game_over"
        if wins[1]>=3:
            alive=false;autoplay=false
            preload("res://scripts/poker_defeat.gd").prepare(result)
            pending_score={"score":run_score,"stage":stage,"date":Time.get_date_string_from_system()}
    best_score=maxi(best_score,run_score)
    highest_stage=maxi(highest_stage,stage)
    save_profile()
    cpu_wait=1.0
    begin_shuffle()
    save()

func advance(g) -> void:
    review_open=false
    if is_boss_defeating():return
    if phase=="round_result":
        if result.get("qualifier",false):Solo.prepare(self,g)
        elif result.winner<0:start_round()
        else:round_number+=1;prepare_shop(g)
    elif phase=="stage_result":
        # Legacy stage-win saves still owe their first solo boss challenge.
        if not solo_boss:Solo.prepare(self,g);return
        solo_boss=false;boss_target=0
        stage+=1;round_number=1;wins=[0,0]
        Rivals.spawn(self)
        prepare_shop(g)

func make_offers(g,owner: int=0) -> Array:
    return Shop.make_offers(self,g,owner)

func prepare_shop(g) -> void:
    sale_id=-1;sale_fx={}
    boss_intro=false;boss_intro_age=0
    voucher_state={};Vouchers.generate(self)
    pack_state={}
    boss_id=-1
    if solo_boss:boss_id=Solo.decree(stage)
    bought=[[],[]];shop_counts=[0,0];rerolls=[0,0]
    offers=[make_offers(g,0),[] if solo_boss else make_offers(g,1)]
    phase="shop";selected.clear();purchase_target=-1;joker_selected=-1;pending={}
    message="Prepare for %s: reach %s points. %s" % [boss().name,Scoring.number(boss_target),boss().rule] if solo_boss else "Choose what fits your build. Buy up to two, then start the round."
    receipt={};purchase_age=99
    cpu_wait=1
    save()

func cancel_purchase() -> void:
    if purchase_target<0:return
    purchase_target=-1
    message="Joker purchase cancelled. No gold or purchase used."

func buy(owner: int, slot: int, replace: int=-1) -> bool:
    if solo_boss and owner!=0:return false
    # A pending full-row offer is only a selection, never a paid purchase.
    # Switching offers also drops its replacement target if the new buy fails.
    if owner==0 and purchase_target>=0 and slot!=purchase_target:cancel_purchase()
    if owner==0 and Upgrades.busy(self):return false
    if phase!="shop" or slot<0 or slot>=offers[owner].size() or slot in bought[owner] or shop_counts[owner]>=2:return false
    if not voucher_state.is_empty() or (owner==0 and not pack_state.is_empty()):return false
    var item=offers[owner][slot]
    if money[owner]<item.cost:return false
    if item.type=="pack":return Shop.open(self,owner,slot)
    if not grant_item(owner,item,replace):return false
    if owner==0:sale_id=-1
    money[owner]-=item.cost;bought[owner].append(slot);shop_counts[owner]+=1
    record_purchase(owner,item,slot)
    save()
    return true

func grant_item(owner: int,item: Dictionary,replace: int=-1) -> bool:
    if item.type in ["joker_upgrade","card_upgrade"]:return Upgrades.grant(self,owner,item)
    if item.type=="joker":
        if item.id in jokers[owner]:return false
        if jokers[owner].size()>=5:
            if replace<0 or replace>=5:return false
            var retired=jokers[owner][replace]
            jokers[owner][replace]=item.id
            editions[owner].erase(retired);progress[owner].erase(retired);joker_boosts[owner].erase(retired)
        else:jokers[owner].append(item.id)
        editions[owner][item.id]=item.edition
    elif item.type=="level":
        if owner==1 and levels[owner][item.kind]>=Rivals.level_cap(self):return false
        levels[owner][item.kind]+=1
    else:
        var c=item.card.duplicate(true);c.uid=next_uid;next_uid+=1
        decks[owner].append(c)
    return true

func record_purchase(owner: int,item: Dictionary,slot: int) -> void:
    purchase_target=-1;preview_key=""
    if owner==0:
        purchase_serial+=1;purchase_age=0
        receipt={"item":item.duplicate(true),"slot":slot,"joker_slot":jokers[0].find(item.id) if item.type in ["joker","joker_upgrade"] else -1}
        if item.type in ["joker_upgrade","card_upgrade"]:
            receipt.title=Upgrades.title(self,item)+" STAMPED"
            receipt.detail=Upgrades.detail(item)
            queue_sound("BL_gold_seal",0.35,-10,1.0)
            queue_sound("FX_heavy_impact",0.35,-17,1.0)
        elif item.type=="joker":
            receipt.title=Jokers.title(item.id)+" ADDED TO YOUR ROW"
            receipt.detail="Slot %d / %s" % [receipt.joker_slot+1,Jokers.description(item.id,item.edition)]
        elif item.type=="level":
            receipt.title=Rules.NAMES[item.kind]+" UPGRADED TO LEVEL "+str(levels[0][item.kind])
            var base=Rules.base_values(item.kind,levels[0][item.kind])
            receipt.detail="Every future %s starts with %s Chips × %s Mult." % [Rules.NAMES[item.kind],Scoring.number(base.x),Scoring.number(base.y)]
        else:
            receipt.title="NEW CARD ADDED / DECK %d → %d" % [decks[0].size()-1,decks[0].size()]
            receipt.detail="%s of %s / %s. Shuffled in next round." % [Rules.rank_name(item.card.rank),Rules.SUITS[item.card.suit],Rules.enhancement_text(item.card.enhancement)]
        message=receipt.title

func reroll(g, owner: int) -> bool:
    if solo_boss and owner!=0:return false
    var cost=2+rerolls[owner]
    if not voucher_state.is_empty() or phase!="shop" or money[owner]<cost or shop_counts[owner]>=2 or (owner==0 and (not pack_state.is_empty() or Upgrades.busy(self))):return false
    money[owner]-=cost;rerolls[owner]+=1
    var fresh=make_offers(g,owner)
    for i in 2:offers[owner][i]=fresh[i]
    bought[owner]=bought[owner].filter(func(slot):return slot>=2);purchase_target=-1
    if owner==0:receipt={};purchase_age=99;message="Fresh offers. Your two-purchase limit stays the same."
    save()
    return true

func joker_value(id: int, owner: int) -> float:
    return preload("res://scripts/poker_shop_ai.gd").joker_value(self,owner,id,editions[owner].get(id,0))

func shop_ai(owner: int) -> void:
    if solo_boss and owner!=0:return
    var planner=preload("res://scripts/poker_shop_ai.gd")
    for purchase in 2:
        var build=planner.profile(self,owner)
        var plan=planner.next_purchase(self,owner,build)
        var voucher_value=Vouchers.ai_value(self,owner)
        var trades=preload("res://scripts/poker_shop_trades.gd")
        var trade=trades.next_trade(self,owner,build)
        if not trade.is_empty() and trade.value>maxf(plan.value,voucher_value):
            if trades.execute(self,owner,trade):continue
        if voucher_value>plan.value:
            if Vouchers.buy(self,owner):
                if owner==0:Vouchers.redeem(self,true);voucher_state.reveal_age=1;Vouchers.close(self)
                continue
        if plan.slot<0:break
        if not buy(owner,plan.slot,plan.replace):break
        if owner==0 and not pack_state.is_empty():Shop.resolve_ai(self,owner,pack_state.options)
    planner.arrange(self,owner)

func leave_shop() -> void:
    if phase!="shop" or not voucher_state.is_empty() or not pack_state.is_empty() or Upgrades.busy(self):return
    shop_ai(1)
    start_round()

func tick(g, delta: float) -> void:
    if g.modal!="poker" or review_open:return
    if boss_intro and not paused and not help_open:
        if boss_intro_age==0:
            g.audio.play("FX_heavy_impact",-14,0.8,true)
            g.audio.play("BL_gold_seal",-14,0.9,true)
        boss_intro_age+=delta;boss_emblem.tick(delta)
        if autoplay and boss_intro_age>=1.8:acknowledge_boss()
        return
    age+=delta;deal_age+=delta;sort_age+=delta;purchase_age+=delta
    details_slide=move_toward(details_slide,1.0 if details_held and not paused and not help_open else 0.0,delta*5)
    joker_swap_age+=delta
    for flash in resource_flash:
        flash.plays+=delta;flash.discards+=delta
    if paused or help_open or confirm_new or details_held:
        boss_emblem.release();return
    boss_emblem.tick(delta)
    Sales.tick(self,delta)
    Vouchers.tick(self,g,delta)
    Shop.tick(self,g,delta)
    hand_motion.tick(self,delta)
    if phase=="counting":
        score_fire_owner=pending.owner
        var live=count_values()
        var target=points_heat(minf(live.x*live.y,pending.result.score),pending.get("fire_threshold",fire_threshold(pending.owner)))
        score_fire_heat=move_toward(score_fire_heat,target,delta*3.0)
    else:score_fire_heat=move_toward(score_fire_heat,0.0,delta*0.42)
    var speed=2.75 if phase=="counting" and not boss_emblem.pressed and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) else 1.0
    travel.tick(self,delta*speed)
    play_age+=delta*speed;clear_age+=delta
    tick_sounds(g,delta*speed)
    if clear_age>=0.5:outgoing={}
    if is_boss_defeating():
        boss_defeat_age+=delta
        if not is_boss_defeating():result_age=0;income_sound_count=0;save()
        return
    if shuffle_age<SHUFFLE_TIME:
        shuffle_age+=delta
        return
    if phase in ["round_result","stage_result","game_over"]:
        result_age+=delta
        var shown=reward_coins_at_age()
        var max_income=maxi(result.get("income",[0,0])[0],result.get("income",[0,0])[1])
        if mini(max_income,shown)>income_sound_count:
            income_sound_count=mini(max_income,shown)
            g.audio.play("BL_coin"+str(mini(7,income_sound_count)),-10,1.0+income_sound_count*0.025,true)
    if phase=="counting":
        var remaining=delta*speed
        while phase=="counting" and remaining>0.00001:
            var e=current_event()
            var next_age=minf(event_duration(e),count_age+remaining)
            if count_age<impact_at(e) and next_age>=impact_at(e):play_count_sound(g,e)
            remaining-=next_age-count_age
            count_age=next_age
            if count_age>=event_duration(e):
                count_index+=1;count_age=0
                if count_index>=pending.result.events.size():finish_count();break
            else:break
        return
    if phase=="play" and ((side==1 and not solo_boss) or autoplay):
        if travel.busy():return
        cpu_wait-=delta
        if cpu_wait<=0:
            var plan=AI.best(hands[side],context(side))
            var budget=ai_discard_allowance(side)
            var drop=AI.discard(hands[side],context(side),budget,plan)
            if not drop.is_empty():discard(side,drop)
            else:play(side,plan.indices)
    elif autoplay:
        cpu_wait-=delta
        if cpu_wait<=0:
            cpu_wait=0.8
            if phase=="shop":shop_ai(0);leave_shop()
            elif phase in ["round_result","stage_result"]:advance(g)

func can_act() -> bool:
    return not boss_intro and phase=="play" and not details_held and not travel.busy() and not is_shuffling() and clear_age>=0.5 and side==0 and not paused and not help_open and not autoplay

func is_boss_defeating() -> bool:
    return solo_boss and phase=="stage_result" and result.get("winner",-1)==0 and boss_defeat_age<preload("res://scripts/poker_boss_victory.gd").DURATION

func acknowledge_boss() -> void:
    boss_intro=false;details_held=false;details_mouse_held=false;details_slide=0
    save()

func hand_hit(pos: Vector2) -> int:
    # Hit-test the same stacking order used to draw the hand.
    for i in range(hands[0].size()-1,-1,-1):
        var box=hand_motion.rect(self,i)
        var local=Transform2D(hand_motion.angle(self,i),box.get_center()).affine_inverse()*pos
        if Rect2(-box.size/2,box.size).has_point(local):return i
    return -1

func finish_drag(g, pos: Vector2) -> void:
    if pressed_card<0:return
    if not can_act():
        pressed_card=-1;dragging=false;sweeping=false;return
    if sweeping:sweep_to(pos)
    elif dragging:
        if View.TABLE.has_point(pos) and play(0,selected):pass
        else:hand_motion.return_drag(self)
    elif pressed_card in selected:selected.erase(pressed_card);queue_sound("BL_card3",0,-15,0.96)
    elif selected.size()<5:selected.append(pressed_card);queue_sound("BL_card3",0,-13,1.05)
    else:message="Choose at most five cards."
    pressed_card=-1;dragging=false;sweeping=false;sweep_boxes.clear();sweep_seen.clear();preview_key=""
    hand_motion.sync(self)

func begin_card_press(index: int,pos: Vector2) -> void:
    pressed_card=index;press_position=pos;drag_position=pos;dragging=false;sweeping=false
    sweep_adding=index not in selected;sweep_seen.clear();sweep_boxes.clear();sweep_from=pos
    # Freeze hit regions during the gesture so raised cards cannot move out
    # from under the pointer. The visible hand still animates normally.
    for i in hands[0].size():
        sweep_boxes.append({"rect":hand_motion.rect(self,i),"angle":hand_motion.angle(self,i),"uid":hands[0][i].uid})

func sweep_hit(point: Vector2) -> int:
    for i in range(sweep_boxes.size()-1,-1,-1):
        var face=sweep_boxes[i]
        var local=Transform2D(face.angle,face.rect.get_center()).affine_inverse()*point
        if Rect2(-face.rect.size/2,face.rect.size).has_point(local):return i
    return -1

func sweep_to(point: Vector2) -> void:
    var steps=clampi(ceili(sweep_from.distance_to(point)/10.0),1,512)
    var changes=0
    for step in range(steps+1):
        var index=sweep_hit(sweep_from.lerp(point,float(step)/steps))
        if index<0:continue
        var uid=sweep_boxes[index].uid
        if sweep_seen.has(uid):continue
        sweep_seen[uid]=true
        if sweep_adding and index not in selected:
            if selected.size()>=5:message="Choose at most five cards.";continue
            selected.append(index);changes+=1
        elif not sweep_adding and index in selected:selected.erase(index);changes+=1
        else:continue
        queue_sound("BL_card3",(changes-1)*0.025,-14,1.05 if sweep_adding else 0.96)
    sweep_from=point
    if changes>0:preview_key="";hand_motion.sync(self)

func handle(g, e: InputEvent) -> void:
    if review_open:Review.handle(self,e);return
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_F6:preload("res://scripts/poker_testing.gd").skip_round(g,self);return
        if e.keycode==KEY_F7:preload("res://scripts/poker_testing.gd").next_boss(g,self);return
    if boss_emblem.handle(g,self,e):return
    if is_boss_defeating() and not paused and not help_open and not confirm_new:
        if (e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and View.MENU.has_point(e.position)):
            paused=true;save()
        return
    if boss_intro and not paused and not help_open:
        if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE:paused=true;return
        var proceed=e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ENTER,KEY_KP_ENTER]
        proceed=proceed or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT)
        if proceed and boss_intro_age>=0.35:acknowledge_boss();g.audio.play("BL_button",-14)
        return
    if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
        if details_mouse_held and not e.pressed:
            details_mouse_held=false;details_held=false;return
        if e.pressed and phase!="shop" and not paused and not help_open and not confirm_new and View.HELP.has_point(e.position):
            details_mouse_held=true;details_held=true;return
    if e is InputEventKey and e.keycode==KEY_SPACE and (not pack_state.is_empty() or not voucher_state.is_empty()):return
    if e is InputEventKey and e.keycode==KEY_SPACE and phase!="shop" and not help_open:
        details_held=(e.pressed or details_mouse_held) and not paused
        return
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_ESCAPE:
            if phase=="shop" and sale_id>=0:
                sale_id=-1;return
            if phase=="shop" and purchase_target>=0:
                cancel_purchase()
            elif help_open:
                help_open=false
                if help_from_home:go_home(g)
            elif confirm_new:confirm_new=false
            else:paused=not paused;save()
            return
        if e.keycode==KEY_SPACE:
            if help_open:
                help_open=false
                if help_from_home:go_home(g)
            else:help_open=true;help_from_home=false
            return
        if e.unicode>=32:
            cheat_buffer=(cheat_buffer+String.chr(e.unicode).to_lower()).right(13)
            if cheat_buffer.ends_with("ogreskip"):cheat_buffer="";preload("res://scripts/poker_testing.gd").skip_round(g,self);return
            if cheat_buffer.ends_with("ogreboss"):cheat_buffer="";preload("res://scripts/poker_testing.gd").next_boss(g,self);return
            if cheat_buffer.ends_with("johnromeroai"):autoplay=not autoplay;cheat_buffer="";cpu_wait=0.5
            if cheat_buffer.ends_with("johnromerogod"):hints=not hints;cheat_buffer=""
        if e.keycode==KEY_ENTER and can_act():play(0,selected)
    if e is InputEventMouseMotion and pressed_card>=0 and can_act():
        drag_position=e.position
        var movement=drag_position-press_position
        if sweeping:sweep_to(drag_position)
        elif not dragging and movement.length()>9 and absf(movement.x)>absf(movement.y)*1.15:
            sweeping=true;sweep_to(drag_position)
        elif movement.length()>9:
            if not dragging and pressed_card not in selected:selected=[pressed_card]
            dragging=true
        return
    if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT:return
    if not e.pressed:finish_drag(g,e.position);return
    var pos=e.position
    if help_open:
        if View.CLOSE_HELP.has_point(pos):
            help_open=false
            if help_from_home:go_home(g)
        return
    if confirm_new:
        if Rect2(425,510,260,55).has_point(pos):enter(g,true)
        elif Rect2(755,510,260,55).has_point(pos):confirm_new=false
        return
    if paused:
        if Rect2(540,335,360,55).has_point(pos):paused=false
        elif Rect2(540,410,360,55).has_point(pos):help_open=true;help_from_home=false
        elif Rect2(540,485,360,55).has_point(pos):g.frontend.settings.open(g,"poker")
        elif Rect2(540,560,360,55).has_point(pos):request_new(g)
        elif Rect2(540,635,360,55).has_point(pos):go_home(g)
        return
    if is_shuffling():return
    if View.MENU.has_point(pos):paused=true;save();return
    if View.HELP.has_point(pos):help_open=true;help_from_home=false;return
    if phase in ["round_result","stage_result","game_over"]:
        if Review.button(self).has_point(pos):Review.open(self)
        elif View.RESULT_SCORES.has_point(pos):g.frontend.show_scores(g,true)
        elif View.CONTINUE.has_point(pos):
            if phase=="game_over":request_new(g)
            else:advance(g)
        elif View.RESULT_HOME.has_point(pos):go_home(g)
        return
    if details_held:
        if details_slide>=0.99:
            if View.DECK_REMAINING.has_point(pos):deck_full=false
            elif View.DECK_FULL.has_point(pos):deck_full=true
        return
    if phase=="counting":return
    if phase=="shop":
        if Upgrades.busy(self):return
        if Sales.ACTION.has_point(pos) and sale_id>=0:
            Sales.sell(g,self,sale_id);return
        if not voucher_state.is_empty():
            if preload("res://scripts/poker_voucher_view.gd").REDEEM.has_point(pos):
                if voucher_state.redeemed:Vouchers.close(self)
                else:Vouchers.redeem(self)
            return
        if preload("res://scripts/poker_voucher_view.gd").SLOT.has_point(pos):
            if Vouchers.buy(self,0):g.audio.play("BL_coin1",-10)
            return
        if not pack_state.is_empty():
            if pack_state.age<Shop.READY:return
            if View.PACK_SKIP.has_point(pos):Shop.skip(self);return
            if pack_state.selected>=0:
                for i in jokers[0].size():
                    if View.owned_joker_rect(self,0,i).has_point(pos):
                        if Shop.choose(self,pack_state.selected,i):g.audio.play("BL_coin1",-12)
                        return
            for i in pack_state.options.size():
                if View.pack_choice_rect(i).has_point(pos):
                    if Shop.choose(self,i):g.audio.play("BL_coin1",-12)
                    return
            return
        if purchase_target>=0 and Shop.CANCEL_REPLACEMENT.has_point(pos):cancel_purchase();return
        if View.CONTINUE.has_point(pos):sale_id=-1;leave_shop();return
        if View.REROLL.has_point(pos):
            sale_id=-1
            cancel_purchase()
            if reroll(g,0):g.audio.play("BL_coin1",-10)
            return
        for i in jokers[0].size():
            if joker_display_rect(i).has_point(pos):
                if purchase_target>=0:
                    if buy(0,purchase_target,i):g.audio.play("FX_magic",-17)
                else:Sales.select(self,jokers[0][i])
                return
        for slot in offers[0].size():
            if View.offer_rect(slot).has_point(pos):
                sale_id=-1
                cancel_purchase()
                var item=offers[0][slot]
                if item.type=="joker" and jokers[0].size()>=5 and item.id not in jokers[0] and money[0]>=item.cost and slot not in bought[0] and shop_counts[0]<2:
                    purchase_target=slot;receipt={};purchase_age=99;message="Not paid yet. Choose a Joker to replace, or cancel."
                elif buy(0,slot):g.audio.play("BL_coin1",-10)
                else:receipt={};purchase_age=99;message=purchase_issue(0,slot)
                return
    if not can_act():return
    if View.PLAY.has_point(pos):
        play(0,selected)
        return
    if View.DISCARD.has_point(pos):
        discard(0,selected)
        return
    if View.SORT_RANK.has_point(pos) or View.SORT_SUIT.has_point(pos):
        sort_hand(1 if View.SORT_SUIT.has_point(pos) else 0)
        g.audio.play("BL_cardFan2",-11)
        return
    for i in jokers[0].size():
        if joker_display_rect(i).has_point(pos):
            if joker_selected<0:joker_selected=i
            else:
                swap_jokers(joker_selected,i)
                g.audio.play("BL_cardSlide1",-11,1.05,true)
                joker_selected=-1;preview_key="";save()
            return
    var hit=hand_hit(pos)
    if hit>=0:
        begin_card_press(hit,pos)

func ai_discard_allowance(owner: int) -> int:
    if owner==0:return discards[owner]
    return mini(discards[1],maxi(0,Rivals.discard_budget(self)-(discard_limit(1)-discards[1])))

func hand_limit(owner: int) -> int:return 8+int("hand" in vouchers[owner])
func play_limit(owner: int) -> int:return PLAYS_PER_ROUND+int("play" in vouchers[owner])
func discard_limit(owner: int) -> int:return DISCARDS_PER_ROUND+int(20 in jokers[owner])+int("discard" in vouchers[owner])
func plays_left(owner: int) -> int:return play_limit(owner) if phase=="shop" else maxi(0,play_limit(owner)-plays[owner])
func discards_left(owner: int) -> int:return discard_limit(owner) if phase=="shop" else maxi(0,discards[owner])
func is_shuffling() -> bool:return shuffle_age<SHUFFLE_TIME

func queue_sound(key: String, delay: float=0, volume: float=-12, pitch: float=1) -> void:
    sound_cues.append({"key":key,"at":sound_age+delay,"volume":volume,"pitch":pitch})

func tick_sounds(g,delta: float) -> void:
    sound_age+=delta
    var left=[]
    for cue in sound_cues:
        if cue.at<=sound_age:g.audio.play(cue.key,cue.volume,cue.pitch,true)
        else:left.append(cue)
    sound_cues=left

func begin_shuffle() -> void:
    shuffle_age=0;result_age=0;income_sound_count=0
    sound_cues.clear()
    var keys=["BL_cardFan2","BL_cardSlide1","BL_card3","BL_card1","BL_card3","BL_card1","BL_cardSlide2","BL_cardFan2"]
    var times=[0.0,0.22,0.48,0.62,0.78,0.94,1.16,1.43]
    for i in keys.size():queue_sound(keys[i],times[i],-10,0.98+i*0.018)
    if not str(result.get("boss","")).is_empty():queue_sound("BL_gold_seal",SHUFFLE_TIME+0.08,-10)

func _card_before(a: Dictionary,b: Dictionary) -> bool:
    if sort_by_suit and a.suit!=b.suit:return a.suit<b.suit
    if a.rank!=b.rank:return a.rank>b.rank
    if a.suit!=b.suit:return a.suit<b.suit
    return a.uid<b.uid

func sort_hand(mode: int=-1) -> void:
    hand_motion.sync(self)
    var chosen={}
    for index in selected:chosen[hands[0][index].uid]=true
    sort_by_suit=not sort_by_suit if mode<0 else mode==1
    sort_enabled=true
    hands[0].sort_custom(_card_before)
    selected.clear()
    for i in hands[0].size():
        if chosen.has(hands[0][i].uid):selected.append(i)
    hand_motion.sync(self,true)
    sort_age=0;preview_key=""
    save()

func purchase_issue(owner: int, slot: int) -> String:
    var item=offers[owner][slot]
    if slot in bought[owner]:return "Already bought. This purchase is active for your run."
    if item.type=="joker" and item.id in jokers[owner]:return "You already have this Joker. Its Poker ability is active in your row."
    if shop_counts[owner]>=2:return "Both purchases used. Start the round to put your build to work."
    if money[owner]<item.cost:return "You need $%d more for this. Unspent money carries into later shops." % (item.cost-money[owner])
    if item.type=="pack":return "Open for $%d. Reveal two choices and keep one." % item.cost
    return "Buy for $%d. Uses one of your two purchases." % item.cost

func guide_allowed() -> bool:
    # Poker feedback is shown directly in its HUD and table.
    return false

func hand_sentence(kind: int) -> String:
    return ["You have a high-card hand.","You have a pair.","You have two pair.","You have three of a kind.","You have a straight.","You have a flush.","You have a full house.","You have four of a kind.","You have a straight flush.","You have five of a kind.","You have a flush house.","You have a flush five."][clampi(kind,0,11)]

func guide_info() -> Dictionary:
    if purchase_target>=0:return {"key":"replace","text":"Your row is full. Click a Joker below to replace it. Its old growth and edition will be lost."}
    if not receipt.is_empty() and purchase_age<7:
        var item=receipt.item
        var line="Nice pick! "+Jokers.title(item.id)+" is in your row now. Hover it to check its Poker ability." if item.type=="joker" else "That new card is in your deck. It will be shuffled in next round, with its bonus attached."
        if item.type=="level":line=Rules.NAMES[item.kind]+" is now level %d! Every future hand of that type starts with more Chips and Mult." % levels[0][item.kind]
        return {"key":"purchase:"+str(purchase_serial),"text":line}
    if phase=="shop":
        var tips=["Jokers join your row. Hand upgrades strengthen one poker hand for the whole run. Extra cards join your deck next round.","Open a pack to reveal two choices and keep one. Each pack counts as one purchase.","A hand upgrade helps every time you play that hand type. Pick the hands your Jokers already reward.","Hover an offer for details. Keep some money: every $5 saved earns $1 interest after the round, up to $5."]
        var index=int(age/20)%tips.size()
        return {"key":"shop:"+str(index),"text":tips[index]}
    if not selected.is_empty() and can_act():
        var hand=preview(selected)
        if hand.get("warning","")!="":return {"key":"blocked:"+hand.warning,"text":hand.warning}
        return {"key":"selection:"+hand.get("name","HIGH CARD"),"text":"You have a royal flush." if hand.get("name","")=="ROYAL FLUSH" else hand_sentence(hand.get("kind",0))}
    if side==0 and last_warning_owner==0 and last_hand_warning!="":return {"key":"last-block:"+last_hand_warning,"text":last_hand_warning}
    var tips=["Win three duel rounds, then beat the solo boss score target to clear the stage.","Try sorting by suit to find a Flush, or by rank to spot pairs and Straights.","Put +Mult Jokers before ×Mult. Click two of your Jokers to swap their scoring order.","Discarding changes your cards without spending a scoring play. You get four discard actions each round."]
    var index=int(age/22)%tips.size()
    return {"key":"play:"+str(index),"text":tips[index]}

func draw(g) -> void:View.draw(g,self)

func joker_display_rect(index: int) -> Rect2:
    var target=View.owned_joker_rect(self,0,index)
    var id=jokers[0][index]
    if joker_swap_age<0.48 and joker_motion.has(id):
        var t=clampf(joker_swap_age/0.48,0,1)
        target.position=joker_motion[id].lerp(target.position,smoothstep(0,1,t))
        target.position.y-=sin(t*PI)*16
    return target

func swap_jokers(first: int, second: int) -> void:
    var origins={}
    for i in [first,second]:origins[jokers[0][i]]=joker_display_rect(i).position
    joker_motion.clear()
    joker_motion=origins
    var saved=jokers[0][first]
    jokers[0][first]=jokers[0][second];jokers[0][second]=saved
    joker_swap_age=0

func remember_hand_score(owner: int,points: float) -> void:
    if points<=0:return
    recent_hand_scores[owner].append(points)
    if recent_hand_scores[owner].size()>8:recent_hand_scores[owner].pop_front()

func fire_threshold(owner: int) -> float:
    var history=recent_hand_scores[owner].duplicate()
    if history.is_empty():return 300.0
    history.sort()
    var middle=int(history.size()/2)
    var median=float(history[middle]) if history.size()%2 else (float(history[middle-1])+float(history[middle]))/2.0
    return maxf(300.0,median*1.6)

static func points_heat(points: float,threshold: float=300.0) -> float:
    return smoothstep(threshold,threshold*2.5,points)
