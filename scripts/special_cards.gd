extends RefCounted
# Unique integer tokens preserve purchased copies across sorting, saves and shared-table plays.
const OFFSET := 16777216
const NAMES := ["BLAZING","GILDED","AMETHYST","CHARGED","MARCHING","PACKBOUND","VERSATILE","PRISMATIC","ECHOING","GROWING","PATIENT","CLUTCH","UNDERDOG","OPENING","FINISHER","SCHOLAR","SCAVENGER","MERCHANT","PICKPOCKET","SABOTEUR","GUARDIAN","PURIFYING","VAMPIRIC","VOLATILE","HAUNTED","BOUNTY","LINKED","REFORGED","WILD SPARK"]
const COLORS := ["ff813f","ffd563","c68aff","76ddff","ad9aff","99df72","69e6c1","e6a5ff","b1e5ef","7fe6a0","edd69e","ff686d","ff9eb7","ffef9d","f6ba79","78bfff","8ae5c2","efcf69","ad92e5","e881a7","83d8f1","fff4cf","ee7892","ffb24e","a9a1ec","ecb36c","8ddacc","b7c9dd","e9b4ff"]
const TIERS := ["STANDARD","RARE","LEGENDARY"]
const JINXED := 29
var personal := false
var decks: Array = [[],[]]
var growth: Array = [{},{}]
var runtime: Dictionary = {"held":[{},{}],"merchant":[{},{}],"guard_used":[false,false],"guard_armed":[false,false],"plays":[0,0],"settled":false}
var shop: Dictionary = {}
var serial := 0
var shop_age := 0.0
static func is_card(id: int) -> bool: return id>=OFFSET
static func base(id: int) -> int: return (id-OFFSET)%32 if is_card(id) else id
static func kind(id: int) -> int: return int((id-OFFSET)/32)%32 if is_card(id) else -1
static func tier(id: int) -> int: return int((id-OFFSET)/1024)%4 if is_card(id) else 0
static func token(monster: int,effect: int,strength: int,number: int) -> int:
 return OFFSET+number*4096+strength*1024+effect*32+monster
static func label(id: int) -> String:
 return "JINXED" if kind(id)==JINXED else NAMES[kind(id)] if is_card(id) else ""
static func tint(id: int) -> Color: return Color("ed6a84") if kind(id)==JINXED else Color(COLORS[kind(id)])
static func amount(id: int,value: int) -> int: return value+tier(id)*2
func reset(m) -> void:
 decks=[[],[]]
 for monster in m.POOL:
  for copy in 4: decks[0].append(monster)
 decks[0].append(m.JOKER)
 decks[1]=decks[0].duplicate()
 personal=m.run.enabled
 growth=[{},{}]
 serial=0
 shop={}
 reset_round()
func reset_round() -> void:
 runtime={"held":[{},{}],"merchant":[{},{}],"guard_used":[false,false],"guard_armed":[false,false],"plays":[0,0],"settled":false}
func snapshot() -> Dictionary:
 return {"decks":decks,"growth":growth,"personal":personal,"runtime":runtime,"shop":shop,"serial":serial}.duplicate(true)
func restore(data: Dictionary) -> void:
 for key in ["decks","growth","personal","runtime","shop","serial"]:
  if data.has(key): set(key,data[key])
 shop_age=1.0
func make(monster: int,effect: int,strength:=0) -> int:
 serial+=1
 return token(monster,effect,strength,serial)
func prepare(m) -> void:
 if decks[0].is_empty(): reset(m)
 personal=m.run.enabled
 reset_round()
 m.cpu_stock=[]
 if personal:
  m.stock=decks[0].duplicate()
  m.cpu_stock=decks[1].duplicate()
 else:
  m.stock=decks[0].duplicate()
 for owner in (2 if personal else 1):
  var pile: Array=m.draw_pile(owner)
  if m.run.enabled and m.run.stage>=2: m.Traits.seed_deck(pile,m.random)
  for i in range(pile.size()-1,0,-1):
   var j: int=m.random.randi_range(0,i)
   var tmp: int=pile[i]
   pile[i]=pile[j]
   pile[j]=tmp
func dealt(m,owner: int,id: int) -> void:
 if is_card(id): runtime.held[owner][id]=m.turns[owner]
