extends SceneTree
const S = preload("res://scripts/special_cards.gd")
var checked:=0
func _initialize(): run.call_deferred()
func setup(m,owner: int,hand: Array) -> void:
 m.specials.reset_round()
 m.specials.personal=true
 m.hands=[[2,3,5],[2,3,5]]
 m.hands[owner]=hand.duplicate()
 m.stock=[4,5,6,8]
 m.cpu_stock=[17,18,19,21]
 m.discarded=[1,2]
 m.melds=[]
 m.overcharge_cards=[[],[]]
 m.overcharge_ready=[false,false]
 m.round_over=false
 m.finished=false
 m.side=owner
 m.turns=[3,3]
 m.round_scores=[80,100]
 m.scores=m.round_scores.duplicate()
 m.progression.active=false
 m.support.pending=false
 m.modifier=-1
 m.relic=-1
 m.passive_joker=[-1,-1]
 m.enhancements.clear()
 m.boss=-1
 m.selected.clear()
 m.draw_flights.clear()
 m.flights.clear()
 m.banner_age=99
 m.upgrades=[{},{}]
 m.support.slots=[[],[]]
 if not hand.is_empty(): m.specials.dealt(m,owner,hand[0])
func count_cards(m) -> int:
 var total: int=m.stock.size()+m.cpu_stock.size()+m.hands[0].size()+m.hands[1].size()+m.discarded.size()
 for combo in m.melds: total+=combo.ids.size()
 return total
