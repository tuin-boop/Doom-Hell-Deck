extends RefCounted
const MAX_STAMPS=3
const JOKER_MULT=2
const CARD_MULT=4
const STAMPS=[preload("res://assets/stamps/bronze.png"),preload("res://assets/stamps/silver.png"),preload("res://assets/stamps/gold.png")]
const TIER_NAMES=["BRONZE","SILVER","GOLD"]
static func card(p,owner: int,uid: int) -> Dictionary:
    for c in p.decks[owner]:
        if c.uid==uid:return c
    return {}
static func candidates(p,owner: int) -> Array:
    var result=[]
    for id in p.jokers[owner]:
        if p.joker_boosts[owner].get(id,0)<MAX_STAMPS:result.append({"type":"joker_upgrade","id":id,"cost":0})
    for c in p.decks[owner]:
        if c.get("stamp_level",0)<MAX_STAMPS:result.append({"type":"card_upgrade","uid":c.uid,"card":c.duplicate(true),"cost":0})
    return result
static func random_choices(p,owner: int,rng: RandomNumberGenerator) -> Array:
    var pool=candidates(p,owner);var result=[]
    # Give owned Jokers and cards equal chances, rather than drowning the
    # Joker rewards among 52 cards. Contents are fixed when the shop is made.
    for pick in 2:
        if pool.is_empty():break
        var matching=[];var want_joker=rng.randf()<0.5
        for i in pool.size():
            if (pool[i].type=="joker_upgrade")==want_joker:matching.append(i)
        var index=matching[rng.randi_range(0,matching.size()-1)] if not matching.is_empty() else rng.randi_range(0,pool.size()-1)
        result.append(pool[index]);pool.remove_at(index)
    return result
static func usable(p,owner: int,item: Dictionary) -> bool:
    if item.type=="joker_upgrade":return item.id in p.jokers[owner] and p.joker_boosts[owner].get(item.id,0)<MAX_STAMPS
    var target=card(p,owner,item.uid)
    return not target.is_empty() and target.get("stamp_level",0)<MAX_STAMPS
static func grant(p,owner: int,item: Dictionary) -> bool:
    if not usable(p,owner,item):return false
    if item.type=="joker_upgrade":p.joker_boosts[owner][item.id]=p.joker_boosts[owner].get(item.id,0)+1
    else:
        var level=card(p,owner,item.uid).get("stamp_level",0)+1
        for group in [p.decks[owner],p.piles[owner],p.hands[owner]]:
            for c in group:
                if c.uid==item.uid:c.stamp_level=level
    return true
static func title(p,item: Dictionary) -> String:
    return p.Jokers.title(item.id) if item.type=="joker_upgrade" else p.Rules.rank_name(item.card.rank)+" OF "+p.Rules.SUITS[item.card.suit]
static func detail(item: Dictionary) -> String:
    return "+2 Mult whenever this Joker triggers. Lasts for this run." if item.type=="joker_upgrade" else "+4 Mult when this card scores, including retriggers. Lasts for this run."
static func busy(p) -> bool:
    return p.purchase_age<2.1 and p.receipt.get("item",{}).get("type","") in ["joker_upgrade","card_upgrade"]
static func seal(g,center: Vector2,size: float,scale: float=1.0,angle: float=-0.18,opacity: float=1.0,tier: int=0) -> void:
    g.draw_set_transform(center,angle,Vector2.ONE*scale)
    g.draw_texture_rect(g.card_finish.smooth_print(STAMPS[clampi(tier,0,2)]),Rect2(-Vector2.ONE*size/2,Vector2.ONE*size),false,Color(1,1,1,opacity))
    g.draw_set_transform(Vector2.ZERO)
static func mark(g,box: Rect2,level: int,pose: Transform2D=Transform2D.IDENTITY,opacity: float=1.0) -> void:
    if level<=0:return
    var size=box.size.x*0.23
    for i in mini(level,MAX_STAMPS):
        var behind=mini(level,MAX_STAMPS)-1-i
        var center=box.position+box.size*Vector2(0.80-behind*0.09,0.79-behind*0.035)
        g.draw_set_transform_matrix(pose*Transform2D([-0.18,0.16,-0.30][i],center))
        g.draw_texture_rect(g.card_finish.smooth_print(STAMPS[i]),Rect2(-Vector2.ONE*size/2,Vector2.ONE*size),false,Color(1,1,1,opacity))
    g.draw_set_transform(Vector2.ZERO)
static func draw_choice(g,p,item: Dictionary,box: Rect2) -> void:
    var v=p.View
    v.centered(g,box.position+Vector2(150,36),"JOKER / +2 MULT" if item.type=="joker_upgrade" else "CARD / +4 MULT",25,v.GOLD,270)
    var before=p.joker_boosts[0].get(item.id,0) if item.type=="joker_upgrade" else card(p,0,item.uid).get("stamp_level",0)
    v.centered(g,box.position+Vector2(150,54),TIER_NAMES[clampi(before,0,2)]+" STAMP",14,v.CYAN,270)
    var art=Rect2(box.position+Vector2(85,55),Vector2(130,178))
    if item.type=="joker_upgrade":v.joker(g,p,item.id,art,-1,-1,p.editions[0].get(item.id,0))
    else:v.card(g,item.card,art,false,false,false,false)
    v.centered(g,box.position+Vector2(150,269),title(p,item),23,v.GOLD,280)
    v.blurb(g,detail(item),box.position+Vector2(18,294),264,17,v.INK,3)
static func draw(g,p) -> void:
    if not busy(p):return
    var v=p.View;var age=p.purchase_age;var item=p.receipt.item
    var level=p.joker_boosts[0].get(item.id,0) if item.type=="joker_upgrade" else card(p,0,item.uid).get("stamp_level",0)
    var t=clampf((age-1.45)/0.6,0,1)
    var box=Rect2(750,300,210,290)
    if item.type=="joker_upgrade":box=Rect2(box.position.lerp(v.owned_joker_rect(p,0,p.jokers[0].find(item.id)).position,smoothstep(0,1,t)),box.size.lerp(v.owned_joker_rect(p,0,p.jokers[0].find(item.id)).size,smoothstep(0,1,t)))
    g.ui_help.reset();g.draw_rect(Rect2(300,238,1110,630),Color(0.015,0.025,0.03,0.92*(1-t)))
    if t<0.7:
        v.centered(g,Vector2(855,275),TIER_NAMES[clampi(level-1,0,2)]+" STAMP!",42,v.GOLD,900)
        v.centered(g,Vector2(855,660),detail(item)+" Total: +%d Mult." % (level*(2 if item.type=="joker_upgrade" else 4)),22,v.CYAN,950)
    if item.type=="joker_upgrade":v.joker(g,p,item.id,box,-1,-1,p.editions[0].get(item.id,0),false)
    else:
        var target=card(p,0,item.uid)
        v.card(g,target,box,false,false,false,false,0.0,1.0,false)
    if item.type=="joker_upgrade":box=v.joker_stamp_bounds(item.id,v.joker_bounds(box))
    if level>1:mark(g,Rect2(box.position-box.size*Vector2(0.09,0.035),box.size),level-1)
    if age>=0.18:
        var impact=clampf((age-0.18)/0.20,0,1)
        var scale=lerpf(3.2,1.0,1-pow(1-impact,3))+(sin((age-0.38)*26)*exp(-maxf(0,age-0.38)*12)*0.10 if age>0.38 else 0)
        seal(g,box.position+box.size*Vector2(0.80,0.79),box.size.x*0.23,scale,[-0.18,0.16,-0.30][clampi(level-1,0,2)],impact,level-1)