static func ordinary(id: int) -> bool: return id>=0 and id<32768
func description(m,id: int) -> String:
 var n: int=amount(id,4)
 var text: String=""
 match kind(id):
  0: text="+%d points when played." % n
  1: text="+%d on a new combo; no bonus on extensions." % amount(id,6)
  2: text="+%d in a Named Team." % amount(id,8)
  3: text="+%d in a Type Combo." % amount(id,6)
  4: text="+%d in a March." % amount(id,6)
  5: text="+%d for each OTHER copy of this monster played in the same action." % amount(id,3)
  6: text="For a Flush, can use its printed damage type or the next type in Fire > Energy > Rocket > Bullet > Melee > Fire."
  7: text="Can match any damage type for a Flush. Its monster and rank stay the same."
  8: text="Copies the highest OTHER flat special-card bonus in this play, up to %d. Cannot copy Echoing, chance or utility effects." % amount(id,8)
  9: text="Gains +1 permanent bonus each time this copy is played, up to +%d. Its new bonus applies immediately. Separate progress for each owner." % amount(id,8)
  10: text="+2 per own turn held, up to +%d. Resets when drawn again." % amount(id,8)
  11: text="+%d on your final turn." % amount(id,10)
  12: text="+%d while behind in round score before this play." % amount(id,8)
  13: text="+%d on your first scoring play of the round." % amount(id,6)
  14: text="+%d if you play your whole hand." % amount(id,8)
  15: text="Draw one card after playing. Keeps the normal turn cost. Extra draws stop at 12 cards in hand."
  16: text="After playing, recover one random ordinary card from the public discard pile. Maximum hand size 12."
  17: text="Earn 1 regular Joker-shop credit when this copy is played, once per round. Not stage-shop Supply."
  18: text="After playing, swap one random ordinary card remaining in your hand with one in your opponent's. Temporary this round. Guardian blocks it. Special cards are never swapped."
  19: text="After playing, jinx one random ordinary opposing card: -%d when it is next played this round. Guardian blocks it; Purifying cancels the loss." % n
  20: text="Blocks one opposing swap or sabotage per round while held, or after being played. One shared shield use per player per round."
  21: text="Cancels Cursed, Leech-marked and Jinxed penalties on all cards in this play."
  22: text="+%d points and drain up to %d from the opponent's positive round score." % [amount(id,3),amount(id,3)]
  23: text="Gain +%d, but also give your opponent +%d." % [amount(id,12),amount(id,4)]
  24: text="+%d when played. If left in hand at round end, lose 3 points before boss penalties and the winner are calculated." % amount(id,10)
  25: text="+%d when played with %s." % [amount(id,10),m.card_data(bounty(m,id)).name]
  26: text="+%d when another Linked card is played in the same action." % amount(id,8)
  27: text="Printed rank is permanently increased by 1. Still counts as the same monster for Sets and Named Teams."
  28: text="Random +%d, +%d or +%d, each with a 1-in-3 chance. Checks and God hints show the average; the roll happens only when played." % [amount(id,2),amount(id,4),amount(id,8)]
  JINXED: text="-%d when played this round. Purifying in the same play cancels it. Cannot be discarded." % n
 if kind(id) in [6,7,15,16,17,18,19,20,21,27] and tier(id)>0: text+=" Also +%d when played." % (tier(id)*2)
 return text
