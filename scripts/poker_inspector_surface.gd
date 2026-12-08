extends Node
class QuietHelp:
    extends RefCounted
    func offer(_box,_heading,_body,_above=false):pass
class Pane:
    extends Node2D
    var game
    var poker
    var section="deck"
    var ui_help=QuietHelp.new()
    var button_sound_regions=[]
    var render_count=0
    func _get(property):return game.get(property) if game!=null else null
    func _draw():
        if game==null:return
        render_count+=1
        button_sound_regions.clear()
        if section=="deck":preload("res://scripts/poker_deck_view.gd").draw(self,poker,false,false)
        else:poker.View.rules_drawer(self,poker)
var panes={}
var warm_age=0.1
func _process(delta: float) -> void:
    warm_age+=delta
    if warm_age<0.1:return
    warm_age=0
    var g=get_parent().get_parent()
    if g.modal!="poker":return
    var p=g.poker
    # Prepare the static pages while the player is choosing, before Space is
    # pressed. Do not add preparation work to counting or card travel.
    if p.phase=="shop" or p.can_act():
        rules(g,p)
        deck(g,p)
# Render static inspector contents only when their data changes. Sliding the
# resulting textures leaves the main canvas free to animate at display speed.
func surface(g,p,section: String,box: Rect2,key: String) -> Texture2D:
    if not panes.has(section):
        var viewport=SubViewport.new();viewport.size=Vector2i(box.size*2)
        viewport.disable_3d=true;viewport.transparent_bg=true
        viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
        var pane=Pane.new();pane.game=g;pane.poker=p;pane.section=section
        pane.scale=Vector2.ONE*2;pane.position=-box.position*2
        viewport.add_child(pane);add_child(viewport)
        var texture=CanvasTexture.new();texture.diffuse_texture=viewport.get_texture()
        texture.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
        panes[section]={"view":viewport,"pane":pane,"texture":texture,"key":""}
    var entry=panes[section]
    preload("res://scripts/card_render_filter.gd").apply(entry.view)
    if entry.key!=key:
        entry.key=key;entry.pane.game=g;entry.pane.poker=p
        entry.view.render_target_update_mode=SubViewport.UPDATE_ONCE
        entry.pane.queue_redraw()
    return entry.texture
func deck(g,p) -> Texture2D:
    return surface(g,p,"deck",Rect2(285,24,690,850),str(hash([p.decks[0],p.piles[0],p.hands[0].size(),p.deck_full,g.card_antialiasing,g.font.get_instance_id()])))
func rules(g,p) -> Texture2D:
    return surface(g,p,"rules",Rect2(995,24,425,850),str([p.boss_id,p.levels[0],g.card_antialiasing,g.font.get_instance_id()]))
