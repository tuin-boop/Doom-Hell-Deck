extends Node
const Speech=preload("res://scripts/ogre_speech.gd")
const LINES=["Your cards. My rules.","Was that strategy, or a lucky twitch?","Keep counting. I enjoy the suspense.","That hand could use a little courage.","You cannot bluff a royal decree.","A bold move. Was it intentional?","I expected cards. You brought excuses.","My rules make excellent company.","Another hand? How ambitious.","That almost looked like a plan.","The suspense is worth more than your chips.","Careful. Confidence costs extra."]
const BLOCKED=["Read the rule, little card wizard.","Zero points. Even I saw that coming.","My decree has defeated your fingers."]
const BIG=["That actually dented my pride!","Rude! Those were my hit points.","All right. You have my attention."]
var game
var speech=Speech.new()
var rng=RandomNumberGenerator.new()
var bag=[]
var last_index=-1
var line="Your cards. My rules."
var serial=0
var last_token=""
var reaction_age=99.0
var float_age=0.0
func _ready() -> void:
    rng.randomize();speech.name="BeholderSpeech";add_child(speech)
    speech.player.volume_db=-17
    game.poker.boss_chatter=self
func reset() -> void:
    speech.suspend();last_token="";reaction_age=99;line="Your cards. My rules."
func react(p,points: int) -> void:
    var token="%d:%d:%d" % [p.stage,p.round_number,p.plays[0]]
    if token==last_token:return
    last_token=token;serial+=1;reaction_age=0
    if points<=0:line=BLOCKED[rng.randi_range(0,BLOCKED.size()-1)]
    elif points>=p.boss_target/2:line=BIG[rng.randi_range(0,BIG.size()-1)]
    else:
        if bag.is_empty():
            for i in LINES.size():bag.append(i)
            for i in range(bag.size()-1,0,-1):
                var j=rng.randi_range(0,i);var saved=bag[i];bag[i]=bag[j];bag[j]=saved
            if bag[-1]==last_index:
                var saved=bag[0];bag[0]=bag[-1];bag[-1]=saved
        last_index=bag.pop_back();line=LINES[last_index]
func showing() -> bool:
    var p=game.poker
    return game.modal=="poker" and p.solo_boss and p.phase in ["play","counting"] and not p.boss_intro and not p.paused and not p.help_open and not p.confirm_new and not p.details_held and p.details_slide<0.01
func _process(delta: float) -> void:
    if game==null:return
    if showing():
        float_age+=delta;reaction_age+=delta
        if reaction_age<4.8:speech.present("beholder:"+str(serial),line,delta,0.04)
        else:speech.suspend()
    else:speech.suspend()
func visible_characters() -> int:
    if reaction_age>=4.8:return line.length()
    return speech.count_for("beholder:"+str(serial),line)
