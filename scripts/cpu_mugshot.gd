extends RefCounted
const UI = preload("res://scripts/hellatro_ui.gd")
const NAMES := ["RUIN","BRIM","GORE","HEX","BANE","MAW","RAZE","GRIM","SCORN","ASH"]
const PORTRAITS := {
	"baron":[preload("res://assets/cpu_mugshots/baron-center.png"),preload("res://assets/cpu_mugshots/baron-left.png"),preload("res://assets/cpu_mugshots/baron-right.png")],
	"tuin":[preload("res://assets/cpu_mugshots/tuin-three-frames.png"),preload("res://assets/cpu_mugshots/tuin-three-frames.png"),preload("res://assets/cpu_mugshots/tuin-three-frames.png")],
	"imp":[preload("res://assets/cpu_mugshots/imp-center.png"),preload("res://assets/cpu_mugshots/imp-look.png"),preload("res://assets/cpu_mugshots/imp-look.png")]}
const FRAME_OFFSETS := {"baron":[Vector2.ZERO,Vector2(-2,0),Vector2.ZERO],"tuin":[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO],"imp":[Vector2.ZERO,Vector2.ZERO,Vector2.ZERO]}
const FRAME_REGIONS := {"baron":Rect2(0,0,90,90),"tuin":Rect2(8,19,710,705)}
var cosmetic_rng := RandomNumberGenerator.new()
var frame := 0
var timer := 4.0
func _init() -> void: cosmetic_rng.randomize()
func new_identity(m) -> void:
	var names: Array=NAMES.duplicate()
	names.erase(m.cpu_name)
	m.cpu_name=names[cosmetic_rng.randi_range(0,names.size()-1)]
	var portraits: Array=PORTRAITS.keys()
	m.cpu_portrait=portraits[cosmetic_rng.randi_range(0,portraits.size()-1)]
	if m.cpu_portrait=="tuin": m.cpu_name="TUIN"
	if m.cpu_portrait=="imp": m.cpu_name="IMP"
	reset_motion()
func reset_motion() -> void:
	frame=0
	timer=cosmetic_rng.randf_range(3.5,7.5)
static func display_name(m) -> String:
	if m.cpu_portrait=="tuin": return "TUIN"
	if m.cpu_portrait=="imp": return "IMP"
	return "BARON "+m.cpu_name
func tick(m,delta: float) -> void:
	if m.round_intro or m.round_over or m.guide or m.progression.active or m.support.pending: return
	timer-=delta
	if timer>0: return
	if frame==0:
		frame=cosmetic_rng.randi_range(1,2)
		timer=cosmetic_rng.randf_range(0.65,1.2)
	else: reset_motion()
func draw(g,m) -> void:
	if m.round_over or m.guide or m.power_panel or m.support.pending or m.support.library or m.support.drawer[1]>0.05: return
	var frames: Array=PORTRAITS.get(m.cpu_portrait,PORTRAITS.baron)
	var tex: Texture2D=frames[frame]
	var source: Rect2=FRAME_REGIONS.get(m.cpu_portrait,FRAME_REGIONS.baron)
	if m.cpu_portrait=="tuin": source=Rect2([90,0,180][frame],0,90,90)
	if m.cpu_portrait=="imp": source=Rect2(37 if frame==0 else 33,63,659,599)
	var size: Vector2=source.size
	size*=minf(102.0/size.x,96.0/size.y)
	# The supplied frames have eight transparent rows below the shoulders.
	# Anchor the visible pixels to the table rim, not the centre of the PNG.
	var anchor:=Vector2(m.CENTER.get_center().x,m.CENTER.position.y+5)
	var visible_bottom: float=82.0/90.0 if m.cpu_portrait=="baron" else 1.0
	var origin:=Vector2(anchor.x-size.x/2,anchor.y-size.y*visible_bottom)
	var offsets: Array=FRAME_OFFSETS.get(m.cpu_portrait,FRAME_OFFSETS.baron)
	origin+=offsets[frame]*(size/source.size)
	var destination:=Rect2(origin,size)
	var mirrored: bool=m.cpu_portrait=="imp" and frame==2
	if mirrored:
		g.draw_set_transform(Vector2(origin.x+size.x/2,0),0,Vector2(-1,1))
		destination.position.x=-size.x/2
	g.draw_texture_rect_region(tex,Rect2(destination.position+Vector2(1,0),destination.size),source,Color(0,0,0,0.2))
	g.draw_texture_rect_region(tex,destination,source)
	if mirrored: g.draw_set_transform(Vector2.ZERO)
	g.ui_help.offer(Rect2(origin,Vector2(size.x,size.y*visible_bottom)),display_name(m),"Your opponent for this run.")
