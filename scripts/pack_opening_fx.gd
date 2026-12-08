extends RefCounted
# Stateless cosmetic noise: opening a pack never consumes the gameplay RNG.
const RUPTURE := 1.0
const WRAPPER_END := 1.95
const END := 3.5

static func hash_at(point: Vector2) -> float:
	return fposmod(sin(point.dot(Vector2(127.1,311.7)))*43758.5453,1.0)

static func noise(point: Vector2) -> float:
	var cell := point.floor()
	var fraction := point-cell
	var blend := fraction*fraction*(Vector2(3,3)-2*fraction)
	return lerpf(lerpf(hash_at(cell),hash_at(cell+Vector2.RIGHT),blend.x),lerpf(hash_at(cell+Vector2.DOWN),hash_at(cell+Vector2.ONE),blend.x),blend.y)

static func field(uv: Vector2) -> float:
	return 0.72*noise(uv*Vector2(7,11))+0.28*noise(uv*Vector2(19,27)+Vector2(31,9))

static func remaining_polygon(corners: PackedVector2Array, values: PackedFloat32Array, cutoff: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in 4:
		var next := (i+1)%4
		if values[i]>=cutoff: result.append(corners[i])
		if (values[i]>=cutoff)!=(values[next]>=cutoff):
			result.append(corners[i].lerp(corners[next],(cutoff-values[i])/(values[next]-values[i])))
	return result

static var particles={}
static func particle_data(tier: int) -> Array:
	if not particles.has(tier):
		var result=[]
		for i in 95+tier*24:
			var seed=Vector2(i+1,tier+17)
			var angle=hash_at(seed)*TAU
			result.append({"angle":angle,"direction":Vector2.from_angle(angle),"speed":lerpf(90,360,hash_at(seed+Vector2(13,7))),"origin":Vector2(lerpf(-110,110,hash_at(seed+Vector2(3,9))),lerpf(-160,160,hash_at(seed+Vector2(8,2)))),"size":lerpf(3,12,hash_at(seed+Vector2(11,4)))})
		particles[tier]=result
	return particles[tier]

static func draw(g, texture: Texture2D, tier: int, t: float, color: Color, at := Vector2(720,365), pixel_scale: float=0.0) -> void:
	if t<0 or t>=END: return
	var center: Vector2 = at
	var rupture := maxf(0,t-RUPTURE)
	var anticipation := smoothstep(0.3,RUPTURE,t)
	g.card_finish.effect(g,Rect2(center-Vector2(270,250),Vector2(540,500)),11,maxf(0,1-t/2.4)*0.6)
	preload("res://scripts/presentation_fx.gd").vortex(g,center,240,t,color,maxf(0,1-t/END))
	if t<WRAPPER_END:
		var scale_factor := 1.0+anticipation*0.055+sin(t*31)*0.014*anticipation
		var shake := Vector2(sin(t*63),cos(t*47))*anticipation*3.0 if t<RUPTURE else Vector2.ZERO
		var tilt := sin(t*20)*0.025*anticipation if t<RUPTURE else sin(rupture*5)*0.10
		g.draw_set_transform(center+shake,tilt,Vector2.ONE*scale_factor)
		var rect := Rect2(-texture.get_size()*pixel_scale/2,texture.get_size()*pixel_scale) if pixel_scale>0 else preload("res://scripts/pack_art.gd").fit(texture,Rect2(-120,-180,240,360))
		if t<RUPTURE:
			g.draw_texture_rect(texture,rect,false)
			# A quick travelling foil highlight before the wrapper bursts.
			var shine := maxf(0,1-absf(t-0.78)/0.16)
			if shine>0: g.draw_rect(rect,Color(0.8,0.95,1,shine*0.32))
		else:
			var cutoff := lerpf(-0.08,1.08,smoothstep(RUPTURE,WRAPPER_END,t))
			g.draw_texture_rect(g.card_finish.pack_wrapper(texture,cutoff,color),rect,false)
		g.draw_set_transform(Vector2.ZERO)
	if t<RUPTURE: return
	var fade := clampf(1-rupture/2.5,0,1)
	if rupture<0.24:
		g.draw_circle(center,34+rupture*330,Color(1,0.96,0.81,(1-rupture/0.24)*0.32))
	var data=particle_data(tier)
	for i in data.size():
		var piece=data[i]
		var angle: float=piece.angle
		var position: Vector2=center+piece.origin+piece.direction*piece.speed*rupture+Vector2(0,rupture*rupture*90)
		var size: float=piece.size
		var tint := Color("fff9ed") if i%4<2 else color.lightened(0.35) if i%4==2 else Color("ef5146")
		tint.a=fade
		g.draw_set_transform(position,angle+rupture*(2.0+i%7))
		g.draw_rect(Rect2(Vector2(-size/2,-size/2),Vector2(size,maxf(2,size*absf(cos(rupture*9+i))))),tint)
		g.draw_set_transform(Vector2.ZERO)
