extends RefCounted
const DECK=preload("res://assets/poker/balatro-deck.png")
const BASES=preload("res://assets/poker/balatro-card-bases.png")
const ROYAL=preload("res://assets/poker/royal/source-sheet.png")
const ROYAL_BACK=preload("res://assets/poker/royal/back.png")
static var royal_regions=JSON.parse_string(FileAccess.get_file_as_string("res://assets/poker/royal/regions.json"))
static var rounded_meshes={}
const CELL=Vector2(142,190)
# Balatro's rows are Hearts, Clubs, Diamonds, Spades; Poker uses S/H/D/C.
const SUIT_ROWS=[3,0,2,1]
static func royal_region(rank: int,suit: int) -> Rect2:
    # Supplied sheet: A,2,...,K, rows Spades/Hearts/Diamonds/Clubs.
    var edges=royal_regions[suit*13+(0 if rank==14 else rank-1)]
    return Rect2(edges[0],edges[1],edges[2]-edges[0],edges[3]-edges[1])

## Shared rounded silhouette with a feathered one-pixel edge. Samples the original
## sheet directly: no enlarged/softened intermediate atlas, or per-card image edits.
static func rounded_mesh(source: Rect2) -> ArrayMesh:
    var key=str(source)
    if rounded_meshes.has(key):return rounded_meshes[key]
    var vertices=PackedVector3Array([Vector3(CELL.x/2,CELL.y/2,0)])
    var colors=PackedColorArray([Color.WHITE])
    var uv=PackedVector2Array([source.get_center()/ROYAL.get_size()])
    var indices=PackedInt32Array()
    var inset=source.grow(-2)
    for ring in 2:
        var edge=0.85 if ring==0 else 0.0
        var radius=12.0-edge
        for corner in 4:
            var center=Vector2(CELL.x-12 if corner in [0,1] else 12,CELL.y-12 if corner in [1,2] else 12)
            for step in 9:
                var angle=(-PI/2+corner*PI/2)+step*PI/16
                var point=center+Vector2(cos(angle),sin(angle))*radius
                vertices.append(Vector3(point.x,point.y,0))
                colors.append(Color(1,1,1,1 if ring==0 else 0))
                uv.append((inset.position+point/CELL*inset.size)/ROYAL.get_size())
    for i in 36:
        var a=1+i;var b=1+(i+1)%36
        indices.append_array(PackedInt32Array([0,a,b,a,a+36,b+36,a,b+36,b]))
    var arrays=[];arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_COLOR]=colors
    arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_INDEX]=indices
    var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    rounded_meshes[key]=mesh
    return mesh

static func draw_royal(g,box: Rect2,source: Rect2,opacity: float=1.0) -> void:
    var transform=Transform2D.IDENTITY.scaled(box.size/CELL)
    transform.origin=box.position
    g.draw_mesh(rounded_mesh(source),preload("res://scripts/card_render_filter.gd").card(ROYAL),transform,Color(1,1,1,opacity))

static func draw_back(g,box: Rect2) -> void:
    draw_royal(g,box,Rect2(284,795,164,234))
static func region(rank: int,suit: int) -> Rect2:
    return Rect2(Vector2(rank-2,SUIT_ROWS[suit])*CELL,CELL)
static func draw_base(g,rect: Rect2,opacity: float=1.0) -> void:
    if preload("res://scripts/monster_families.gd").aspecs_poker:return
    if preload("res://scripts/monster_families.gd").pixel_poker:return
    if preload("res://scripts/monster_families.gd").royal_poker or preload("res://scripts/monster_families.gd").crisp_poker:return
    preload("res://scripts/card_render_filter.gd").region(g,BASES,rect,Rect2(Vector2(142,0),CELL),Color(1,1,1,opacity))
static func draw(g,rank: int,suit: int,size: Vector2,pose: Transform2D,opacity: float=1.0) -> void:
    if preload("res://scripts/monster_families.gd").aspecs_poker:
        preload("res://scripts/aspecs_poker_face.gd").draw(g,rank,suit,size,pose,opacity)
        return
    if preload("res://scripts/monster_families.gd").pixel_poker:
        preload("res://scripts/pixel_poker_face.gd").draw(g,rank,suit,size,pose,opacity)
        return
    if preload("res://scripts/monster_families.gd").crisp_poker:
        preload("res://scripts/crisp_poker_face.gd").draw(g,rank,suit,size,pose,opacity)
        return
    g.draw_set_transform_matrix(pose)
    var royal=preload("res://scripts/monster_families.gd").royal_poker
    if royal:draw_royal(g,Rect2(-size/2,size),royal_region(rank,suit),opacity)
    else:g.draw_texture_rect_region(preload("res://scripts/card_render_filter.gd").card(DECK),Rect2(-size/2,size),region(rank,suit),Color(1,1,1,opacity))
