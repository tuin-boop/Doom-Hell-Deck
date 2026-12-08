extends RefCounted
const DATA=[
    ["gatekeeper","THE GATEKEEPER","668ca6","BL_gold_seal"],
    ["gravekeeper","THE GRAVEKEEPER","87918c","BL_foil1"],
    ["heartbreaker","THE HEARTBREAKER","d94358","BL_glass1"],
    ["collector","THE COLLECTOR","d87b35","BL_cardFan2"],
    ["oathkeeper","THE OATHKEEPER","329d9a","BL_gold_seal"],
    ["taxman","THE TAXMAN","d6a333","BL_coin3"],
    ["usurper","THE USURPER","9459c7","BL_glass1"],
    ["juggler","THE JUGGLER","526de0","BL_card3"],
    ["gemcutter","THE GEMCUTTER","bb326e","BL_glass1"],
    ["briar","THE BRIAR","549844","BL_crumple1"]]
static var textures={}
static var sources={}
static func index(p) -> int:return p.Solo.decree(p.stage) if p.solo_boss else clampi(p.boss_id,0,9)
static func texture(id: int) -> Texture2D:
    if not textures.has(id):
        var image=Image.load_from_file("res://assets/bosses/emblems/"+DATA[id][0]+".png")
        assert(image!=null and not image.is_empty())
        sources[id]=Rect2(image.get_used_rect())
        textures[id]=preload("res://scripts/crisp_poker_face.gd").sharp(ImageTexture.create_from_image(image))
    return textures[id]
