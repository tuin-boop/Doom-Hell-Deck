extends RefCounted
const Roster=preload("res://scripts/monster_families.gd")
const Filter=preload("res://scripts/card_render_filter.gd")
const Paths=preload("res://scripts/joker_rarity_lines.gd")
static var cached={}
static var classic_paper: AtlasTexture
static func tier(level: int) -> int:return 0 if level<2 else 1 if level<4 else 2 if level<7 else 3 if level<10 else 4
static func color(level: int,clock: float=0.0,around: float=0.0) -> Color:
    match tier(level):
        1:return Color("58baff")
        2:return Color("bc77ff")
        3:return Color("ffcc51")
        4:return Color.from_hsv(fposmod(around+clock*0.16,1),0.72,1)
    return Color.TRANSPARENT
static func hand_level(p,shown: Dictionary,index: int) -> int:
    if shown.is_empty() or index not in shown.result.get("scoring",[]) or shown.result.get("score",0)<=0:return 1
    if shown.has("hand_level"):return maxi(1,int(shown.hand_level))
    var owner=int(shown.get("owner",0));var kind=int(shown.result.get("kind",0))
    return maxi(1,int(p.levels[owner][kind]))
static func outline(c: Dictionary,box: Rect2) -> Array:
    var texture: Texture2D=null;var source=Rect2();var radius=4.0
    if Roster.crisp_poker:texture=preload("res://scripts/crisp_poker_face.gd").face(c.rank,c.suit)
    elif Roster.pixel_poker:texture=preload("res://scripts/pixel_poker_face.gd").face(c.rank,c.suit)
    elif Roster.aspecs_poker:
        texture=preload("res://scripts/aspecs_poker_face.gd").face(c.rank,c.suit)
        source=preload("res://scripts/playing_card_layout.gd").source(texture)
    elif Roster.royal_poker:radius=12*box.size.x/142.0
    elif Roster.art_hidden:
        if classic_paper==null:
            classic_paper=AtlasTexture.new();classic_paper.atlas=preload("res://scripts/classic_poker_face.gd").BASES
            classic_paper.region=Rect2(142,0,142,190)
        texture=classic_paper
    if texture!=null and source.size==Vector2.ZERO:source=Rect2(Vector2.ZERO,texture.get_size())
    var key=str(texture.get_instance_id() if texture!=null else 0)+str(source)+str(box)+str(radius)
    if cached.has(key):return cached[key]
    var polygons=[]
    if texture!=null:
        for polygon in Filter.outline(texture,source):
            var points=PackedVector2Array()
            for point in polygon:points.append(box.position+point/source.size*box.size)
            if points.size()>2:polygons.append(points)
    else:
        var points=PackedVector2Array()
        for corner in 4:
            var center=Vector2(box.end.x-radius if corner in [0,1] else box.position.x+radius,box.end.y-radius if corner in [1,2] else box.position.y+radius)
            for step in 9:
                var angle=-PI/2+corner*PI/2+step*PI/16
                points.append(center+Vector2(cos(angle),sin(angle))*radius)
        polygons.append(points)
    var result=[]
    for points in polygons:
        points.append(points[0]);var distances=PackedFloat32Array([0.0])
        for i in range(1,points.size()):distances.append(distances[-1]+points[i].distance_to(points[i-1]))
        if distances[-1]>1:result.append({"points":points,"distances":distances,"length":distances[-1]})
    if cached.size()>256:cached.clear()
    cached[key]=result;return result
static func draw(g,c: Dictionary,box: Rect2,level: int,opacity: float=1.0) -> void:
    var rank=tier(level)
    if rank==0 or opacity<=0:return
    var clock=g.clock;var pulse=0.75+0.25*sin(clock*2+level*0.2)
    var tint=color(level,clock)
    for path in outline(c,box):
        if rank<4:
            g.draw_polyline(path.points,Color(tint,opacity*(0.10+pulse*0.05)),8,true)
            g.draw_polyline(path.points,Color(tint,opacity*0.28),4.5,true)
            g.draw_polyline(path.points,Color(tint,opacity*0.95),2.0+rank*0.12,true)
        else:
            var points=PackedVector2Array();var colors=PackedColorArray();var glow=PackedColorArray()
            for i in 81:
                points.append(Paths.point_at(path,path.length*i/80.0))
                var shade=color(level,clock,i/80.0)
                colors.append(Color(shade,opacity*0.96));glow.append(Color(shade,opacity*0.23))
            g.draw_polyline_colors(points,glow,8,true)
            g.draw_polyline_colors(points,colors,2.5,true)
        var head=fposmod(clock*(0.12+rank*0.018),1)*path.length
        var points=PackedVector2Array();var colors=PackedColorArray()
        for i in 17:
            var at=head-path.length*0.14*(1-i/16.0)
            points.append(Paths.point_at(path,at))
            colors.append(Color(color(level,clock,at/path.length).lerp(Color.WHITE,0.7),opacity*pow(i/16.0,1.8)*0.9))
        g.draw_polyline_colors(points,colors,2.1,true)
