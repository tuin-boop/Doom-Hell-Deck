extends RefCounted
## Deterministic public-deck scenarios. Never reads either hand or draw pile.
const R=preload("res://scripts/poker_rules.gd")
const S=preload("res://scripts/poker_scoring.gd")
static func hand(kind: int,turn: int,suit: int,five: bool) -> Array:
    var group=[3,7,12,9][turn%4];var other=[8,4,5,13][turn%4]
    var start=[2,4,7,10][turn%4]
    var ranks=[[14,10,12,7][turn%4]]
    match kind:
        1:ranks=[group,group]
        2:ranks=[group,group,other,other]
        3:ranks=[group,group,group]
        4,8:ranks=[start,start+1,start+2,start+3,start+4]
        5:ranks=[2,5,8,11,14]
        6:ranks=[group,group,group,other,other]
        7:ranks=[group,group,group,group]
    var cards=[]
    for i in ranks.size():cards.append(R.card(ranks[i],suit if kind in [5,8] else (suit+i)%4,i))
    if five:
        for rank in [2,6,10,14]:
            if cards.size()>=5:break
            if not ranks.has(rank):cards.append(R.card(rank,(suit+cards.size())%4,cards.size()))
    return cards

static func value(p,owner: int,row: Array,editions: Dictionary,progress: Dictionary,boosts: Dictionary,money: int,build: Dictionary) -> float:
    if not build.has("projections"):build.projections={}
    # Only the Accountant converts held gold into score. Reuse projections for
    # other rows when a sale changes the wallet but not their scoring inputs.
    var key=str([row,editions,progress,boosts,money if 352 in row else 0])
    if build.projections.has(key):return build.projections[key]
    var total=0.0;var weights=0.0
    var boss=p.boss();var urgent=p.solo_boss
    var limit=p.play_limit(owner)
    for kind in 9:
        var weight=float(build.hands[kind]);weights+=weight
        var growth=progress.duplicate();growth.erase(347);growth.erase(349)
        var used=[];var last=-1;var score=0.0
        # Boss preparation values the current round play limit. Duels allow a small future benefit.
        for turn in (limit if urgent else limit*2):
            if turn==limit:growth.erase(347);growth.erase(349);used.clear();last=-1
            var actual=(kind+turn)%9 if boss.get("kind","")=="repeat" else kind
            var cards=hand(actual,turn,(kind+turn)%4,boss.get("kind","")=="five")
            var kept=[]
            for i in maxi(0,p.hand_limit(owner)-cards.size()):kept.append(R.card(2+i%9,(i+turn)%4,100+i))
            var context={"jokers":row,"editions":editions,"progress":growth,"joker_boosts":boosts,"levels":p.levels[owner],"boss":boss,"used":used,"last_kind":last,"play_limit":limit,"round_play":turn%limit+1,"total_play":p.total_plays[owner]+turn+1,"discarded":1,"discards_left":maxi(0,p.discard_limit(owner)-1-turn%limit),"money":money,"behind":true}
            var result=S.score(cards,kept,context,null,false)
            score+=float(result.score)*(1.0 if turn<limit else 0.25)
            for id in result.updates:growth[id]=result.updates[id]
            if result.score>0:used.append(result.kind);last=result.kind
        total+=score*weight
    var result=total/maxf(0.01,weights)
    build.projections[key]=result
    return result
