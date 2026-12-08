extends RefCounted
const Opponents=preload("res://scripts/fantasy_opponents.gd")
const Art=preload("res://scripts/poker_rival_portrait.gd")
const BOX=Rect2(1150,18,270,218)
const PORTRAITS := {"ogre":20,"goblin":0,"orc":7,"duelist":-1}
var cosmetic_rng := RandomNumberGenerator.new()
var portraits={}
var frame := 0
var timer := 4.0
func _init() -> void: cosmetic_rng.randomize()
static func identity(m) -> String:
 if m.cpu_portrait=="duelist":return "duelist"
 if m.cpu_portrait=="tuin":return "orc" # Legacy Combo identity.
 if m.cpu_portrait in ["imp","goblin"]:return "goblin"
 if m.cpu_portrait=="orc":return "orc"
 return "ogre"
static func species(m) -> String:return identity(m).to_upper()
static func portrait_index(m) -> int:
 var kind=species(m)
 if kind=="DUELIST":return maxi(0,Opponents.GUEST_NAMES.find(m.cpu_name))
 if m.cpu_portrait_index>=0:return posmod(m.cpu_portrait_index,16)
 # Deterministic migration for saves that predate a stored portrait index.
 return posmod(hash(m.cpu_name+":"+kind+":"+str(m.run.stage)),16)
func new_identity(m) -> void:
 var old_kind=species(m);var old_index=portrait_index(m)
 var kind="DUELIST" if cosmetic_rng.randf()<0.05 else Opponents.RACES[cosmetic_rng.randi_range(0,2)]
 m.cpu_portrait=kind.to_lower()
 var names: Array=(Opponents.GUEST_NAMES if kind=="DUELIST" else Opponents.NAMES[kind]).duplicate()
 names.erase(m.cpu_name)
 m.cpu_name=names[cosmetic_rng.randi_range(0,names.size()-1)]
 m.cpu_portrait_index=Opponents.GUEST_NAMES.find(m.cpu_name) if kind=="DUELIST" else cosmetic_rng.randi_range(0,15)
 if kind==old_kind and kind!="DUELIST" and m.cpu_portrait_index==old_index:m.cpu_portrait_index=(old_index+1)%16
 reset_motion()
func reset_motion() -> void:
 frame=0
 timer=cosmetic_rng.randf_range(3.5,7.5)
static func display_name(m) -> String:
 var kind=species(m)
 if kind=="DUELIST":return m.cpu_name+" THE DUELIST"
 if m.cpu_name in Opponents.NAMES[kind]:return m.cpu_name+" THE "+kind
 return Opponents.create(hash(m.cpu_name),kind).name
static func name_color(m) -> Color:return Opponents.color(display_name(m))
static func frame_rect(_m)->Rect2:return BOX
func tick(m,delta: float) -> void:
 if m.round_intro or m.round_over or m.guide or m.progression.active or m.support.pending: return
 timer-=delta
 if timer>0: return
 if frame==0:
  frame=cosmetic_rng.randi_range(1,2)
  timer=cosmetic_rng.randf_range(0.65,1.2)
 else: reset_motion()
func texture(kind: String,index: int) -> Texture2D:
 var key=kind+str(index)
 if not portraits.has(key):
  # Flatten atlas regions before wrapping: CanvasTexture otherwise samples the full sheet.
  var source=Art.texture(kind,index)
  if source==null:return null
  var print=CanvasTexture.new()
  print.diffuse_texture=ImageTexture.create_from_image(source.get_image())
  print.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
  portraits[key]=print
 return portraits[key]
func draw(g,m) -> void:
 if m.round_over or m.guide or m.power_panel or m.support.pending or m.support.library or m.support.drawer[1]>0.05:return
 var value=display_name(m);var tint=name_color(m)
 preload("res://scripts/hellatro_ui.gd").panel(g,BOX,Color("132b2c"),tint.darkened(0.3))
 g.draw_rect(BOX.grow(-6),Color(tint,0.16),false,1)
 var font_size=23
 while font_size>16 and g.text_width(value,font_size)>BOX.size.x-24:font_size-=1
 var center=Vector2(BOX.get_center().x,BOX.position.y+32)
 g.label_at(center-Vector2(g.text_width(value,font_size)/2,0),value,font_size,tint)
 var kind=species(m);var index=portrait_index(m)
 var portrait=texture(kind,index)
 if portrait!=null:
  var scale=maxf(1,floorf(minf(180.0/portrait.get_width(),140.0/portrait.get_height())))
  var size=portrait.get_size()*scale
  var bob=sin(g.clock*1.6+index)*2
  var at=Vector2(BOX.get_center().x,BOX.position.y+119+bob)
  g.draw_set_transform(at,0,Vector2(-1 if index in Art.FLIP[kind] else 1,1))
  g.draw_texture_rect(portrait,Rect2(-size/2,size),false)
  g.draw_set_transform(Vector2.ZERO)
 var caption="YOUR MOVE" if m.side==0 else "THINKING..."
 var text_size=15
 g.label_at(Vector2(BOX.get_center().x-g.text_width(caption,text_size)/2,BOX.end.y-12),caption,text_size,Color("bbc8bf"))
 g.ui_help.offer(BOX,value,"Your stage rival. Their portrait stays the same between rounds; a new opponent arrives next stage.")
