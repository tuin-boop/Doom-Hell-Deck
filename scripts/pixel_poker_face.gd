extends RefCounted
const Crisp=preload("res://scripts/crisp_poker_face.gd")
const BACK_FILES=["back1","back2","back3","back4","back5","back6","back-s1","back-s2","back-h1","back-h2","back-d1","back-d2","back-c1","back-c2"]
const BACK_NAMES=["DESIGN 1","DESIGN 2","DESIGN 3","DESIGN 4","DESIGN 5","DESIGN 6","SPADES I","SPADES II","HEARTS I","HEARTS II","DIAMONDS I","DIAMONDS II","CLUBS I","CLUBS II"]
static var faces={}
static var backs={}
static func face(rank: int,suit: int) -> Texture2D:
    var key=rank*4+suit
    if not faces.has(key):
        var name={11:"j",12:"q",13:"k",14:"a"}.get(rank,str(rank))
        faces[key]=Crisp.sharp(load("res://assets/poker/pixelcards/%s%s.png" % [["s","h","d","c"][suit],name]))
    return faces[key]
static func back_texture(index: int) -> Texture2D:
    index=clampi(index,0,13)
    if not backs.has(index):backs[index]=Crisp.sharp(load("res://assets/poker/pixelcards/"+BACK_FILES[index]+".png"))
    return backs[index]
static func draw(g,rank: int,suit: int,size: Vector2,pose: Transform2D,opacity: float=1.0) -> void:
    g.draw_set_transform_matrix(pose)
    preload("res://scripts/card_render_filter.gd").face(g,face(rank,suit),Rect2(-size/2,size),Color(1,1,1,opacity))
static func back(g,box: Rect2) -> void:
    preload("res://scripts/card_render_filter.gd").face(g,back_texture(preload("res://scripts/monster_families.gd").pixel_back),box)
