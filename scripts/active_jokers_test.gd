extends SceneTree
func _initialize()->void:run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.hide()
 g.set_process(false)
 var m=g.hell_meld
 m.start(g)
 var s=m.support
 var expected=[0,1,2,3,4,5,7,19,20,21,25,28,40,56,57,290,295,300,305,310,315,320,325,330,335,340]
 assert(s.BASE_IDS==expected)
 m.profile.purchased_jokers=[57,290]
 m.profile.highest_stage=6
 m.run.enabled=true
 m.run.stage=6
 var count=0
 for id in s.DATA.size():
  assert(s.is_active(id)==(s.base_id(id) in expected))
  if s.is_active(id):
   count+=1
   assert(s.available(m,id))
   var file="res://assets/jokers/"+s.DATA[s.base_id(id)][0]+".png"
   if s.base_id(id)==57:file="res://assets/jokers/helmet.png"
   assert(ResourceLoader.exists(file),"Active Joker artwork must exist")
  else:assert(not s.available(m,id))
 assert(count==130)
 for file in ["mime_spectre.png","doom_guy_book.png","party_mastermind.tres","helmet_doomguy.tres","wolf_jester.png"]:
  assert(not ResourceLoader.exists("res://assets/jokers/"+file))
 assert(not m.profile.skin_enabled(57) and not m.profile.skin_enabled(31))
 assert(m.profile.skin_enabled(290))
 g.unlock_shop.tab=0
 var unlocks:Array=g.unlock_shop.items(m.profile)
 assert(unlocks.size()==2 and unlocks[0].id==57 and unlocks[1].id==290)
 s.slots=[[],[]]
 for stage in range(1,9):
  m.run.stage=stage
  for owner in 2:
   for tier in 3:
    var before=m.random.state
    var candidates:Array=s.candidate_ids(m,owner,tier)
    assert(m.random.state==before,"Checking a pack cannot reroll gameplay")
    for roll in 20:
     var offers:Array=s.draft_offers(m,owner,tier)
     assert(offers.size()==mini(3,candidates.size()))
     for id in offers:assert(s.is_active(id) and s.available(m,id))
 m.run.stage=6
 m.round_number=3
 var p=m.progression
 p.enabled=true
 p.active=true
 p.credits=[100,100]
 p.packs_bought.clear()
 p.pack_kind=-1
 s.slots=[[40,290,310,325],[40,290,310,325]]
 assert(s.candidate_ids(m,0,2).is_empty())
 var rng=m.random.state
 assert(not p.open_pack(m,0,2) and p.credits[0]==100 and p.packs_bought.is_empty())
 assert(m.random.state==rng and "every available Joker" in p.pack_reason(m,0,2))
 preload("res://scripts/cpu_build.gd").joker_pack(m,1)
 assert(p.credits[1]==100-p.pack_cost(0,1),"CPU falls back to a nonempty tier")
 for id in s.slots[1]:assert(s.is_active(id))
 s.slots=[[0,12,22,31,57],[2,260]]
 s.offers=[0,12,290]
 s.prune_retired()
 assert(s.slots==[[0,57],[2]] and s.offers==[0,290])
 var pages:Array=m.guide_pages()
 assert(not pages.any(func(page):return page.title in ["RULE-BREAKING JOKERS","BUNNY HOP / MARINE DAISY"]))
 print("PASS: 26 bases/130 active identities, retired art absent, Terminator retained, no Doom skins, all draft tiers/seats/stages, empty-pack safety, CPU fallback, slots and guide")
 quit()
