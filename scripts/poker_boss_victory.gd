extends RefCounted
const DURATION=3.25
const BURST=1.05
const CENTER=Vector2(855,420)
const PARTICLE_COLORS=[Color("f3c76f"),Color("6cdbec"),Color("ac83eb"),Color("f5e9d8")]
const Art=preload("res://scripts/boss_emblems.gd")
const CUES=[
    {"at":0.0,"key":"BL_cardFan2","db":-12,"pitch":0.8},
    {"at":0.68,"key":"BL_foil1","db":-14,"pitch":1.25},
    {"at":1.05,"key":"FX_heavy_impact","db":-7,"pitch":0.75},
    {"at":1.05,"key":"BL_magic_crumple","db":-12,"pitch":0.8},
    {"at":1.35,"key":"FX_victory","db":-12,"pitch":1.0},
    {"at":1.35,"key":"BL_gold_seal","db":-11,"pitch":1.0}
]
static func queue_remaining(p) -> void:
    for cue in CUES:
        if cue.at+0.001>=p.boss_defeat_age:p.queue_sound(cue.key,maxf(0,cue.at-p.boss_defeat_age),cue.db,cue.pitch)
static func begin(p) -> void:
    p.boss_defeat_age=0;p.shuffle_age=p.SHUFFLE_TIME;p.result_age=0;p.income_sound_count=0
    var clock=p.boss_chatter.float_age if p.boss_chatter!=null else p.age
    p.result.victory_origin=p.boss_emblem.center().round() if p.boss_emblem.home.has_area() else Vector2(1264,158)
    p.sound_cues.clear();queue_remaining(p)
static func sprite_pose(p) -> Transform2D:
    var t=clampf(p.boss_defeat_age/0.8,0,1)
    var eased=1-pow(1-t,3)
    var start=p.result.get("victory_origin",Vector2(1264,160))
    var pos=start.lerp(CENTER,eased)+Vector2(0,-sin(t*PI)*95)
    var charge=clampf((p.boss_defeat_age-0.8)/(BURST-0.8),0,1)
    pos+=Vector2(sin(p.boss_defeat_age*78)*charge*7,sin(p.boss_defeat_age*61)*charge*5)
    return Transform2D(sin(t*PI)*0.45,pos)
static func draw(g,p) -> void:
    var v=p.View;var age=p.boss_defeat_age
    g.ui_help.reset()
    v.count_boxes(g,p);v.side_panel(g,p);v.joker_rows(g,p)
    if not p.pending.is_empty() or not p.outgoing.is_empty():v.table(g,p)
    v.hand(g,p)
    g.draw_rect(Rect2(0,0,1440,940),Color(0.015,0.012,0.035,smoothstep(0,0.45,age)*0.78))
    var id=Art.index(p);var pixel=Art.texture(id);var source=Art.sources[id]
    if age<BURST:
        var pose=sprite_pose(p)
        var t=clampf(age/0.8,0,1);var charge=clampf((age-0.8)/(BURST-0.8),0,1)
        var start=p.result.get("victory_origin",Vector2(1264,160))
        for i in 12:
            var life=float(i)/12
            var at=start.lerp(pose.origin,life)+Vector2(0,-sin(life*PI)*45)
            g.draw_circle(at,3+life*9,Color(0.64,0.48,1,life*0.18))
        for i in 3:g.draw_arc(pose.origin,90+i*18+charge*25,age*2+i,age*2+i+TAU*0.83,48,Color(0.8,0.64,1,0.15+charge*0.15),2)
        var size=Vector2.ONE*192*(1+smoothstep(0,1,t)*0.45+charge*0.28)
        g.draw_set_transform_matrix(pose)
        g.draw_texture_rect_region(pixel,Rect2(-size/2,size),source,Color.WHITE.lerp(Color(2,1.7,2.4),charge))
        g.draw_set_transform(Vector2.ZERO)
    else:
        var boom=age-BURST
        var flash=exp(-boom*16)
        g.draw_rect(Rect2(0,0,1440,940),Color(1,0.88,1,flash*0.40))
        var glow=exp(-boom*5)
        for i in 4:g.draw_circle(CENTER,65+i*20+boom*100,Color(0.65,0.39,1,glow*0.13))
        var star=PackedVector2Array()
        for i in 32:
            var angle=i*TAU/32;var radius=(100 if i%2==0 else 40)*(1+boom*2)
            star.append(CENTER+Vector2(cos(angle),sin(angle))*radius)
        g.draw_colored_polygon(star,Color(1,0.78,0.30,glow*0.85))
        g.draw_circle(CENTER,28+boom*30,Color(1,0.96,1,glow))
        for i in 3:
            var t=clampf((boom-i*0.07)/0.82,0,1)
            if t<=0 or t>=1:continue
            g.draw_arc(CENTER,30+t*(285+i*60),0,TAU,64,Color(v.GOLD if i==0 else v.CYAN if i==1 else Color("aa83ec"),(1-t)*0.9),maxf(1,9*(1-t)))
        if g.gibs_enabled:
            for i in 84:
                var angle=i*2.399963+(p.stage%7)*0.17
                var velocity=110+fposmod(i*73.7,390)
                var life=clampf(boom/(0.85+fposmod(i*0.37,0.95)),0,1)
                var at=CENTER+Vector2(cos(angle),sin(angle))*velocity*boom+Vector2(0,boom*boom*100)
                var color=PARTICLE_COLORS[i%4]
                var size=(3+i%5)*(1-life*0.7)
                g.draw_rect(Rect2(at,Vector2.ONE*size),Color(color,1-life))
        for i in 16:
            var angle=i*TAU/16
            var extent=25+boom*235
            g.draw_line(CENTER+Vector2(cos(angle),sin(angle))*extent*0.62,CENTER+Vector2(cos(angle),sin(angle))*extent,Color(v.GOLD,exp(-boom*5)),4)
    if age>=1.35:
        var reveal=clampf((age-1.35)/0.4,0,1)
        var pop=1+sin(reveal*PI)*0.13
        v.centered(g,Vector2(855,443-28*(1-smoothstep(0,1,reveal))),"BOSS DEFEATED!",roundi(77*pop),Color(v.GOLD,reveal),1050)
        v.centered(g,Vector2(855,502),p.boss().name+" HAS FALLEN",26,Color(v.CYAN,reveal),1000)
        v.centered(g,Vector2(855,549),"STAGE %d CLEARED / +$8 GOLD" % p.stage,29,Color(v.INK,reveal),1000)
    v.overlays(g,p)