func run() -> void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 AudioServer.set_bus_mute(0,true)
 var m=g.hell_meld
 m.profile.path="user://special-card-test-profile.cfg"
 m.profile.loaded=false
 m.run.path="user://special-card-test-run.cfg"
 m.start(g)
 assert(m.specials.decks[0]==m.specials.decks[1] and m.specials.decks[0].size()==69)
 assert(m.stock.size()==64 and m.cpu_stock.size()==64 and m.stock!=m.cpu_stock)
 assert("THIEF" not in S.NAMES and S.NAMES.size()==29)
 for owner in 2:
  for kind in S.NAMES.size():
   for tier in 3:
    var id: int=m.specials.make(0,kind,tier)
    assert(m.Traits.base(id)==0 and m.Traits.kind(id)==-1 and S.kind(id)==kind and S.tier(id)==tier)
    setup(m,owner,[id,0,2])
    var state: Dictionary=m.specials.snapshot()
    var rng: int=m.random.state
    var combo: Dictionary=m.evaluate(owner,[0,1],-1)
    assert(not combo.is_empty(),"Every special monster still forms its ordinary Set")
    assert(not m.specials.description(m,id).is_empty())
    for repeat in 3: assert(m.evaluate(owner,[0,1],-1)==combo)
    assert(m.random.state==rng and m.specials.snapshot()==state,"Previews never roll, buy, grow or mutate effects")
    var before:=count_cards(m)
    assert(m.play(owner,[0,1],-1))
    assert(count_cards(m)==before,"Special actions conserve physical cards")
    checked+=1
 # Exact flat score and actual private draw piles.
 var flame: int=m.specials.make(0,0)
 setup(m,0,[flame,0])
 assert(m.evaluate(0,[0,1]).gain==14)
 setup(m,1,[m.specials.make(0,15),0])
 assert(m.play(1,[0,1],-1))
 assert(m.hands[1]==[21] and m.cpu_stock==[17,18,19] and m.stock==[4,5,6,8])
 # Reforged rank applies to Marches, not monster identity.
 var reforged: int=m.specials.make(0,27)
 setup(m,0,[reforged,5,7])
 assert(m.card_data(reforged).cost==2)
 assert(m.evaluate(0,[0,1,2]).kind=="run")
 # Both flexible effects use the same complete Flush validation.
 for effect in [6,7]:
  setup(m,0,[m.specials.make(0,effect),5,19])
  assert(m.evaluate(0,[0,1,2]).kind=="type")
 # Shield blocks sabotage without deleting either player's cards.
 setup(m,0,[m.specials.make(0,19),0,2])
 var guardian: int=m.specials.make(5,20)
 m.hands[1]=[guardian,2,3]
 assert(m.play(0,[0,1],-1) and m.hands[1]==[guardian,2,3] and m.specials.runtime.guard_used[1])
 # Purifying suppresses old curses, Leech and new sabotage together.
 var purifier: int=m.specials.make(0,21)
 setup(m,0,[purifier,m.Traits.make_card(0,3,1),m.specials.make(0,S.JINXED)])
 var clean: Dictionary=m.evaluate(0,[0,1,2])
 assert(clean.curse_loss==0 and clean.special_bonus==0 and clean.opponent_gain==0)
 # Haunted settles once, before the winning score is compared.
 setup(m,0,[m.specials.make(0,24)])
 m.round_scores=[100,98]
 m.scores=[100,98]
 m.specials.settle(m)
 assert(m.round_scores==[97,98])
 m.specials.settle(m)
 assert(m.round_scores==[97,98])
 # Repeated God search cannot know hidden cards or change RNG/growth.
 setup(m,0,[m.specials.make(0,28),0,2,5])
 m.cheat_hints=true
 var rng: int=m.random.state
 var snapshot: Dictionary=m.specials.snapshot()
 var best: Dictionary=m.best_move(0)
 assert(not best.indices.is_empty())
 m.hands[1]=[8,8,8]
 var other: Dictionary=m.best_move(0)
 assert(best.indices==other.indices and m.random.state==rng and snapshot==m.specials.snapshot())
 # Focused bonuses: each family, conditional timing, copy counts and echoing.
 for example in [[2,[2,20,2],8],[3,[0,7,18],6],[4,[0,2,5],6],[5,[0,0,0],6]]:
  var cards: Array=example[1].duplicate()
  cards[0]=m.specials.make(cards[0],example[0])
  setup(m,0,cards)
  assert(m.evaluate(0,range(cards.size())).special_bonus==example[2])
 setup(m,0,[m.specials.make(0,8),m.specials.make(0,0),0])
 assert(m.evaluate(0,[0,1,2]).special_bonus==8)
 var growing: int=m.specials.make(0,9)
 setup(m,0,[growing,0])
 assert(m.evaluate(0,[0,1]).special_bonus==1)
 assert(m.play(0,[0,1],-1))
 setup(m,0,[growing,0])
 assert(m.evaluate(0,[0,1]).special_bonus==2 and not m.specials.growth[1].has(growing))
 var patient: int=m.specials.make(0,10)
 setup(m,0,[patient,0])
 m.specials.runtime.held[0][patient]=0
 m.turns[0]=4
 assert(m.evaluate(0,[0,1]).special_bonus==8)
 for effect in [11,12,13,14]:
  setup(m,0,[m.specials.make(0,effect),0])
  if effect==11: m.turns[0]=9
  assert(m.evaluate(0,[0,1]).special_bonus>0)
 # Merchant pays only once per copy/round; Scavenger ignores marked discards.
 var merchant: int=m.specials.make(0,17)
 setup(m,0,[merchant,0])
 var credits: int=m.progression.credits[0]
 m.specials.commit(m,0,[merchant])
 m.specials.commit(m,0,[merchant])
 assert(m.progression.credits[0]==credits+1)
 setup(m,0,[])
 m.discarded=[m.Traits.make_card(0,3,1),m.specials.make(0,24),8]
 m.specials.commit(m,0,[m.specials.make(0,16)])
 assert(m.hands[0]==[8] and m.discarded.size()==2)
 # Successful sabotage targets one ordinary card; it cannot overwrite a purchase.
 setup(m,0,[])
 var purchased: int=m.specials.make(5,0)
 m.hands[1]=[purchased,0]
 m.specials.commit(m,0,[m.specials.make(0,19)])
 assert(m.hands[1][0]==purchased and S.kind(m.hands[1][1])==S.JINXED)
 m.side=1
 assert(m.evaluate(1,[0,1]).is_empty()) # Different monsters do not become a Set merely from effects.
 var jinxy: int=m.hands[1][1]
 m.hands[1]=[jinxy,0]
 assert(m.evaluate(1,[0,1]).special_bonus==-4)
 setup(m,0,[m.specials.make(0,22),0])
 var vamp: Dictionary=m.evaluate(0,[0,1])
 assert(vamp.special_bonus==3 and vamp.opponent_gain==-3)
 setup(m,0,[m.specials.make(0,23),0])
 assert(m.evaluate(0,[0,1]).special_bonus==12 and m.evaluate(0,[0,1]).opponent_gain==4)
 var bounty: int=m.specials.make(0,25)
 var target: int=m.specials.bounty(m,bounty)
 setup(m,0,[bounty,target])
 assert(m.specials.score(m,0,m.hands[0],{"kind":"set"},false).bonus==10)
 setup(m,0,[m.specials.make(0,26),m.specials.make(0,26)])
 assert(m.evaluate(0,[0,1]).special_bonus==16)
 var rolls: Dictionary={}
 for sample in 30:
  setup(m,0,[m.specials.make(0,28),0])
  assert(m.play(0,[0,1],-1))
  var rolled: int=m.announcement.special_bonus
  assert(rolled in [2,4,8])
  rolls[rolled]=true
 assert(rolls.size()==3)
 # Shared offers, independent stock, identical prices, capped spending.
 m.specials.open_shop(m)
 var offers: Array=m.specials.shop.offers.duplicate()
 assert(offers.size()==6 and m.specials.shop.bought[1].size()<=2 and m.specials.shop.supply[1]>=0)
 var deck_size: int=m.specials.decks[0].size()
 for i in 6: m.specials.purchase(m,0,i)
 assert(m.specials.shop.bought[0].size() in [1,2])
 assert(m.specials.decks[0].size()==deck_size+m.specials.shop.bought[0].size())
 assert(m.specials.shop.offers==offers and m.specials.shop.supply[0]>=0)
 for i in 6: assert(not m.specials.purchase(m,0,i))
 var saved: Dictionary=m.specials.snapshot()
 m.run.save_run(m)
 assert(m.run.resume(g,m))
 assert(m.specials.snapshot()==saved,"Shop purchases, growth and runtime state survive save/resume")
 m.specials.shop.active=false
 m.round_number=2
 m.next_round()
 assert(m.stock.size()+m.hands[0].size()==m.specials.decks[0].size())
 assert(m.cpu_stock.size()+m.hands[1].size()==m.specials.decks[1].size())
 # Four full rounds with both seats using the same policy and all effect types in their decks.
 m.specials.shop.active=false
 m.cheat_hints=false
 for owner in 2:
  for effect in S.NAMES.size(): m.specials.decks[owner].append(m.specials.make(m.POOL[effect%m.POOL.size()],effect,effect%3))
 for round_index in 4:
  m.round_number=round_index+1
  m.next_round()
  m.support.pending=false
  m.progression.active=false
  m.round_intro=false
  m.modifier=-1
  m.relic=-1
  m.boss=-1
  m.support.slots=[[],[]]
  m.passive_joker=[-1,-1]
  var actions:=0
  var total:=count_cards(m)
  while not m.round_over and actions<24:
   m.banner_age=99
   m.draw_flights.clear()
   m.flights.clear()
   var owner: int=m.side
   var move: Dictionary=m.best_move(owner)
   if move.indices.is_empty(): assert(m.draw_one(owner))
   else: assert(m.play(owner,move.indices,-1))
   actions+=1
   assert(count_cards(m)==total,"Full rounds conserve cards through utility effects")
  assert(m.round_over and m.turns==[10,10],"Special cards never add turns or leave a final-turn deadlock")
 # Real stage-continuation gate: shopping happens before the next deck is dealt.
 m.specials.shop={}
 m.finished=true
 m.result_winner=0
 var old_stage: int=m.run.stage
 m.run.continue_stage(g,m)
 assert(m.specials.active() and m.run.stage==old_stage)
 var offers_for_stage: Array=m.specials.shop.offers.duplicate()
 assert(m.specials.purchase(m,0,0))
 var additions: int=m.specials.decks[0].size()
 m.specials.finish_shop(g,m)
 assert(not m.specials.active() and m.run.stage==old_stage+1)
 assert(m.stock.size()+m.hands[0].size()==additions)
 assert(m.specials.shop.offers==offers_for_stage,"Continuing never rerolls the offers")
 if "--special-capture" in OS.get_cmdline_user_args():
  m.support.pending=false
  m.progression.active=false
  m.specials.open_shop(m)
  # Six deliberately varied examples for the visual check.
  for i in 6: m.specials.shop.offers[i]=m.specials.make(m.POOL[i],[0,2,3,7,20,24][i],i%3)
  m.specials.shop.bought=[[],[]]
  m.specials.shop_age=2
  g.modal="hell_meld"
  g.queue_redraw()
  await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://captures/stage-card-shop.png")
 m.run.enabled=false
 print("PASS: %d owner/effect/tier commits; private decks, preview purity, card conservation, rank/Flush effects, shield, cleanse, Haunted settlement, God hidden-hand independence, fair shop limits and save/resume" % checked)
 quit()
