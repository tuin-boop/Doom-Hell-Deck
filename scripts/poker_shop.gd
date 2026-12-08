extends RefCounted
const J=preload("res://scripts/poker_jokers.gd")
const R=preload("res://scripts/poker_rules.gd")
const Upgrades=preload("res://scripts/poker_upgrades.gd")
const READY=1.95
const CANCEL_REPLACEMENT=Rect2(1100,790,260,40)

static func make_offers(p,g,owner: int=0) -> Array:
    var offer_rng=p.rng
    if owner==1:
        offer_rng=RandomNumberGenerator.new()
        offer_rng.seed=hash(str(p.shop_seed)+":rival-shop:"+str(p.stage)+":"+str(p.round_number)+":"+str(p.rerolls[owner]))
    var pool=[]
    for id in J.IDS:
        if id in p.jokers[owner]:continue
        if id==57 and id not in g.hell_meld.profile.purchased_jokers:continue
        pool.append(id)
    for i in range(pool.size()-1,0,-1):
        var index=offer_rng.randi_range(0,i);var old=pool[i];pool[i]=pool[index];pool[index]=old
    var offers=[]
    for slot in 2:
        var roll=offer_rng.randf()
        if roll<0.55:
            var id=pool[slot]
            var edition=offer_rng.randi_range(1,4) if p.stage>=2 and offer_rng.randf()<0.3 else 0
            offers.append({"type":"joker","id":id,"edition":edition,"cost":J.price(id)+(2 if edition>0 else 0)})
        elif roll<0.8:offers.append({"type":"level","kind":offer_rng.randi_range(0,8),"cost":3})
        else:
            var card=R.card(offer_rng.randi_range(2,14),offer_rng.randi_range(0,3),-1)
            card.enhancement=["chips","mult","glass","gold","echo","steel"][offer_rng.randi_range(0,5)]
            offers.append({"type":"card","card":card,"cost":4})
    var joker_choices=[]
    for i in [2,3]:
        var edition=offer_rng.randi_range(1,4) if p.stage>=2 and offer_rng.randf()<0.2 else 0
        joker_choices.append({"type":"joker","id":pool[i],"edition":edition,"cost":0})
    var first=offer_rng.randi_range(0,8);var second=offer_rng.randi_range(0,7)
    if second>=first:second+=1
    offers.append({"type":"pack","kind":"joker","cost":4,"options":joker_choices,"joker_pool":pool.slice(2)})
    offers.append({"type":"pack","kind":"level","cost":4,"options":[{"type":"level","kind":first,"cost":0},{"type":"level","kind":second,"cost":0}]})
    if (p.stage>1 or p.round_number>1) and offer_rng.randf()<0.4:
        var choices=Upgrades.random_choices(p,owner,offer_rng)
        if choices.size()==2:offers[3]={"type":"pack","kind":"boost","cost":4,"options":choices}
    return offers

static func usable(p,owner: int,item: Dictionary) -> bool:
    if owner==1 and item.type=="level" and p.levels[owner][item.kind]>=p.Rivals.level_cap(p):return false
    if item.type in ["joker_upgrade","card_upgrade"]:return Upgrades.usable(p,owner,item)
    return item.get("type","")!="joker" or item.id not in p.jokers[owner]

static func refresh_joker_pack(p,owner: int,pack: Dictionary) -> bool:
    if pack.get("kind","")!="joker":return false
    # Keep valid sealed choices fixed. Repair only owned/repeated choices using
    # a private deterministic RNG; no extra charge, gameplay roll or AI peek.
    var pool: Array=pack.get("joker_pool",J.IDS.filter(func(id):return id!=57))
    var reserved={};var used={};var changed=false
    for item in pack.options:
        if item.get("type","")=="joker" and item.id not in p.jokers[owner]:reserved[item.id]=true
    var repair_rng=RandomNumberGenerator.new()
    repair_rng.seed=hash(str(p.shop_seed)+":pack-repair:"+str(owner)+":"+str(p.stage)+":"+str(p.round_number))
    for item in pack.options:
        if item.get("type","")!="joker":continue
        if item.id in p.jokers[owner] or used.has(item.id):
            var candidates=pool.filter(func(id):return id not in p.jokers[owner] and not reserved.has(id) and not used.has(id))
            if candidates.is_empty():continue
            item.id=candidates[repair_rng.randi_range(0,candidates.size()-1)]
            changed=true
        used[item.id]=true
    return changed

