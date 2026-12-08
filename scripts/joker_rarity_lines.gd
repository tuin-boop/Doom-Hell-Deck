extends RefCounted
const TIERS={"RARE":1,"EPIC":2,"LEGENDARY":3,"MYTHIC":4}
const COLORS={"RARE":Color("a45cce"),"EPIC":Color("db7547"),"LEGENDARY":Color("c68f25"),"MYTHIC":Color("dd4b8c")}
static var paths={}
static func borders(box: Rect2,texture: Texture2D) -> Array:
    var key=str(box)+str(texture.get_instance_id() if texture!=null else 0)
    if paths.has(key):return paths[key]
    var polygons=[]
    if texture!=null:
        var source=Rect2(Vector2.ZERO,texture.get_size())
        for polygon in preload("res://scripts/card_render_filter.gd").outline(texture,source):
            var points=PackedVector2Array()
            for point in polygon:points.append(box.position+point/texture.get_size()*box.size)
            if points.size()>2:polygons.append(points)
    else:
        var points=PackedVector2Array();var radius=minf(8,box.size.x*0.06)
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
    if paths.size()>256:paths.clear()
    paths[key]=result;return result
static func point_at(path: Dictionary,distance: float) -> Vector2:
    distance=fposmod(distance,path.length)
    var lo=0;var hi=path.distances.size()-1
    while hi-lo>1:
        var mid=(lo+hi)/2
        if path.distances[mid]<=distance:lo=mid
        else:hi=mid
    var span=path.distances[hi]-path.distances[lo]
    return path.points[lo].lerp(path.points[hi],(distance-path.distances[lo])/maxf(0.001,span))
static func draw(g,box: Rect2,rarity: String,texture: Texture2D=null) -> void:
    if not TIERS.has(rarity) or box.size.x<80:return
    var tier=TIERS[rarity];var color=COLORS[rarity];var age=g.clock
    var pulse=0.65+0.35*sin(age*2.2+tier)
    for path in borders(box.grow(-0.5),texture):
        # Continuous rarity rim with a restrained glow; leave the print visible.
        g.draw_polyline(path.points,Color(color,0.07+pulse*0.035),6,true)
        g.draw_polyline(path.points,Color(color,0.17+pulse*0.06),3,true)
        g.draw_polyline(path.points,Color(color,0.75+pulse*0.17),1.25,true)
        var head=fposmod(age*(0.12+tier*0.015)+tier*0.19,1.0)*path.length
        var trail=path.length*(0.12+tier*0.015)
        var points=PackedVector2Array();var colors=PackedColorArray();var glow=PackedColorArray()
        for i in 25:
            var strength=pow(i/24.0,1.7)
            points.append(point_at(path,head-trail*(1-i/24.0)))
            colors.append(Color(color.lerp(Color.WHITE,0.7),strength*0.95))
            glow.append(Color(color,strength*0.25))
        g.draw_polyline_colors(points,glow,4,true)
        g.draw_polyline_colors(points,colors,1.6,true)
