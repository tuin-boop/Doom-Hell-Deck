extends SceneTree
const Mugshot=preload("res://scripts/cpu_mugshot.gd")
const Art=preload("res://scripts/poker_rival_portrait.gd")
const NPC=preload("res://scripts/fantasy_opponents.gd")
func _initialize() -> void:run.call_deferred()
func run() -> void:
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var m=g.hell_meld;m.run.path="user://combo-rival-test.cfg";m.start(g)
    m.support.pending=false;m.progression.active=false;m.round_intro=false;m.round_over=false;m.guide=false
    var rng=m.random.state;var counts={"GOBLIN":0,"ORC":0,"OGRE":0,"DUELIST":0};var guests={}
    m.cpu_mugshot.cosmetic_rng.seed=5027
    for i in 2000:
        m.cpu_mugshot.new_identity(m)
        var kind=Mugshot.species(m);counts[kind]+=1
        var index=Mugshot.portrait_index(m)
        if kind=="DUELIST":guests[m.cpu_name]=true
        var texture=Art.texture(kind,index)
        assert(texture!=null and texture.get_image().get_used_rect().has_area())
        assert(Mugshot.display_name(m).ends_with(" THE "+kind))
    assert(counts.DUELIST>50 and counts.DUELIST<150 and guests.size()>15)
    for kind in ["GOBLIN","ORC","OGRE"]:assert(counts[kind]>400)
    assert(m.random.state==rng)
    m.cpu_portrait="duelist";m.cpu_name="KAREN";m.cpu_portrait_index=22
    var name=Mugshot.display_name(m);var index=Mugshot.portrait_index(m)
    m.next_round();assert(Mugshot.display_name(m)==name and Mugshot.portrait_index(m)==index)
    m.run.save_run(m);m.cpu_name="OTHER";m.cpu_portrait_index=2
    assert(m.run.resume(g,m) and Mugshot.display_name(m)==name and Mugshot.portrait_index(m)==22)
    var cfg=ConfigFile.new();assert(cfg.load(m.run.path)==OK)
    var state=cfg.get_value("run","state");state.meld.erase("cpu_portrait_index");state.meld.cpu_portrait="imp";state.meld.cpu_name="NIBS";cfg.set_value("run","state",state);cfg.save(m.run.path)
    assert(m.run.resume(g,m) and m.cpu_portrait_index==-1 and Mugshot.species(m)=="GOBLIN")
    var old=Mugshot.portrait_index(m);m.next_round();assert(Mugshot.portrait_index(m)==old)
    for legacy in ["baron","ogre","imp","tuin"]:
        m.cpu_portrait=legacy;assert(Mugshot.species(m) in NPC.RACES)
    m.cpu_portrait="duelist";m.cpu_name="KAREN";m.cpu_portrait_index=22
    m.finished=true;m.result_winner=0;m.specials.shop.completed_stage=m.run.stage
    var stage=m.run.stage;m.run.continue_stage(g,m)
    assert(m.run.stage==stage+1 and Mugshot.display_name(m)!="KAREN THE DUELIST")
    assert(not Mugshot.BOX.intersects(m.support.drawer_tab(1)))
    assert(Mugshot.BOX.end.y<=250 and Mugshot.BOX.end.x<=1440)
    print("PASS: shared portraits, rare Karen and guests, cosmetic-only selection, stable round/save identity, legacy save migration, next-stage refresh and clear panel layout / ",counts)
    quit()
