extends RefCounted
const COST=10
const CHANCE=0.35
const DATA={
    "hand":{"name":"ROOM AT THE TABLE","bonus":"+1 HAND SIZE","detail":"Hold 9 cards instead of 8. Refill to your larger hand after playing or discarding.","color":"69d8ba"},
    "discard":{"name":"SECOND CHANCES","bonus":"+1 DISCARD EACH ROUND","detail":"Start every round with one extra discard. Refresh your hand without spending a play.","color":"e4b75e"},
    "play":{"name":"ONE MORE GAMBIT","bonus":"+1 PLAY EACH ROUND","detail":"Take one extra scoring play each round, including solo boss battles.","color":"b391eb"}}
static func owned(data: Dictionary) -> Array:
    var result=[[],[]];var stored=data.get("vouchers",[[],[]])
    if stored is Array and stored.size()==2:
        for owner in 2:
            if stored[owner] is Array:
                for id in stored[owner]:
                    if id is String and DATA.has(id) and id not in result[owner]:result[owner].append(id)
    return result
static func generate(p) -> void:
    p.voucher_offers=[{},{}]
    for owner in (1 if p.solo_boss else 2):
        var pool=DATA.keys().filter(func(id):return id not in p.vouchers[owner])
        var rng=RandomNumberGenerator.new()
        rng.seed=hash("voucher:%s:%s:%s:%s:%s" % [p.shop_seed,p.stage,p.round_number,p.solo_boss,owner])
        if not pool.is_empty() and rng.randf()<CHANCE:
            p.voucher_offers[owner]={"id":pool[rng.randi_range(0,pool.size()-1)],"bought":false}
static func available(p,owner: int) -> bool:
    var item=p.voucher_offers[owner]
    return p.phase=="shop" and not item.is_empty() and DATA.has(item.get("id","")) and not item.get("bought",false) and item.id not in p.vouchers[owner]
static func buy(p,owner: int) -> bool:
    if (p.solo_boss and owner!=0) or not available(p,owner) or p.money[owner]<COST or p.shop_counts[owner]>=2:return false
    if not p.voucher_state.is_empty() or (owner==0 and (not p.pack_state.is_empty() or p.Upgrades.busy(p))):return false
    var id=p.voucher_offers[owner].id
    p.money[owner]-=COST;p.shop_counts[owner]+=1;p.voucher_offers[owner].bought=true
    if owner==0:
        p.sale_id=-1
        p.voucher_state={"id":id,"age":0.0,"redeemed":false,"reveal_age":0.0}
        p.purchase_target=-1;p.receipt={};p.purchase_age=99
        p.message="Open your royal voucher, then redeem its run-long bonus."
    else:p.vouchers[owner].append(id)
    p.save();return true
static func redeem(p,force: bool=false) -> bool:
    if p.voucher_state.is_empty() or p.voucher_state.get("redeemed",false):return false
    if not force and p.voucher_state.age<1.95:return false
    var id=p.voucher_state.id
    if id not in p.vouchers[0]:p.vouchers[0].append(id)
    p.voucher_state.redeemed=true;p.voucher_state.reveal_age=0.0
    p.preview_key="";p.message=DATA[id].bonus+" / FOR THE REST OF THIS RUN"
    p.queue_sound("BL_gold_seal",0,-9);p.queue_sound("BL_coin3",0.14,-11);p.save();return true
static func close(p) -> void:
    if p.voucher_state.is_empty() or not p.voucher_state.redeemed or p.voucher_state.reveal_age<0.7:return
    p.voucher_state={};p.save()
static func tick(p,g,delta: float) -> void:
    if p.voucher_state.is_empty():return
    var before=p.voucher_state.age;p.voucher_state.age+=delta
    if p.voucher_state.redeemed:p.voucher_state.reveal_age+=delta
    else:
        for cue in [{"at":0.3,"key":"BL_crumple1"},{"at":0.7,"key":"BL_crumple2"},{"at":1.0,"key":"BL_magic_crumple"},{"at":1.3,"key":"BL_foil1"}]:
            if before<cue.at and p.voucher_state.age>=cue.at:g.audio.play(cue.key,-16,1,true)
static func ai_value(p,owner: int) -> float:
    if not available(p,owner) or p.money[owner]<COST or p.shop_counts[owner]>=2:return -1.0
    # Public, owner-specific utility: no player purchases or hidden hands.
    var id=p.voucher_offers[owner].id
    var value={"hand":1.8,"discard":1.35,"play":2.0}[id]
    if id=="hand" and p.levels[owner][5]>1:value+=0.4
    if id=="play" and p.jokers[owner].size()>=3:value+=0.5
    return value
