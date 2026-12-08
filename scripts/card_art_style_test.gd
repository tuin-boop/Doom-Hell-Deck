extends SceneTree
const Roster=preload("res://scripts/monster_families.gd")
const Aspecs=preload("res://scripts/aspecs_poker_face.gd")
const Traits=preload("res://scripts/card_traits.gd")
func _initialize() -> void: run.call_deferred()
func run() -> void:
 var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
 g.original_card_art=false;g.hide_card_art=false;g.royal_card_art=false;g.crisp_card_art=false;g.crisp_card_back=0;g.pixel_card_art=false;g.apply_options()
 var new_art={}
 for id in Roster.POOL:new_art[id]=Roster.texture(id)
 var wild=Roster.texture(-1);var ranks=g.hell_meld.POOL.duplicate()
 g.modal="home";g.frontend.hub="poker"
 g.frontend.click(g,g.frontend.Modes.EXTRA.get_center());assert(g.frontend.skins_open)
 # Choose each style directly from its gallery tile.
 for style in [2,3,4,5,6,0]:
  g.frontend.click(g,g.frontend.skins.tile(style).get_center())
  assert(not g.original_card_art and not Roster.original_16bit)
  assert(g.hide_card_art==(style in [2,3,4,5,6]) and Roster.art_hidden==(style in [2,3,4,5,6]))
  assert(g.royal_card_art==(style==3) and Roster.royal_poker==(style==3))
  assert(g.crisp_card_art==(style==4) and Roster.crisp_poker==(style==4))
  assert(g.pixel_card_art==(style==5) and Roster.pixel_poker==(style==5))
  assert(g.aspecs_card_art==(style==6) and Roster.aspecs_poker==(style==6))
  if style==6:
   for variant in [1,0]:
    g.frontend.click(g,g.frontend.skins.back_tile(variant).get_center())
    assert(g.aspecs_variant==variant and Roster.aspecs_variant==variant)
    var seen={}
    for suit in 4:
     for rank in range(2,15):
      var face=Aspecs.face(rank,suit)
      assert(face!=null and face.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST)
      assert(not seen.has(face.get_instance_id()));seen[face.get_instance_id()]=true
    assert(seen.size()==52 and Aspecs.texture("BACK")!=null)
   var bounds=preload("res://scripts/poker_view.gd").face_bounds(Rect2(0,0,164,224))
   assert(absf(bounds.size.x/bounds.size.y-190.0/270.0)<0.004)
  if style==4:
   for back in [1,2,0]:
    g.frontend.click(g,g.frontend.skins.back_tile(back).get_center());assert(g.crisp_card_art and g.crisp_card_back==back and Roster.crisp_back==back)
  for id in Roster.POOL:
   assert(Roster.texture(id)!=null)
   assert(Roster.texture(id)==new_art[id])
   assert(Roster.texture(Traits.make_card(id,0,1))==Roster.texture(id))
  assert(Roster.texture(-1)==wild and g.hell_meld.POOL==ranks)
  var cfg=ConfigFile.new();assert(cfg.load("user://settings.cfg")==OK)
  assert(cfg.get_value("presentation","original_card_art")==g.original_card_art)
  assert(cfg.get_value("presentation","hide_card_art")==g.hide_card_art)
  assert(cfg.get_value("presentation","royal_card_art")==g.royal_card_art)
  assert(cfg.get_value("presentation","crisp_card_art")==g.crisp_card_art)
  assert(cfg.get_value("presentation","crisp_card_back")==g.crisp_card_back)
  assert(cfg.get_value("presentation","pixel_card_art")==g.pixel_card_art)
  assert(cfg.get_value("presentation","aspecs_card_art")==g.aspecs_card_art)
  assert(cfg.get_value("presentation","aspecs_variant")==g.aspecs_variant)
  g.original_card_art=false;g.hide_card_art=false;g.royal_card_art=false;g.crisp_card_art=false;g.pixel_card_art=false;g.load_view_setting()
  assert(not g.original_card_art and g.hide_card_art==(style in [2,3,4,5,6]) and g.royal_card_art==(style==3) and g.crisp_card_art==(style==4) and g.pixel_card_art==(style==5) and g.aspecs_card_art==(style==6))
 # A retired retro setting migrates to the standard monsters.
 var old=ConfigFile.new();old.set_value("presentation","original_card_art",true);old.save("user://settings.cfg")
 g.hide_card_art=true;g.royal_card_art=true;g.load_view_setting();assert(not g.original_card_art and not g.hide_card_art and not g.royal_card_art)
 g.original_card_art=false;g.hide_card_art=false;g.apply_options()
 var escape=InputEventKey.new();escape.pressed=true;escape.keycode=KEY_ESCAPE
 assert(g.frontend.handle(g,escape) and not g.frontend.skins_open and g.modal=="home" and g.frontend.hub=="poker")
 g.frontend.click(g,g.frontend.Modes.EXTRA.get_center());assert(g.frontend.skins_open)
 g.frontend.click(g,g.frontend.skins.BACK.get_center());assert(not g.frontend.skins_open and g.modal=="home" and g.frontend.hub=="poker")
 print("PASS: visual selection of all six skins, both Aspecs variants and all 104 sharp face textures, Crisp backs, settings persistence/retired-retro migration, gallery Back/Escape navigation and unchanged monster/rule data")
 quit()
