extends RefCounted
const Art=preload("res://scripts/boss_emblems.gd")
var clock=0.0
var offset=Vector2.ZERO
var velocity=Vector2.ZERO
var home=Rect2()
var size=Vector2(174,174)
var pressed=false
var dragging=false
var press_at=Vector2.ZERO
var grab=Vector2.ZERO
var hit_age=99.0
var serial=0

func reset() -> void:
    clock=0;offset=Vector2.ZERO;velocity=Vector2.ZERO;home=Rect2();pressed=false;dragging=false;hit_age=99
func bob() -> Vector2:return Vector2(sin(clock*1.35)*2,sin(clock*1.9)*4)
func center() -> Vector2:return home.get_center()+offset+bob()
func floating() -> bool:return pressed or offset.length()>0.4
func release() -> void:pressed=false;dragging=false
func tick(delta: float) -> void:
    clock+=delta;hit_age+=delta
    if pressed:return
    var left=minf(delta,0.2)
    while left>0:
        var step=minf(left,1.0/144);left-=step
        velocity+=(offset*-190-velocity*21)*step;offset+=velocity*step
    if offset.length()<0.1 and velocity.length()<0.5:offset=Vector2.ZERO;velocity=Vector2.ZERO
func available(p) -> bool:
    return p.solo_boss and p.phase in ["play","counting","shop"] and not p.boss_intro and not p.paused and not p.help_open and not p.confirm_new and not p.details_held and p.details_slide<0.01 and p.pack_state.is_empty() and p.voucher_state.is_empty() and not p.Upgrades.busy(p)
func handle(g,p,event: InputEvent) -> bool:
    if not available(p):release();return false
    if event is InputEventMouseMotion and pressed:
        if event.position.distance_to(press_at)>5:dragging=true
        if dragging:
            var target=(event.position+grab).clamp(size/2+Vector2(8,8),Vector2(1440,940)-size/2-Vector2(8,8))
            offset=target-home.get_center()-bob();velocity=Vector2.ZERO
        return true
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
        if event.pressed:
            if home.has_area() and event.position.distance_to(center())<size.x*0.49:
                pressed=true;dragging=false;press_at=event.position;grab=center()-event.position;return true
        elif pressed:
            if not dragging:
                hit_age=0;serial+=1
                g.audio.play(Art.DATA[Art.index(p)][3],-16,0.94+(serial%3)*0.06,true)
            else:g.audio.play("BL_cardSlide1",-20,1.05,true)
            release();return true
    return false

func frame(g,p,box: Rect2,compact: bool=false) -> void:
    var v=p.View;var id=Art.index(p);var tint=Color(Art.DATA[id][2])
    v.UI.panel(g,box,Color("17262b").lerp(tint,0.08),tint.darkened(0.25))
    var inner=StyleBoxFlat.new();inner.bg_color=Color.TRANSPARENT;inner.border_color=Color(tint,0.45);inner.set_border_width_all(1);inner.set_corner_radius_all(10)
    g.draw_style_box(inner,box.grow(-6))
    for corner in [box.position+Vector2(11,11),Vector2(box.end.x-11,box.position.y+11),box.end-Vector2(11,11),Vector2(box.position.x+11,box.end.y-11)]:
        g.draw_circle(corner,3,Color("101b22"));g.draw_circle(corner-Vector2(0.5,0.5),1,tint.lightened(0.4))
    v.centered(g,Vector2(box.get_center().x,box.position.y+28),Art.DATA[id][1],22,tint.lightened(0.45),box.size.x-32)
    var available_size=minf(box.size.x-40,box.size.y-(75 if compact else 58))
    var target=Rect2(Vector2(box.get_center().x-available_size/2,box.position.y+36),Vector2.ONE*available_size)
    if p.boss_intro:
        var intro_shift=Vector2(0,-45*pow(1-clampf(p.boss_intro_age/0.55,0,1),3))
        draw_at(g,p,target.get_center()+bob()+intro_shift,target.size,false)
        g.draw_set_transform(intro_shift)
    else:
        if home!=target:home=target;offset=Vector2.ZERO;velocity=Vector2.ZERO;release()
        size=target.size
        g.draw_arc(home.get_center(),size.x*0.35,0,TAU,48,Color(tint,0.13),2)
        if not floating():draw_at(g,p,center(),size,true)
        g.ui_help.offer(Rect2(box.position,Vector2(box.size.x,35)),Art.DATA[id][1],"Click for its themed effect. Drag the emblem and release to snap it back.\n"+p.boss().rule,true)

func draw_at(g,p,at: Vector2,draw_size: Vector2,effects: bool) -> void:
    var id=Art.index(p);var texture=Art.texture(id)
    var pulse=sin(minf(hit_age,0.7)*25)*exp(-hit_age*7)*0.055 if effects else 0.0
    var angle=sin(clock*1.2)*0.018+clampf(offset.x/1000,-0.18,0.18) if effects else sin(clock*1.2)*0.014
    g.draw_set_transform(at.round(),angle)
    g.draw_texture_rect_region(texture,Rect2(-draw_size*(1+pulse)/2,draw_size*(1+pulse)),Art.sources[id])
    g.draw_set_transform(Vector2.ZERO)
    if effects and hit_age<1.1:burst(g,p,at,draw_size.x)
func draw_floating(g,p) -> void:
    if available(p) and floating():draw_at(g,p,center(),size,true)
func burst(g,p,at: Vector2,width: float) -> void:
    var id=Art.index(p);var t=hit_age/1.1;var tint=Color(Art.DATA[id][2]).lightened(0.3)
    var theme=Art.DATA[id][0]
    g.draw_arc(at,width*0.50+t*55,0,TAU,48,Color(tint,(1-t)*0.65),2)
    if not g.gibs_enabled:return
    for i in 18:
        var angle=i*2.399963+serial*0.4
        var point=at+Vector2(cos(angle),sin(angle))*(width*0.48+hit_age*(45+i%5*14))+Vector2(0,hit_age*hit_age*38)
        var color=Color(tint,1-t)
        match theme:
            "taxman":
                g.draw_set_transform(point,0,Vector2(maxf(0.2,absf(sin(clock*10+i))),1))
                g.draw_circle(Vector2.ZERO,4,Color(Color("e9b33f"),1-t));g.draw_line(Vector2(0,-2),Vector2(0,2),Color(Color("fff0cc"),1-t),1)
                g.draw_set_transform(Vector2.ZERO)
            "heartbreaker":preload("res://scripts/card_suits.gd").draw(g,"FIRE",point,6,color)
            "collector","juggler":
                g.draw_set_transform(point,angle+hit_age*3)
                g.draw_rect(Rect2(-4,-6,8,12),Color(Color("fff0cc"),1-t))
                g.draw_rect(Rect2(-1,-2,2,4),color);g.draw_set_transform(Vector2.ZERO)
            "gravekeeper","oathkeeper":g.draw_arc(point,4,0,TAU,8,color,2)
            "gemcutter","usurper":
                g.draw_colored_polygon(PackedVector2Array([point+Vector2(0,-6),point+Vector2(4,2),point+Vector2(-3,4)]),Color(Color("f4cd69") if theme=="usurper" else tint,1-t))
            "briar":g.draw_line(point,point+Vector2(cos(angle),sin(angle))*7,color,2)
            _:g.draw_line(point,point+Vector2(cos(angle),sin(angle))*5,color,2)
