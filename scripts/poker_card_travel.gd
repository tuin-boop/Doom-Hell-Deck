extends RefCounted
## Presentation only: cards are committed once by PokerMode, never by flights.
const DEAL_TIME=0.34
const DEAL_GAP=0.055
const TOSS_TIME=0.42
const TOSS_GAP=0.055
var incoming={}
var outgoing=[]

func reset() -> void:
    incoming.clear();outgoing.clear()

func key(owner: int,uid: int) -> String:return str(owner)+":"+str(uid)
func is_incoming(owner: int,uid: int) -> bool:return incoming.has(key(owner,uid))
func busy() -> bool:return not incoming.is_empty() or not outgoing.is_empty()

func deal(owner: int,cards: Array,delay: float) -> void:
    for i in cards.size():
        var card=cards[i]
        incoming[key(owner,card.uid)]={"owner":owner,"card":card.duplicate(true),"age":-delay-i*DEAL_GAP}

func discard(p,owner: int,indices: Array) -> void:
    for slot in indices.size():
        var i=indices[slot]
        var box=p.hand_motion.rect(p,i) if owner==0 else p.View.rival_hand_rect(i)
        outgoing.append({"owner":owner,"card":p.hands[owner][i].duplicate(true),"box":box,"angle":p.hand_motion.angle(p,i) if owner==0 else 0.0,"slot":slot,"age":-slot*TOSS_GAP})

func tick(p,delta: float) -> void:
    for id in incoming.keys():
        var f=incoming[id]
        f.age+=delta
        var found=false
        for card in p.hands[f.owner]:
            if card.uid==f.card.uid:found=true;break
        if not found or f.age>=DEAL_TIME:incoming.erase(id)
    for i in range(outgoing.size()-1,-1,-1):
        outgoing[i].age+=delta
        if outgoing[i].age>=TOSS_TIME:outgoing.remove_at(i)

func visible_count(p,owner: int) -> int:
    var count=0
    for card in p.hands[owner]:
        if not is_incoming(owner,card.uid):count+=1
    return count

func pile_count(p,owner: int) -> int:
    var count=p.piles[owner].size()
    for f in incoming.values():
        if f.owner==owner and f.age<0:count+=1
    return count
