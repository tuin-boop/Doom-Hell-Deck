extends RefCounted
const BACK_NAMES=["RED","LATTICE","BLUE"]
const BACKS=[preload("res://assets/poker/crisp/card_back_1.png"),preload("res://assets/poker/crisp/card_back_2.png"),preload("res://assets/poker/crisp/card_back_3.png")]
static var prints={}
static var faces={}
static func sharp(texture: Texture2D) -> CanvasTexture:
    var key=texture.get_instance_id()
    if not prints.has(key):
        var print=CanvasTexture.new();print.diffuse_texture=texture
        print.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
        print.texture_repeat=CanvasItem.TEXTURE_REPEAT_DISABLED
        prints[key]=print
    return prints[key]
static func face(rank: int,suit: int) -> Texture2D:
    var key=rank*4+suit
    if not faces.has(key):
        var name={11:"jack",12:"queen",13:"king",14:"ace"}.get(rank,str(rank))
        faces[key]=sharp(load("res://assets/poker/crisp/%s_of_%s.png" % [name,["spades","hearts","diamonds","clubs"][suit]]))
    return faces[key]
static func draw(g,rank: int,suit: int,size: Vector2,pose: Transform2D,opacity: float=1.0) -> void:
    if rank in [11,12,13]:
        preload("res://scripts/crisp_king_face.gd").draw(g,face(rank,suit),suit,size,pose,opacity,rank)
        return
    g.draw_set_transform_matrix(pose)
    preload("res://scripts/card_render_filter.gd").face(g,face(rank,suit),Rect2(-size/2,size),Color(1,1,1,opacity))
    preload("res://scripts/crisp_card_index.gd").draw(g,rank,suit,size,pose,opacity)
static func back(g,box: Rect2) -> void:
    preload("res://scripts/card_render_filter.gd").face(g,sharp(BACKS[preload("res://scripts/monster_families.gd").crisp_back]),box)
