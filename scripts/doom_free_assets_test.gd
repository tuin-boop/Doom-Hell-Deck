extends SceneTree
const Roster=preload("res://scripts/monster_families.gd")
func _initialize() -> void: run.call_deferred()
func run() -> void:
 for path in ["assets/runtime","assets/wolf_bosses","assets/daisy","assets/gibs","assets/commanders"]:
  assert(not DirAccess.dir_exists_absolute("res://"+path),str(path))
 assert(not ResourceLoader.exists("res://scripts/wad_art.gd"))
 assert(not ResourceLoader.exists("res://scripts/doom_audio.gd"))
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 AudioServer.set_bus_mute(0,true)
 assert(g.modal=="home" and g.frontend.at_home and not g.frontend.hell_deck_visible)
 assert(g.art.sounds.is_empty() and g.art.monster_sounds.is_empty())
 assert(not g.art.has_method("load_wad"))
 var originals=["click","confirm","pickup","impact","heavy_impact","arcane_burst","magic","flame","ward","chime","deny","rustle","stone","swing","shatter","defeat","victory","growl"]
 for name in originals:
  var key="FX_"+name
  assert(g.audio.sounds.has(key),str(key))
  var stream: AudioStreamWAV=g.audio.sounds[key]
  assert(stream.get_length()>0.05 and stream.get_length()<1.0)
  assert(stream.data.size()>0 and stream.data.count(0)<stream.data.size())
  assert(g.audio.play(key,-30))
 for key in g.audio.sounds:assert(not str(key).begins_with("DS"))
 for name in ["card1","cardSlide1","chips1","multhit1","ambientFire1"]:assert(g.audio.sounds.has("BL_"+name))
 for letter in "johnromerobeta":
  var e=InputEventKey.new()
  e.pressed=true
  e.unicode=letter.unicode_at(0)
  g.frontend.handle(g,e)
 assert(not g.frontend.hell_deck_visible)
 g.frontend.select_mode(g,0)
 assert(g.modal=="home" and g.frontend.at_home)
 g.new_battle()
 assert(g.modal=="home" and g.frontend.at_home)
 var m=g.hell_meld
 m.start(g)
 assert(m.effects.voxels.size()==6)
 assert(m.effects.voxels.all(func(points):return not points.is_empty()))
 var counts={"ogre":0,"goblin":0,"tuin":0}
 m.cpu_mugshot.cosmetic_rng.seed=20261203
 var gameplay_rng=m.random.state
 for i in 3000:
  m.cpu_mugshot.new_identity(m)
  counts[m.cpu_portrait]+=1
  assert(not m.cpu_mugshot.display_name(m).begins_with("BARON"))
 for key in counts:assert(counts[key]>850 and counts[key]<1150,str(counts))
 assert(m.random.state==gameplay_rng)
 m.cpu_portrait="baron"
 assert(m.cpu_mugshot.display_name(m).ends_with("THE OGRE"))
 m.cpu_portrait="imp"
 assert(m.cpu_mugshot.display_name(m).ends_with("THE GOBLIN"))
 m.run.enabled=false
 print("PASS: no WAD/monster-pack resources or loaders; 18 original audible effects; presentation sounds retained; old beta and battle launches retired; procedural gemstones; equal modern opponents; old identities migrate without changing gameplay RNG")
 quit()
