extends RefCounted
const Identity=preload("res://scripts/fantasy_opponents.gd")
const PATHS={"GOBLIN":"res://assets/rivals/goblins.png","ORC":"res://assets/rivals/orcs.png","OGRE":"res://assets/rivals/ogres.png","DUELIST":"res://assets/rivals/duelists.png"}
# Turn selected asymmetric faces inward when displayed on the right.
const FLIP={"GOBLIN":[0,5,12],"ORC":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15],"OGRE":[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15],"DUELIST":[10]}
const EXTRA_GUESTS={16:"res://assets/rivals/elise.png",17:"res://assets/rivals/clara.png",18:"res://assets/rivals/piper.png",19:"res://assets/rivals/tuin.png",20:"res://assets/rivals/freya.png",21:"res://assets/rivals/riley.png",22:"res://assets/rivals/karen.png"}
const BOX=Rect2(1124,26,280,254)
static var sheets={}
static var tiles={}
static func choice(p) -> Dictionary:
    var race=Identity.race(p.opponent)
    var index=posmod(hash(str(p.shop_seed)+":"+p.opponent+":"+str(p.stage)),16)
    if race=="DUELIST":index=maxi(0,Identity.GUEST_NAMES.find(p.opponent.trim_suffix(" THE DUELIST")))
    return {"race":race,"index":index,"flip":index in FLIP[race]}
static func texture(race: String,index: int) -> Texture2D:
    var key=race+str(index)
    if race=="DUELIST" and EXTRA_GUESTS.has(index):
        if not tiles.has(key):
            var image=Image.load_from_file(EXTRA_GUESTS[index])
            if image==null or image.is_empty():push_error("Cannot load guest portrait: "+str(index));return null
            tiles[key]=ImageTexture.create_from_image(image)
        return tiles[key]
    if not tiles.has(key):
        if not sheets.has(race):
            var image=Image.new()
            var status=image.load(PATHS[race])
            if status!=OK or image.is_empty():
                push_error("Cannot load rival portraits: "+PATHS[race]);return null
            sheets[race]=ImageTexture.create_from_image(image)
        var atlas=AtlasTexture.new();atlas.atlas=sheets[race]
        atlas.region=Rect2((index%4)*64,int(index/4)*64,64,64);atlas.filter_clip=true
        tiles[key]=atlas
    return tiles[key]
static func draw(g,p) -> void:
    if p.solo_boss or p.phase not in ["play","counting"]:return
    var v=p.View;var pick=choice(p);var tint=Identity.color(p.opponent)
    var chatter=p.rival_chatter;var clock=p.age if chatter==null else chatter.clock
    v.UI.panel(g,BOX,Color("132b2c"),tint.darkened(0.3))
    g.draw_rect(BOX.grow(-6),Color(tint,0.16),false,1)
    v.centered(g,Vector2(BOX.get_center().x,53),p.opponent,20,tint,254)
    var bob=sin(clock*1.6+pick.index)*2
    var talking=chatter!=null and chatter.talking()
    var tilt=sin(clock*17)*0.012 if talking else 0.0
    var center=Vector2(1264,125+bob)
    g.draw_set_transform(center,tilt,Vector2(-1 if pick.flip else 1,1))
    var portrait=texture(pick.race,pick.index)
    if portrait!=null:
        var scale=maxf(1,floorf(minf(140.0/portrait.get_width(),140.0/portrait.get_height())))
        var size=portrait.get_size()*scale
        g.draw_texture_rect(portrait,Rect2(-size/2-Vector2(0,maxf(0,(size.y-132)/2)),size),false)
    g.draw_set_transform(Vector2.ZERO)
    g.draw_line(Vector2(1140,195),Vector2(1388,195),Color(tint,0.22),1)
    if chatter!=null and chatter.visible_line():
        var visible=chatter.speech.count_for(chatter.message_key(),chatter.line)
        var rows=chatter.Speech.wrapped_lines(g.font,chatter.line,244,18)
        for i in mini(3,rows.size()):
            var row=rows[i];v.text(g,Vector2(1142,217+i*23),row.text.left(maxi(0,visible-row.start)),18,v.INK)
    else:v.centered(g,Vector2(1264,235),"WATCHING YOUR CARDS...",15,v.MUTED,246)
