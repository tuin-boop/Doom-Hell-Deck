extends RefCounted
const Identity=preload("res://scripts/fantasy_opponents.gd")
const THEMES={
    "BALANCED":{"label":"ALL-ROUNDER","jokers":[0,347,351,7,21],"hands":[2,6]},
    "PAIRS":{"label":"PAIR SPECIALIST","jokers":[330,356,347,351,310],"hands":[1,2]},
    "STRAIGHTS":{"label":"STRAIGHT SPECIALIST","jokers":[5,0,347,351,310],"hands":[4,8]},
    "FULL_HOUSE":{"label":"FULL HOUSE SPECIALIST","jokers":[350,290,0,340,56],"hands":[6,7]},
    "DIAMONDS":{"label":"DIAMOND COLLECTOR","jokers":[4,335,351,25,310],"hands":[5,6],"suit":2},
    "SPADES":{"label":"SPADE HUNTER","jokers":[2,0,351,347,310],"hands":[5,6],"suit":0},
    "CLUBS":{"label":"CLUB ALLIANCE","jokers":[295,351,0,25,345],"hands":[5,6],"suit":3},
    "LOW_RANKS":{"label":"SMALL-CARD TRICKSTER","jokers":[300,305,346,347,345],"hands":[1,6]},
    "FACES":{"label":"ROYAL COURT","jokers":[348,354,1,351,340],"hands":[6,3]}}
static func shuffle(values: Array,seed_value: int) -> Array:
    var result=values.duplicate();var rng=RandomNumberGenerator.new();rng.seed=seed_value
    for i in range(result.size()-1,0,-1):
        var j=rng.randi_range(0,i);var old=result[i];result[i]=result[j];result[j]=old
    return result
const GUEST_CHANCE=0.05
static func guest(seed_value: int,stage: int) -> Dictionary:
    var rng=RandomNumberGenerator.new();rng.seed=hash(str(seed_value)+":guest-rival:"+str(stage))
    if rng.randf()>=GUEST_CHANCE:return {}
    var index=rng.randi_range(0,Identity.GUEST_NAMES.size()-1)
    return {"name":Identity.GUEST_NAMES[index]+" THE DUELIST","id":20}
static func identity(seed_value: int,stage: int) -> Dictionary:
    var visitor=guest(seed_value,stage)
    if not visitor.is_empty():return visitor
    var race=Identity.RACES[(maxi(1,stage)-1)%3]
    var names=shuffle(Identity.NAMES[race],hash(str(seed_value)+":rival-names:"+race))
    var index=int((maxi(1,stage)-1)/3)%names.size()
    return {"name":names[index]+" THE "+race,"id":Identity.ART_IDS[Identity.RACES.find(race)]}
static func theme(seed_value: int,stage: int) -> String:
    var styles=shuffle(THEMES.keys(),hash(str(seed_value)+":rival-styles"))
    return styles[(maxi(1,stage)-1)%styles.size()]
static func rank_name(stage: int) -> String:
    return "ROOKIE" if stage==1 else "CHALLENGER" if stage==2 else "VETERAN" if stage==3 else "EXPERT" if stage==4 else "CHAMPION" if stage==5 else "MASTER"
static func level_cap(p) -> int:return (2 if p.stage==1 else 3 if p.stage==2 else p.stage+2) if p.rival_rules_version>=1 else 999999
static func discard_budget(p) -> int:return mini(p.discard_limit(1),p.stage+1) if p.rival_rules_version>=1 else p.discard_limit(1)
static func spawn(p) -> void:
    var who=identity(p.shop_seed,p.stage);p.opponent=who.name;p.avatar=who.id
    p.rival_rules_version=1;p.rival_style=theme(p.shop_seed,p.stage);p.rival_stage=p.stage
    var style=THEMES[p.rival_style];var count=0 if p.stage==1 else mini(5,p.stage)
    p.jokers[1]=style.jokers.slice(0,count);p.editions[1]={};p.progress[1]={};p.joker_boosts[1]={}
    # Stage-entry training is fixed, visible and independent of the human build.
    if p.stage>=2 and count>0:p.editions[1][p.jokers[1][0]]=1
    if p.stage>=4 and count>1:p.editions[1][p.jokers[1][1]]=2
    if p.stage>=5 and count>2:p.editions[1][p.jokers[1][2]]=3
    var stamps=0 if p.stage<3 else mini(3,int((p.stage-1)/2))
    for id in p.jokers[1]:
        if stamps>0:p.joker_boosts[1][id]=stamps
        if p.stage>=3 and id==1:p.progress[1][id]=minf(2.5,1.0+0.12*(p.stage-1))
        if p.stage>=3 and id==5:p.progress[1][id]=mini(8,p.stage-1)
    p.money[1]=6 if p.stage==1 else mini(26,6+2*p.stage)
    p.levels[1]=[]
    for kind in p.Rules.NAMES.size():p.levels[1].append(1+int((p.stage-1)*0.6))
    p.levels[1][style.hands[0]]=1 if p.stage==1 else 2 if p.stage==2 else p.stage+2
    p.levels[1][style.hands[1]]=maxi(1,p.stage)
    p.decks[1]=p.Rules.deck();p.piles[1]=[];p.hands[1]=[];p.vouchers[1]=[];p.voucher_offers[1]={}
    p.scores[1]=0;p.plays[1]=0;p.discards[1]=p.discard_limit(1);p.used[1]=[];p.last_kind[1]=-1
    p.total_plays[1]=0;p.discarded_since[1]=0;p.recent_hand_scores[1]=[]
static func label(p) -> String:
    return THEMES[p.rival_style].label if THEMES.has(p.rival_style) else "RIVAL"
