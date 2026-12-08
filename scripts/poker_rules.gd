extends RefCounted
## Poker identities are independent of monster-combination identities.
const NAMES = ["HIGH CARD","PAIR","TWO PAIR","THREE OF A KIND","STRAIGHT","FLUSH","FULL HOUSE","FOUR OF A KIND","STRAIGHT FLUSH","FIVE OF A KIND","FLUSH HOUSE","FLUSH FIVE"]
const BASE_CHIPS = [5,10,20,30,30,35,40,60,100,120,140,160]
const BASE_MULT = [1,2,2,3,4,4,4,7,8,12,14,16]
# Stronger hands retain at least as much level growth as weaker hands.
const LEVEL_CHIPS = [10,15,20,20,30,30,35,40,50,60,70,80]
const LEVEL_MULT = [1,1,1,2,3,3,3,4,5,6,7,8]
const SUITS = ["SPADES","HEARTS","DIAMONDS","CLUBS"]
const SUIT_TYPES = ["BULLET","FIRE","ROCKET","MELEE"]
# One identity per rank across all suits, ordered from small creatures to titans.
# Ace remains high in Poker (and may still form the A–2–3–4–5 straight).
const RANK_MONSTERS = [4,0,10,7,2,14,15,18,20,6,8,9,21]
const BOSSES = [
    {"name":"THE GATEKEEPER","kind":"five","rule":"Play exactly five cards. Smaller plays score zero. Both players follow this rule."},
    {"name":"THE GRAVEKEEPER","kind":"suit","suit":0,"rule":"Spades are debuffed: they still form hands, but give no card chips or card effects."},
    {"name":"THE HEARTBREAKER","kind":"suit","suit":1,"rule":"Hearts are debuffed: they still form hands, but give no card chips or card effects."},
    {"name":"THE COLLECTOR","kind":"repeat","rule":"Each poker hand type can score only once for each player this round. Repeats score zero."},
    {"name":"THE OATHKEEPER","kind":"single","rule":"Your first scoring hand locks your hand type for this round. Other hand types score zero."},
    {"name":"THE TAXMAN","kind":"half","rule":"The hand's base Chips and base Mult are halved before cards and Jokers count."},
    {"name":"THE USURPER","kind":"faces","rule":"Jacks, Queens and Kings are debuffed. They still form hands, but their card chips and effects are disabled."},
    {"name":"THE JUGGLER","kind":"variety","rule":"Score at least two different hand types. Missing the goal costs 25% of your round total."},
    {"name":"THE GEMCUTTER","kind":"suit","suit":2,"rule":"Diamonds are debuffed: they still form hands, but give no card chips or card effects."},
    {"name":"THE BRIAR","kind":"suit","suit":3,"rule":"Clubs are debuffed: they still form hands, but give no card chips or card effects."}
]

static func rank_name(rank: int) -> String:
    return {11:"J",12:"Q",13:"K",14:"A"}.get(rank,str(rank))

static func card_chips(card: Dictionary) -> int:
    return 11 if card.rank==14 else mini(10,card.rank)

static func card(rank: int, suit: int, uid: int) -> Dictionary:
    return {"rank":rank,"suit":suit,"uid":uid,"monster":monster_for_rank(rank),"enhancement":""}

static func monster_for_rank(rank: int) -> int:
    return RANK_MONSTERS[clampi(rank,2,14)-2]

static func deck() -> Array:
    var result = []
    for suit in 4:
        for rank in range(2,15): result.append(card(rank,suit,result.size()))
    return result

static func evaluate(cards: Array) -> Dictionary:
    if cards.is_empty() or cards.size()>5: return {}
    var groups = {}
    var ranks = []
    var flush = cards.size()==5
    for i in cards.size():
        var c = cards[i]
        if int(c.get("rank",0))<2 or int(c.rank)>14 or int(c.get("suit",-1)) not in range(4): return {}
        if not groups.has(c.rank): groups[c.rank]=[]
        groups[c.rank].append(i)
        ranks.append(c.rank)
        if c.suit!=cards[0].suit: flush=false
    var unique = groups.keys()
    unique.sort()
    var straight = unique.size()==5 and (unique[4]-unique[0]==4 or unique==[2,3,4,5,14])
    var ordered = groups.keys()
    ordered.sort_custom(func(a,b): return groups[a].size()>groups[b].size() if groups[a].size()!=groups[b].size() else a>b)
    var first = groups[ordered[0]].size()
    var second = groups[ordered[1]].size() if ordered.size()>1 else 0
    var kind = 0
    var scoring = []
    if first==5: kind=11 if flush else 9
    elif first==3 and second==2: kind=10 if flush else 6
    elif straight and flush: kind=8
    elif first==4: kind=7
    elif flush: kind=5
    elif straight: kind=4
    elif first==3: kind=3
    elif first==2 and second==2: kind=2
    elif first==2: kind=1
    if kind in [4,5,6,8,9,10,11]: scoring=range(cards.size())
    elif kind==2: scoring=groups[ordered[0]].duplicate()+groups[ordered[1]].duplicate()
    elif kind in [1,3,7]: scoring=groups[ordered[0]].duplicate()
    else: scoring=[ranks.find(ranks.max())]
    scoring.sort()
    var name = "ROYAL FLUSH" if kind==8 and unique==[10,11,12,13,14] else NAMES[kind]
    return {"kind":kind,"name":name,"scoring":scoring,"chips":BASE_CHIPS[kind],"mult":BASE_MULT[kind]}

static func base_values(kind: int, level: int) -> Vector2:
    return Vector2(BASE_CHIPS[kind]+LEVEL_CHIPS[kind]*maxi(0,level-1),BASE_MULT[kind]+LEVEL_MULT[kind]*maxi(0,level-1))

static func debuffed(card_value: Dictionary, boss: Dictionary) -> bool:
    return (boss.get("kind","")=="suit" and card_value.suit==boss.suit) or (boss.get("kind","")=="faces" and card_value.rank in [11,12,13])

static func blocked(hand: Dictionary, count: int, boss: Dictionary, used: Array) -> String:
    match boss.get("kind",""):
        "five":
            if count!=5: return "The Gatekeeper needs exactly five cards. This play scores zero."
        "repeat":
            if hand.kind in used: return "The Collector already counted your "+NAMES[hand.kind].to_lower()+" this round. Play a different hand type."
        "single":
            if not used.is_empty() and hand.kind!=used[0]: return "The Oathkeeper allows only "+NAMES[used[0]].to_lower()+" this round. This hand scores zero."
    return ""

static func enhancement_text(kind: String) -> String:
    return {"chips":"FOIL / +30 card Chips","mult":"ENCHANTED / +4 Mult when scored","glass":"PRISM / ×1.5 Mult when scored","gold":"GOLD / earn $1 when scored","echo":"ECHO / this card scores twice","steel":"STEEL / ×1.25 Mult while held after a play"}.get(kind,"")
