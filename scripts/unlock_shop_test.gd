extends SceneTree
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 var m=g.hell_meld
 m.start(g)
 var p=preload("res://scripts/hellatro_profile.gd").new()
 p.path="user://coin-shop-migration.cfg"
 var legacy:=ConfigFile.new()
 legacy.set_value("profile","best_run",6500)
 legacy.set_value("profile","unlocked",["hellatro","carla"])
 legacy.save(p.path)
 p.ensure_loaded()
 assert(not p.skin_enabled(57) and not p.skin_enabled(290),"Unpurchased animated skins stay off")
 p.set_skin_enabled(290,true)
 assert(not p.skin_enabled(290),"A saved preference cannot bypass purchase")
 assert(p.coins==6 and p.coin_points==6500 and "carla" in p.unlocked)
 assert(not "frieren" in p.unlocked,"Unowned store backs are not auto-granted")
 assert(p.credit_run("A",600)==1 and p.coins==7)
 assert(p.credit_run("A",600)==0 and p.credit_run("A",400)==0)
 assert(p.credit_run("A",1200)==0 and p.credit_run("B",400)==1)
 var shop=g.unlock_shop
 var helmet: Dictionary=shop.items(p)[0]
 var terminator: Dictionary=shop.items(p)[1]
 assert(helmet.price==5 and terminator.price==10)
 assert(shop.buy(p,helmet) and p.coins==3)
 assert(p.skin_enabled(57) and not p.skin_enabled(290))
 assert(not shop.buy(p,helmet) and not shop.buy(p,terminator) and p.coins==3)
 var reloaded=preload("res://scripts/hellatro_profile.gd").new()
 reloaded.path=p.path
 reloaded.ensure_loaded()
 assert(reloaded.coins==3 and 57 in reloaded.purchased_jokers)
 assert(reloaded.credit_run("A",1200)==0,"Reopening an old save cannot repeat earnings")
 reloaded.credit_run("C",2000)
 shop.tab=1
 var back: Dictionary=shop.items(reloaded).filter(func(item):return item.id=="frieren")[0]
 assert(shop.buy(reloaded,back) and "frieren" in reloaded.unlocked)
 reloaded.selected="frieren"
 reloaded.save()
 reloaded.credit_run("D",10000)
 assert(shop.buy(reloaded,terminator))
 assert(reloaded.skin_enabled(290),"Buying the unlock enables its animation")
 var party: Dictionary=shop.items(reloaded)[2] if shop.tab==0 else {}
 shop.tab=0
 party=shop.items(reloaded)[2]
 assert(party.kind=="skin" and party.id==31 and party.price==8)
 assert(m.support.available(m,31),"Party Mastermind itself never needs the skin purchase")
 reloaded.credit_run("E",8000)
 assert(shop.buy(reloaded,party) and reloaded.skin_enabled(31))
 reloaded.set_skin_enabled(31,false)
 reloaded.set_skin_enabled(290,false)
 assert(not reloaded.skin_enabled(31) and not reloaded.skin_enabled(290))
 var saved_skin_profile=preload("res://scripts/hellatro_profile.gd").new()
 saved_skin_profile.path=reloaded.path
 saved_skin_profile.ensure_loaded()
 assert(31 in saved_skin_profile.purchased_skins and not saved_skin_profile.skin_enabled(31))
 assert(290 in saved_skin_profile.purchased_jokers and not saved_skin_profile.skin_enabled(290),"Removing a skin keeps the paid Joker unlock")
 saved_skin_profile.set_skin_enabled(31,true)
 assert(saved_skin_profile.skin_enabled(31))
 m.profile=reloaded
 assert(m.support.available(m,57) and m.support.available(m,290))
 m.run.enabled=true
 m.run.stage=6
 assert(m.support.available(m,259) and m.support.available(m,294))
 # Real run save/resume uses one persistent run ID and one point high-water mark.
 m.profile=preload("res://scripts/hellatro_profile.gd").new()
 m.profile.path="user://coin-shop-run-profile.cfg"
 m.profile.ensure_loaded()
 m.profile.coins=0
 m.profile.coin_points=0
 m.profile.coin_runs={}
 m.profile.best_run=0
 m.run.path="user://coin-shop-real-run.cfg"
 m.run.begin(true)
 m.scores=[1500,10000]
 m.run.save_run(m)
 var run_id: String=m.run.coin_run_id
 assert(m.profile.coins==1 and m.profile.coin_points==1500,"Opponent points do not earn your coins")
 m.run.save_run(m)
 assert(m.run.resume(g,m) and m.run.coin_run_id==run_id)
 m.run.save_run(m)
 assert(m.profile.coins==1 and m.profile.coin_points==1500)
 m.scores[0]=1000
 m.run.save_run(m)
 m.scores[0]=2000
 m.run.save_run(m)
 assert(m.profile.coins==2 and m.profile.coin_points==2000,"Penalties and rescoring cannot duplicate earnings")
 g.modal="hell_meld"
 shop.open(g)
 assert(g.modal=="unlock_shop" and shop.return_modal=="hell_meld")
 var before: Array=m.turns.duplicate()
 m.tick(g,5)
 assert(m.turns==before,"The run pauses while shopping")
 m.profile.purchased_jokers=[290]
 var toggle:=InputEventMouseButton.new()
 toggle.pressed=true
 toggle.button_index=MOUSE_BUTTON_LEFT
 toggle.position=shop.action(1).get_center()
 g._unhandled_input(toggle)
 assert(not m.profile.skin_enabled(290),"The actual shop button removes the skin")
 g._unhandled_input(toggle)
 assert(m.profile.skin_enabled(290) and 290 in m.profile.purchased_jokers)
 var escape:=InputEventKey.new()
 escape.pressed=true
 escape.keycode=KEY_ESCAPE
 g._unhandled_input(escape)
 assert(g.modal=="hell_meld")
 g.modal="home"
 g.frontend.click(g,g.frontend.HOME_SHOP.get_center())
 assert(g.modal=="unlock_shop" and shop.return_modal=="home","Main-menu Coin Shop button routes correctly")
 print("PASS: legacy wallet/backs preserved, carry-over, replay protection, prices, insufficient funds, duplicate purchases, persistent Joker/back unlocks, actual save/resume and paused in-game navigation")
 quit()