func bounty(m,id: int) -> int: return m.POOL[int((id-OFFSET)/4096)%m.POOL.size()]
func score(m,owner: int,ids: Array,combo: Dictionary,extension: bool,roll:=false) -> Dictionary:
 var bonus:=0
 var rival:=0
 var utility:=0.0
 var notes: Array[String]=[]
 var flat: Array=[]
 var cleanse: bool=ids.any(func(id): return kind(id)==21)
 for id in ids:
  var add:=0
  var k:=kind(id)
  match k:
   0: add=amount(id,4)
   1: add=amount(id,6) if not extension else 0
   2: add=amount(id,8) if combo.kind=="team" else 0
   3: add=amount(id,6) if combo.kind=="type" else 0
   4: add=amount(id,6) if combo.kind=="run" else 0
   5:
    for other in ids:
     if other!=id and m.Traits.base(other)==base(id): add+=amount(id,3)
   9: add=mini(amount(id,8),int(growth[owner].get(id,0))+1)
   10: add=mini(amount(id,8),maxi(0,m.turns[owner]-int(runtime.held[owner].get(id,m.turns[owner])))*2)
   11: add=amount(id,10) if m.turns[owner]==9 else 0
   12: add=amount(id,8) if m.round_scores[owner]<m.round_scores[1-owner] else 0
   13: add=amount(id,6) if runtime.plays[owner]==0 else 0
   14: add=amount(id,8) if ids.size()==m.hands[owner].size() else 0
   15:
    if m.draw_pile(owner).size()>0 and m.hands[owner].size()-ids.size()<12: utility+=5
    notes.append("Scholar: draw after playing")
   16:
    if m.discarded.any(ordinary) and m.hands[owner].size()-ids.size()<12: utility+=4
    notes.append("Scavenger: recover an ordinary discard")
   17:
    if not runtime.merchant[owner].has(id): utility+=3
    notes.append("Merchant: one shop credit per round")
   18:
    if m.hands[1-owner].size()>0 and m.hands[owner].size()>ids.size(): utility+=1
    notes.append("Pickpocket: random ordinary-card swap; Guardian may block")
   19:
    if m.hands[1-owner].size()>0: utility+=amount(id,4)*0.5
    notes.append("Saboteur: random opposing ordinary card; Guardian may block")
   20:
    if not runtime.guard_used[owner]: utility+=2
    notes.append("Guardian: shields against one swap or sabotage")
   21:
    if cleanse: notes.append("Purifying: negative effects in this play are cancelled")
   22:
    add=amount(id,3)
    var drain:=mini(maxi(0,m.round_scores[1-owner]+rival),amount(id,3))
    rival-=drain
    notes.append("Vampiric: drains %d opponent points" % drain)
   23:
    add=amount(id,12)
    rival+=amount(id,4)
   24:
    add=amount(id,10)
    utility+=3 # Avoid the known penalty for leaving this card unplayed.
   25:
    if ids.any(func(other): return m.Traits.base(other)==bounty(m,id) and other!=id): add=amount(id,10)
   26:
    if ids.filter(func(other): return kind(other)==26).size()>=2: add=amount(id,8)
   28:
    add=amount(id,[2,4,8][m.random.randi_range(0,2)]) if roll else roundi(14.0/3.0)+tier(id)*2
    notes.append("Wild Spark: average shown; random bonus on commit")
   JINXED: add=0 if cleanse else -amount(id,4)
  if k in [6,7,15,16,17,18,19,20,21,27]: add+=tier(id)*2
  if k not in [8,28,JINXED]: flat.append(maxi(0,add))
  bonus+=add
 for id in ids:
  if kind(id)==8: bonus+=mini(amount(id,8),flat.max() if not flat.is_empty() else 0)
 return {"bonus":bonus,"rival":rival,"utility":utility,"notes":notes,"cleanse":cleanse}
func blocked(m,owner: int) -> bool:
 if runtime.guard_used[owner]: return false
 if runtime.guard_armed[owner] or m.hands[owner].any(func(id): return kind(id)==20):
  runtime.guard_used[owner]=true
  m.cue("BL_cancel",0,-15)
  return true
 return false
func add_hand(m,owner: int,id: int) -> void:
 m.ExtraPowers.sync(m,owner)
 m.hands[owner].append(id)
 m.overcharge_cards[owner].append(false)
 dealt(m,owner,id)
 m.draw_flights.append({"owner":owner,"slot":m.hands[owner].size()-1,"id":id,"age":-0.12})
 m.cue("BL_card1" if m.audio_random.randi_range(0,1)==0 else "BL_card3",0.7,0)
func commit(m,owner: int,ids: Array) -> void:
 runtime.plays[owner]+=1
 for id in ids:
  match kind(id):
   9: growth[owner][id]=mini(amount(id,8),int(growth[owner].get(id,0))+1)
   15:
    if not m.draw_pile(owner).is_empty() and m.hands[owner].size()<12: add_hand(m,owner,m.draw_pile(owner).pop_back())
   16:
    var options: Array=[]
    for i in m.discarded.size():
     if ordinary(m.discarded[i]): options.append(i)
    if not options.is_empty() and m.hands[owner].size()<12: add_hand(m,owner,m.discarded.pop_at(options[m.random.randi_range(0,options.size()-1)]))
   17:
    if not runtime.merchant[owner].has(id):
     runtime.merchant[owner][id]=true
     m.progression.credits[owner]+=1
   18:
    var own: Array=[]
    var other: Array=[]
    for i in m.hands[owner].size():
     if ordinary(m.hands[owner][i]): own.append(i)
    for i in m.hands[1-owner].size():
     if ordinary(m.hands[1-owner][i]): other.append(i)
    if not own.is_empty() and not other.is_empty() and not blocked(m,1-owner):
     var a: int=own[m.random.randi_range(0,own.size()-1)]
     var b: int=other[m.random.randi_range(0,other.size()-1)]
     var temp: int=m.hands[owner][a]
     m.hands[owner][a]=m.hands[1-owner][b]
     m.hands[1-owner][b]=temp
     m.ExtraPowers.sync(m,owner)
     m.ExtraPowers.sync(m,1-owner)
     m.overcharge_cards[owner][a]=false
     m.overcharge_cards[1-owner][b]=false
     m.cue("BL_cardSlide1",0,-8)
     m.message+=" Pickpocket swapped two ordinary cards."
   19:
    var choices: Array=[]
    for i in m.hands[1-owner].size():
     if ordinary(m.hands[1-owner][i]): choices.append(i)
    if not choices.is_empty() and not blocked(m,1-owner):
     var slot: int=choices[m.random.randi_range(0,choices.size()-1)]
     m.hands[1-owner][slot]=make(m.hands[1-owner][slot],JINXED,tier(id))
     m.message+=" Saboteur jinxed an ordinary card."
     m.cue("BL_card3",0,-8)
   20: runtime.guard_armed[owner]=true
 m.hint_signature=""
