extends Node
const Speech=preload("res://scripts/ogre_speech.gd")
const OPEN={"DUELIST":["My lucky ribbon is ready!", "Good luck! I still plan to win.", "Cute cards. Serious strategy.", "Let us make this a fun duel!"],"GOBLIN":["My lucky socks say I win.","No refunds on lost chips.","Try to keep up, tall one.","I counted these. Mostly."],"ORC":["Cards first. Boasting later.","Bring your strongest hand.","A good fight needs a good rival.","Let the cards do the talking."],"OGRE":["Big hands. Tiny cards.","I practiced counting. Twice.","Winner gets the snacks.","These cards smell expensive."]}
const OWN={"DUELIST":["A little sparkle, a lot of chips!", "That hand gets a gold star.", "Practice makes perfect!", "Your turn. Surprise me!"],"GOBLIN":["That's called goblin economics.","All part of my very legal plan.","Small goblin. Big ambitions.","Those chips look better over here."],"ORC":["Now that is a proper hand.","A clean hit. Your move.","Strength and a little patience.","Still plenty of fight left."],"OGRE":["I did the number thing!","Tiny cards, mighty thump.","Ogre arithmetic. Very advanced.","That deserves a snack."]}
const PLAYER={"DUELIST":["Ooh, nicely played!", "Okay, now you have my attention.", "I saved a little luck for later.", "You make a fun rival!"],"GOBLIN":["Suspiciously competent, that.","I was saving that luck!","I'm not worried. That's my thinking face.","Fine. That was a clever one."],"ORC":["A worthy move. I respect that.","You make this a good fight.","One hand does not win a battle.","I'll answer that with cards."],"OGRE":["Your cards are being loud.","I was about to do that!","That made my counting finger tired.","Good hand. Still my snacks."]}
var game
var speech=Speech.new()
var rng=RandomNumberGenerator.new()
var clock=0.0
var elapsed=99.0
var since_remark=99.0
var serial=0
var round_key=""
var line=""
var previous=""
var token=""
func _ready() -> void:
    rng.randomize();speech.name="RivalSpeech";add_child(speech);speech.player.volume_db=-20
    game.poker.rival_chatter=self
func reset() -> void:
    speech.suspend();elapsed=99;since_remark=99;round_key="";line="";token=""
func showing() -> bool:
    var p=game.poker
    return game.modal=="poker" and not p.solo_boss and p.phase in ["play","counting"] and not p.paused and not p.help_open and not p.confirm_new and not p.details_held and p.details_slide<0.01 and not p.is_shuffling()
func message_key() -> String:return "rival:"+str(serial)
func visible_line() -> bool:return line!="" and elapsed<5.5
func talking() -> bool:return visible_line() and speech.visible<line.length()
func say(pool: Array) -> void:
    var available=pool.filter(func(value):return value!=previous)
    line=available[rng.randi_range(0,available.size()-1)]
    previous=line;serial+=1;elapsed=0;since_remark=0
func react(p,owner: int,_points: int) -> void:
    if p.solo_boss or not showing():return
    var next="%d:%d:%d:%d" % [p.stage,p.round_number,owner,p.plays[owner]]
    if next==token:return
    token=next
    if since_remark<9 or rng.randf()>0.55:return
    var race=preload("res://scripts/fantasy_opponents.gd").race(p.opponent)
    say(OWN[race] if owner==1 else PLAYER[race])
func _process(delta: float) -> void:
    if game==null:return
    if not showing():speech.suspend();return
    clock+=delta;elapsed+=delta;since_remark+=delta
    var p=game.poker
    var key=str(p.shop_seed)+":"+p.opponent+":"+str(p.stage)+":"+str(p.round_number)
    if key!=round_key:
        round_key=key;token="";elapsed=99;speech.suspend()
        if rng.randf()<0.7:say(OPEN[preload("res://scripts/fantasy_opponents.gd").race(p.opponent)])
    speech.set_muted(game.ogre_voice_muted)
    if visible_line():speech.present(message_key(),line,delta,0.08)
    else:speech.suspend()
