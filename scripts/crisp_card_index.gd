extends RefCounted
const GLYPHS={
"2":["01110","10001","00001","00010","00100","01000","11111"],
"3":["11110","00001","00001","01110","00001","00001","11110"],
"4":["00010","00110","01010","10010","11111","00010","00010"],
"5":["11111","10000","10000","11110","00001","00001","11110"],
"6":["01110","10000","10000","11110","10001","10001","01110"],
"7":["11111","00001","00010","00100","01000","01000","01000"],
"8":["01110","10001","10001","01110","10001","10001","01110"],
"9":["01110","10001","10001","01111","00001","00001","01110"],
"1":["00100","01100","00100","00100","00100","00100","01110"],
"0":["01110","10001","10011","10101","11001","10001","01110"],
"A":["01110","10001","10001","11111","10001","10001","10001"],
"J":["00111","00010","00010","00010","10010","10010","01100"],
"Q":["01110","10001","10001","10001","10101","10010","01101"],
"K":["10001","10010","10100","11000","10100","10010","10001"]}
const UNIT=1.35
static var glyphs={}
static func texture(character: String) -> Texture2D:
    if not glyphs.has(character):
        var image=Image.create(5,7,false,Image.FORMAT_RGBA8)
        for y in 7:
            for x in 5:
                if GLYPHS[character][y][x]=="1":image.set_pixel(x,y,Color.WHITE)
        glyphs[character]=preload("res://scripts/crisp_poker_face.gd").sharp(ImageTexture.create_from_image(image))
    return glyphs[character]

static func draw(g,rank: int,suit: int,size: Vector2,pose: Transform2D,opacity: float=1.0) -> void:
    var local=Transform2D.IDENTITY.scaled(size/Vector2(57,79));local.origin=-size/2
    var rules=preload("res://scripts/poker_rules.gd")
    var label=rules.rank_name(rank)
    var ink=Color(Color("b52d34") if suit in [1,2] else Color("131718"),opacity)
    for flipped in [false,true]:
        var corner=Transform2D(PI,Vector2(57,79)) if flipped else Transform2D.IDENTITY
        g.draw_set_transform_matrix(pose*local*corner)
        # Clear only the index strip; keep every central pip and the card silhouette.
        g.draw_rect(Rect2(3,2,17 if rank==10 else 10,11),Color(1,1,1,opacity))
        g.draw_rect(Rect2(3,12,9,11),Color(1,1,1,opacity))
        for i in label.length():
            g.draw_texture_rect(preload("res://scripts/card_render_filter.gd").card(texture(label[i])),Rect2(4+i*6*UNIT,3,5*UNIT,7*UNIT),false,ink)
        preload("res://scripts/card_suits.gd").draw(g,rules.SUIT_TYPES[suit],Vector2(7.5,18),7,ink)
    g.draw_set_transform_matrix(pose)