func settle(m) -> void:
 if runtime.get("settled",false): return
 runtime.settled=true
 runtime.haunted_losses=[0,0]
 for owner in 2:
  var loss: int=m.hands[owner].filter(func(id): return kind(id)==24).size()*3
  runtime.haunted_losses[owner]=loss
  m.round_scores[owner]-=loss
  m.scores[owner]-=loss
func active() -> bool: return shop.get("active",false)
func open_shop(m) -> void:
 m.cancel_drag()
 m.support.player_drawer_open=false
 m.power_panel=false
 shop={"active":true,"stage":m.run.stage,"offers":[],"bought":[[],[]],"supply":[12,12]}
 shop_age=0
 var effects: Array=range(NAMES.size())
 for i in 6:
  var effect: int=effects.pop_at(m.random.randi_range(0,effects.size()-1))
  var strength: int=m.random.randi_range(0,2)
  var monster: int=m.POOL[m.random.randi_range(0,m.POOL.size()-1)]
  shop.offers.append(make(monster,effect,strength))
 auto_buy(m,1)
func auto_buy(m,owner: int) -> void:
 if not active(): return
 # Enumerate all affordable pairs rather than greedily spending on one card.
 var best: Array=[]
 var best_value: float=-INF
 for first in shop.offers.size():
  for second in range(first,shop.offers.size()):
   var selection: Array=[first] if first==second else [first,second]
   if selection.size()>2-shop.bought[owner].size() or selection.any(func(i): return shop.bought[owner].has(i)): continue
   var cost:=0
   var value:=0.0
   for index in selection:
    var card: int=shop.offers[index]
    cost+=price(card)
    value+=buy_value(m,owner,card)*price(card)
   if cost>shop.supply[owner]: continue
   if selection.size()==2:
    if base(shop.offers[first])==base(shop.offers[second]): value+=1.5
    if kind(shop.offers[first])==8 or kind(shop.offers[second])==8: value+=1
   if value>best_value: best=selection; best_value=value
 for index in best: purchase(m,owner,index)
static func price(id: int) -> int: return 4+tier(id)*2
func buy_value(m,owner: int,id: int) -> float:
 var k:=kind(id)
 var family: String={1:"set",2:"team",3:"type",4:"run",5:"set",6:"type",7:"type",26:"pairs",27:"run"}.get(k,"")
 var value: float=4+tier(id)*2
 if family!="": value+=minf(12,m.upgrades[owner].get(family,0))*1.5+minf(30,m.family_plays[owner].get(family,0))*0.2
 var matching: int=decks[owner].filter(func(card): return m.Traits.base(card)==base(id)).size()
 value+=matching*0.3
 for joker in m.support.slots[owner]:
  var effect: int=m.support.effect_id(joker)
  if effect in [0,11,26] and m.card_data(id).type=="FIRE": value+=3
  if effect==5 and family=="run": value+=3
 if k in [15,16,21,22]: value+=2
 if k==26 and not decks[owner].any(func(card): return kind(card)==26): value-=3
 if k==23: value-=2
 if k==24: value-=1
 return value/float(price(id))
func purchase(m,owner: int,index: int) -> bool:
 if not active() or owner not in [0,1] or index<0 or index>=shop.offers.size() or shop.bought[owner].size()>=2 or shop.bought[owner].has(index): return false
 var id: int=shop.offers[index]
 var cost:=price(id)
 if shop.supply[owner]<cost: return false
 shop.supply[owner]-=cost
 shop.bought[owner].append(index)
 decks[owner].append(id)
 return true
func finish_shop(g,m) -> void:
 if not active(): return
 shop.active=false
 shop.completed_stage=m.run.stage
 m.run.continue_stage(g,m)