static func repair_packs(p) -> void:
    for owner in 2:
        for slot in p.offers[owner].size():
            var item=p.offers[owner][slot]
            if slot not in p.bought[owner] and item.get("type","")=="pack":refresh_joker_pack(p,owner,item)
    if not p.pack_state.is_empty() and refresh_joker_pack(p,0,p.pack_state):p.pack_state.selected=-1

static func open(p,owner: int,slot: int) -> bool:
    var item=p.offers[owner][slot]
    refresh_joker_pack(p,owner,item)
    if not item.options.any(func(c):return usable(p,owner,c)):return false
    p.money[owner]-=item.cost;p.bought[owner].append(slot);p.shop_counts[owner]+=1
    if owner==0:
        p.sale_id=-1
        p.pack_state={"slot":slot,"kind":item.kind,"options":item.options.duplicate(true),"joker_pool":item.get("joker_pool",J.IDS.filter(func(id):return id!=57)),"age":0.0,"selected":-1}
        p.receipt={};p.purchase_target=-1
        p.message="Choose one reward from your pack."
    else:resolve_ai(p,owner,item.options)
    p.save()
    return true

static func value(p,owner: int,item: Dictionary) -> float:
    return preload("res://scripts/poker_shop_ai.gd").item_plan(p,owner,item).value

static func resolve_ai(p,owner: int,options: Array) -> void:
    var best=-1;var strength=0.0;var replace=-1
    var planner=preload("res://scripts/poker_shop_ai.gd")
    var build=planner.profile(p,owner)
    for i in options.size():
        var plan=planner.item_plan(p,owner,options[i],build)
        if plan.value>strength:best=i;strength=plan.value;replace=plan.replace
    if best<0:
        if owner==0:p.pack_state.age=READY;skip(p)
        return
    if owner==0:
        p.pack_state.age=READY
        choose(p,best,replace)
    else:p.grant_item(owner,options[best],replace)

static func choose(p,index: int,replace: int=-1) -> bool:
    if p.phase!="shop" or p.pack_state.is_empty() or p.pack_state.age<READY:return false
    if index<0 or index>=p.pack_state.options.size():return false
    var item=p.pack_state.options[index]
    if not usable(p,0,item):return false
    if item.type=="joker" and p.jokers[0].size()>=5 and replace<0:
        p.pack_state.selected=index;p.message="Choose a Joker in your row to replace.";p.save();return false
    if not p.grant_item(0,item,replace):return false
    var slot=p.pack_state.slot
    p.pack_state={}
    p.record_purchase(0,item,slot)
    p.receipt.source=Rect2(p.View.pack_choice_rect(index).position+Vector2(70,12),Vector2(160,230))
    p.save()
    return true

static func skip(p) -> void:
    if p.pack_state.is_empty() or p.pack_state.age<READY:return
    p.pack_state={};p.message="Pack skipped. Its gold and purchase have been used.";p.save()

static func tick(p,g,delta: float) -> void:
    if p.pack_state.is_empty():return
    var before=p.pack_state.age
    p.pack_state.age+=delta
    for cue in [{"at":0.3,"key":"BL_crumple1"},{"at":0.65,"key":"BL_crumple2"},{"at":1.0,"key":"BL_magic_crumple"},{"at":1.15,"key":"BL_card3"},{"at":1.31,"key":"BL_foil1"}]:
        if before<cue.at and p.pack_state.age>=cue.at:g.audio.play(cue.key,-19,1,true)

static func migrate(p) -> void:
    for owner in 2:
        if p.offers[owner].size()!=6:continue
        var old=p.offers[owner]
        p.offers[owner]=[old[0],old[1],{"type":"pack","kind":"joker","cost":4,"options":[old[0].duplicate(true),old[2].duplicate(true)]},{"type":"pack","kind":"level","cost":4,"options":[old[3].duplicate(true),old[4].duplicate(true)]}]
        var bought=[]
        for slot in p.bought[owner]:
            var now=slot if slot<2 else 2 if slot==2 else 3 if slot in [3,4] else -1
            if now>=0 and now not in bought:bought.append(now)
        p.bought[owner]=bought
