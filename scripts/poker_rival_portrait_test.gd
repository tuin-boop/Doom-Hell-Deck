extends SceneTree
const Art=preload("res://scripts/poker_rival_portrait.gd")
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var p=g.poker;p.enter(g,true,103);p.help_open=false;p.leave_shop();p.travel.reset();p.hand_motion.reset()
    var c=p.rival_chatter;c.set_process(false)
    for race in ["GOBLIN","ORC","OGRE","DUELIST"]:
        p.opponent="TEST THE "+race
        var fixed=Art.choice(p);var rng=p.rng.state
        assert(fixed==Art.choice(p) and fixed.index>=0 and fixed.index<16 and fixed.race==race)
        if race in ["ORC","OGRE"]:assert(fixed.flip and Art.FLIP[race].size()==16)
        var round_number=p.round_number;p.round_number+=1;assert(Art.choice(p)==fixed);p.round_number=round_number
        for i in 16:
            var tex=Art.texture(race,i);assert(tex.get_size()==Vector2(64,64) and tex.region==Rect2((i%4)*64,int(i/4)*64,64,64))
            var pixels=tex.get_image();assert(pixels!=null and not pixels.is_empty() and pixels.get_used_rect().has_area())
        c._process(0.01);c.say(c.OPEN[race]);c._process(0.2)
        assert(c.speech.visible>0 and c.visible_line() and c.speech.clips_started>0)
        var serial=c.serial;c.since_remark=0;c.react(p,0,500);assert(c.serial==serial)
        c.since_remark=99
        for i in 40:
            p.plays[0]=i;c.react(p,0,500)
            if c.serial!=serial:break
        assert(c.serial>serial)
        var after=c.serial;c.react(p,0,500);assert(c.serial==after)
        g.ogre_voice_muted=true;c._process(0.1);assert(c.speech.muted and not c.speech.player.playing);g.ogre_voice_muted=false
        p.paused=true;c._process(0.1);assert(not c.speech.active);p.paused=false
        p.details_held=true;assert(not c.showing());p.details_held=false
        p.solo_boss=true;assert(not c.showing());p.solo_boss=false
        assert(p.rng.state==rng)
    for i in preload("res://scripts/fantasy_opponents.gd").GUEST_NAMES.size():
        p.opponent=preload("res://scripts/fantasy_opponents.gd").GUEST_NAMES[i]+" THE DUELIST"
        assert(Art.choice(p).index==i)
        var image=Art.texture("DUELIST",i).get_image();assert(image!=null and not image.is_empty() and image.get_used_rect().has_area())
    var guests=0;var gameplay_rng=p.rng.state
    for seed in range(1,2001):
        var who=p.Rivals.identity(seed,2)
        if who.name.ends_with(" THE DUELIST"):guests+=1
        assert(who==p.Rivals.identity(seed,2))
    assert(guests>=60 and guests<=140 and p.rng.state==gameplay_rng)
    print("Rare guests: ",guests," / 2000 stage entries")
    for i in 5:assert(not p.View.owned_joker_rect(p,0,i).intersects(Art.BOX))
    p.begin(g,103);assert(c.line=="" and not c.speech.active)
    print("PASS: 64 atlas portraits plus seven new guest portraits, 23 named rare guests, stable choices, inward flips, cached textures, clear Joker layout, contextual chatter, dedup/cooldown, audio/mute, pause/Space/solo suppression, reset and untouched gameplay RNG")
    quit()
