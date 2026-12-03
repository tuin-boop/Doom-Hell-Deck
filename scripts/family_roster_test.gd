extends SceneTree
const Meld=preload("res://scripts/hell_meld.gd")
const Roster=preload("res://scripts/monster_families.gd")
func _initialize()->void: run.call_deferred()
func run()->void:
 var m=Meld.new()
 m.random.seed=2026120201
 m.next_round()
 m.modifier=-1
 m.relic=-1
 m.passive_joker=[-1,-1]
 var names: Dictionary={}
 var families: Dictionary={}
 var ranks: Dictionary={}
 assert(m.POOL.size()==20)
 assert(m.pattern([0,2,19],"run").name=="MONSTER MARCH")
 assert(m.pattern([0,7,19,17],"run").name=="GRAND PARADE")
 assert(m.pattern([0,7,19,17,6],"run").name=="ROYAL PROCESSION")
 assert(m.pattern([4,3,19,17],"run").name=="FAMILY LADDER")
 assert(m.pattern([4,1,0,10,5],"rainbow").name=="GRAND ALLIANCE")
 var legacy: Dictionary=m.run.migrate_combo_names({"name":"DOOM PROCESSION","prism_type":"ROCKET","edition":"PLASMA","events":["DEMON MARCH","DOUBLE APOCALYPSE","ROCKET SMALL FLUSH"]})
 assert(legacy.name=="ROYAL PROCESSION" and legacy.prism_type=="ROCKET" and legacy.edition=="PLASMA")
 assert(legacy.events==["MONSTER MARCH","DOUBLE ALLIANCE","UNDEAD SMALL FLUSH"])

 for id in m.POOL:
  var card: Dictionary=m.card_data(id)
  assert(not names.has(card.name))
  names[card.name]=true
  ranks[card.cost]=true
  if not families.has(card.type):families[card.type]=[]
  families[card.type].append(id)
  assert(Roster.texture(id)!=null)
  assert(m.pattern([id,id]).points==10)
  var special=m.specials.token(id,1,0,id)
  assert(m.card_data(special).name==card.name)
 assert(ranks.size()==7 and families.size()==5)
 for type in families:
  var ids: Array=families[type]
  assert(ids.size()==4)
  assert(m.pattern(ids,"type").points==40)
 assert(m.pattern([0,2,19],"run").points==20)
 assert(m.pattern([0,7,19,17],"run").points==40)
 assert(m.pattern([0,7,19,17,6,8,21],"run").points==100)
 assert(m.pattern([4,1,0,10,5],"rainbow").points==65)
 assert(m.pattern([4,1,0,10],"set").name=="EQUAL FOOTING")
 assert(m.card_data(14).name=="LIZARDFOLK" and m.card_data(-1).name=="WILD")
 assert(Roster.display_text("Fire, Bullet, Melee, Rocket and Energy damage types")=="WILDLINGS, DESERTIC, BOG DWELLERS, UNDEAD and FEYWILD monster families")
 for team in m.TEAMS:
  assert(not m.pattern(team.ids,"team").is_empty(),team.name)
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.hide()
 g.set_process(false)
 var live=g.hell_meld
 live.start(g)
 live.run.path="user://family-roster-run.cfg"
 live.specials.personal=true
 live.scores=[150,125]
 live.round_scores=[20,15]
 live.run.save_run(live)
 var cfg:=ConfigFile.new()
 assert(cfg.load(live.run.path)==OK)
 var data: Dictionary=cfg.get_value("run","state")
 data.erase("roster_version")
 for owner in 2:
  data.special_cards.decks[owner]=data.special_cards.decks[owner].filter(func(id):return not id in [9,10,11])
 cfg.set_value("run","state",data)
 cfg.save(live.run.path)
 assert(live.run.resume(g,live))
 assert(live.scores==[150,125] and live.round_scores==[20,15])
 assert(FileAccess.file_exists(live.run.path+".before-families"))
 for owner in 2:
  assert(live.specials.decks[owner].size()==81)
  for id in live.POOL: assert(live.base_ids(live.specials.decks[owner]).count(id)==4)
 print("PASS: twenty cards, five equal families, all ranks, pairs/Flushes/Marches/Grand Alliance/teams, special copies, family wording and backed-up legacy save migration")
 quit()
