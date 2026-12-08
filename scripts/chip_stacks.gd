extends RefCounted
const VALUES := [1,5,25,125,625]
const COLORS := [Color("47ba79"),Color("f6d45b"),Color("ed645d"),Color("b47deb"),Color("66d6ef")]
var shown := [0,0]
var timers := [0.0,0.055]
var bounce := [0.0,0.0]
var direction := [1,1]

static func counts(total: int) -> Array:
	var result := []
	for i in VALUES.size(): result.append(int(maxi(0,total)/VALUES[i])%5 if i<VALUES.size()-1 else int(maxi(0,total)/VALUES[i]))
	return result

func tick(g,m,delta: float) -> void:
	if not m.progression.active and not m.announcement.is_empty() and m.banner_age<1.0: return
	for owner in 2:
		bounce[owner]=maxf(0,bounce[owner]-delta)
		timers[owner]-=delta
		var target: int=m.progression.credits[owner]
		if shown[owner]==target or timers[owner]>0: continue
		var previous: int=shown[owner]
		var difference: int=target-previous
		direction[owner]=signi(difference)
		shown[owner]+=signi(difference)*maxi(1,ceili(absf(difference)/12.0))
		timers[owner]=0.09
		bounce[owner]=0.22
		if g.modal=="hell_meld" and not m.guide and not m.profile.open:
			var merge: bool=int(shown[owner]/5)!=int(previous/5)
			g.audio.play("BL_chips2" if merge or difference<0 else "BL_chips1",-16 if owner==0 else -20)

static func chip(g,point: Vector2,color: Color,size:=1.0) -> void:
	var top := PackedVector2Array()
	for corner in [Vector2(-10,-5),Vector2(10,-5),Vector2(15,-1),Vector2(15,4),Vector2(9,8),Vector2(-9,8),Vector2(-15,4),Vector2(-15,-1)]: top.append(point+corner*size)
	var side := PackedVector2Array()
	for corner in [Vector2(-15,1),Vector2(15,1),Vector2(15,8),Vector2(9,12),Vector2(-9,12),Vector2(-15,8)]: side.append(point+corner*size)
	g.draw_colored_polygon(side,color.darkened(0.45))
	g.draw_colored_polygon(top,color)
	g.draw_line(point+Vector2(-9,-4)*size,point+Vector2(9,-4)*size,color.lightened(0.5),2)
	for notch in [-1,1]: g.draw_rect(Rect2(point+Vector2(notch*10-2,1)*size,Vector2(4,3)*size),color.lightened(0.65))
	g.draw_rect(Rect2(point+Vector2(-5,-1)*size,Vector2(10,5)*size),color.darkened(0.18))

func draw(g,m,owner: int,origin: Vector2,scale_factor:=1.0) -> void:
	var breakdown := counts(shown[owner])
	var columns := 0
	for i in breakdown.size():
		if breakdown[i]<=0: continue
		for stack in mini(12,breakdown[i]):
			var landing: float=sin((1-bounce[owner]/0.22)*PI)*5 if stack==mini(12,breakdown[i])-1 else 0.0
			chip(g,origin+Vector2(columns*35,-stack*5-landing)*scale_factor,COLORS[i],scale_factor)
		columns+=1
	if columns==0: g.draw_line(origin+Vector2(-16,9),origin+Vector2(16,9),Color("526b63"),2)
	var total: int=m.progression.credits[owner]
	if bounce[owner]>0 and direction[owner]>0 and not m.progression.active:
		var travel: float=1-bounce[owner]/0.22
		var point:=Vector2(805,400).lerp(origin,travel)+Vector2(0,-sin(travel*PI)*80)
		chip(g,point,COLORS[0],0.8)
	g.label_at(origin+Vector2(-20,36)*scale_factor,("YOU" if owner==0 else m.cpu_mugshot.display_name(m))+" / %d CHIPS" % total,16 if scale_factor>=1 else 13,Color("ffe3a1"))
	g.ui_help.offer(Rect2(origin+Vector2(-24,-65)*scale_factor,Vector2(190,108)*scale_factor),"SHOP CHIPS", "5 chips each round, plus up to 5 from combos. Base gain 10+: +1; 40+: +2; 75+: +3. Extensions use their reduced base gain. Five green = one yellow (5); five yellow = one red (25); purple 125; cyan 625. Saved chips carry over. Points and Stage Shop Supply are separate.")
