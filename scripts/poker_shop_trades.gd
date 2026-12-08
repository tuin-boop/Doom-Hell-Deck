extends RefCounted
const Planner=preload("res://scripts/poker_shop_ai.gd")
const Forecast=preload("res://scripts/poker_build_projection.gd")
const Sales=preload("res://scripts/poker_joker_sales.gd")
const MIN_GAIN=0.05
const CANDIDATES_PER_OFFER=6
static func allowed(p,owner: int) -> bool:
    return owner in [0,1] and p.alive and p.phase=="shop" and not p.paused and not p.help_open and not p.confirm_new and not (owner==1 and p.solo_boss) and p.shop_counts[owner]<2 and p.pack_state.is_empty() and p.voucher_state.is_empty() and not p.Upgrades.busy(p)
static func key(p,owner: int,slot: int) -> String:
    return str([p.phase,p.stage,p.round_number,p.solo_boss,p.jokers[owner],p.editions[owner],p.progress[owner],p.joker_boosts[owner],p.money[owner],p.bought[owner],p.shop_counts[owner],p.offers[owner][slot],p.levels[owner],p.decks[owner],p.vouchers[owner],p.boss()]).sha256_text()
static func candidates(p,owner: int,item: Dictionary,build: Dictionary) -> Array:
    var result=[];var row=p.jokers[owner];var need=int(item.cost)-p.money[owner]
    for first in row.size():
        for second in range(first,row.size()):
            var ids=[row[first]] if second==first else [row[first],row[second]]
            var funds=0;var loss=0.0;var biggest=0
            for id in ids:
                var price=Sales.price(p,id,owner);funds+=price;biggest=maxi(biggest,price)
                loss+=Planner.joker_value(p,owner,id,p.editions[owner].get(id,0),build)
            if funds<need or (ids.size()==2 and biggest>=need):continue
            result.append({"sell":ids,"proceeds":funds,"loss":loss})
    result.sort_custom(func(a,b):return a.loss<b.loss if not is_equal_approx(a.loss,b.loss) else str(a.sell)<str(b.sell))
    return result.slice(0,CANDIDATES_PER_OFFER)
static func next_trade(p,owner: int,build: Dictionary={}) -> Dictionary:
    if not allowed(p,owner) or p.jokers[owner].is_empty():return {}
    var b=Planner.profile(p,owner) if build.is_empty() else build
    var best={};var before=-1.0
    for slot in p.offers[owner].size():
        if slot in p.bought[owner]:continue
        var item=p.offers[owner][slot]
        # Sell only towards a visible specific Joker. A sealed pack's contents
        # and either player's live hand/pile never enter this decision.
        if item.get("type","")!="joker" or item.id not in p.Jokers.IDS or int(item.get("cost",0))<=0 or item.id in p.jokers[owner]:continue
        if p.jokers[owner].size()<5 and p.money[owner]>=item.cost:continue
        var options=candidates(p,owner,item,b)
        if options.is_empty():continue
        if before<0:before=Forecast.value(p,owner,Planner.ordered(p.jokers[owner],p.editions[owner]),p.editions[owner],p.progress[owner],p.joker_boosts[owner],p.money[owner],b)
        for option in options:
            var row=p.jokers[owner].duplicate()
            var insertion=row.find(option.sell[0])
            for id in option.sell:row.erase(id)
            row.insert(mini(insertion,row.size()),item.id)
            var editions=p.editions[owner].duplicate();var growth=p.progress[owner].duplicate();var stamps=p.joker_boosts[owner].duplicate()
            for id in option.sell+[item.id]:editions.erase(id);growth.erase(id);stamps.erase(id)
            editions[item.id]=item.get("edition",0)
            var money=p.money[owner]+option.proceeds-int(item.cost)
            var after=Forecast.value(p,owner,Planner.ordered(row,editions),editions,growth,stamps,money,b)
            var gain=(after-before)/maxf(1,before)
            if gain<MIN_GAIN:continue
            var value=(gain-0.03)*20/maxi(1,int(item.cost)-option.proceeds)
            if best.is_empty() or value>best.value:
                best={"slot":slot,"sell":option.sell.duplicate(),"proceeds":option.proceeds,"cost":int(item.cost),"before":before,"after":after,"gain":gain,"value":value,"key":key(p,owner,slot)}
    return best
static func execute(p,owner: int,plan: Dictionary) -> bool:
    if not allowed(p,owner) or plan.is_empty():return false
    var slot=int(plan.get("slot",-1));var ids=plan.get("sell",[])
    if slot<0 or slot>=p.offers[owner].size() or slot in p.bought[owner] or not ids is Array or ids.size() not in [1,2]:return false
    if plan.get("key","")!=key(p,owner,slot):return false
    var item=p.offers[owner][slot]
    if item.get("type","")!="joker" or item.id not in p.Jokers.IDS or int(item.get("cost",0))<=0 or item.id in p.jokers[owner]:return false
    var seen={};var funds=0
    for id in ids:
        if id not in p.jokers[owner] or seen.has(id):return false
        seen[id]=true;funds+=Sales.price(p,id,owner)
    if p.money[owner]+funds<int(item.cost) or p.jokers[owner].size()-ids.size()+1>5:return false
    var old={"row":p.jokers[owner].duplicate(),"editions":p.editions[owner].duplicate(),"growth":p.progress[owner].duplicate(),"stamps":p.joker_boosts[owner].duplicate(),"money":p.money[owner]}
    for id in ids:
        p.jokers[owner].erase(id);p.editions[owner].erase(id);p.progress[owner].erase(id);p.joker_boosts[owner].erase(id)
    p.progress[owner].erase(item.id);p.joker_boosts[owner].erase(item.id)
    p.money[owner]+=funds
    if not p.grant_item(owner,item):
        p.jokers[owner]=old.row;p.editions[owner]=old.editions;p.progress[owner]=old.growth;p.joker_boosts[owner]=old.stamps;p.money[owner]=old.money
        return false
    var insertion=old.row.find(ids[0])
    p.jokers[owner].erase(item.id);p.jokers[owner].insert(mini(insertion,p.jokers[owner].size()),item.id)
    p.money[owner]-=int(item.cost);p.bought[owner].append(slot);p.shop_counts[owner]+=1
    p.record_purchase(owner,item,slot)
    if owner==0:p.sale_id=-1
    p.save();return true
