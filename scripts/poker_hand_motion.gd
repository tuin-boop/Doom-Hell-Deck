extends RefCounted
## Cosmetic positions follow stable card identities, never hand indices.
var entries={}
var idle_clock=0.0
const Idle=preload("res://scripts/poker_idle_motion.gd")
const DURATION=0.34

func reset() -> void:entries.clear();idle_clock=0.0

func position(entry: Dictionary) -> Vector2:
    var t=clampf(entry.age/entry.duration,0,1)
    var eased=t*t*(3-2*t)
    return entry.from.lerp(entry.to,eased)+Vector2(0,-sin(t*PI)*entry.arc)

func tilt(entry: Dictionary) -> float:
    var t=clampf(entry.age/entry.duration,0,1)
    return lerpf(entry.get("from_angle",0),entry.get("to_angle",0),smoothstep(0,1,t))+sin(t*PI)*clampf((entry.to.x-entry.from.x)/600,-0.035,0.035)

func sync(p, sorting: bool=false, instant: bool=false) -> void:
    var alive={}
    for i in p.hands[0].size():
        var uid=p.hands[0][i].uid
        alive[uid]=true
        var target=p.View.hand_rect(i,p.hands[0].size(),i in p.selected).position
        var target_angle=p.View.hand_angle(i,p.hands[0].size(),i in p.selected)
        if not entries.has(uid):
            entries[uid]={"from":target+Vector2(0,35),"to":target,"age":0.0,"duration":0.32+i*0.018,"arc":0.0,"from_angle":target_angle,"to_angle":target_angle}
        elif entries[uid].to!=target or entries[uid].get("to_angle",0)!=target_angle:
            var start=position(entries[uid])
            var start_angle=tilt(entries[uid])
            entries[uid]={"from":start,"to":target,"age":0.0,"duration":0.48 if sorting else DURATION,"arc":minf(24,absf(start.x-target.x)*0.07) if sorting else 0.0,"from_angle":start_angle,"to_angle":target_angle}
        if instant:entries[uid].age=entries[uid].duration
    for uid in entries.keys():
        if not alive.has(uid):entries.erase(uid)

func tick(p, delta: float) -> void:
    idle_clock+=maxf(0,delta)
    sync(p)
    for uid in entries:entries[uid].age+=maxf(0,delta)

func rect(p, index: int) -> Rect2:
    var uid=p.hands[0][index].uid
    var fallback=p.View.hand_rect(index,p.hands[0].size(),index in p.selected)
    var box=Rect2(position(entries[uid]),fallback.size) if entries.has(uid) else fallback
    var drift=idle(p,index)
    box.position+=Vector2(drift.x,drift.y)
    return box

func idle(p,index: int) -> Vector3:
    if p.dragging and index in p.selected:return Vector3.ZERO
    var entry=entries.get(p.hands[0][index].uid,{})
    var settled=1.0 if entry.is_empty() else smoothstep(0.65,1.0,clampf(entry.age/entry.duration,0,1))
    return Idle.sample(idle_clock,p.hands[0][index].uid,settled*(0.6 if index in p.selected else 1.0))

func angle(p,index: int) -> float:
    var entry=entries.get(p.hands[0][index].uid,{})
    return (p.View.hand_angle(index,p.hands[0].size(),index in p.selected) if entry.is_empty() else tilt(entry))+idle(p,index).z

func return_drag(p) -> void:
    for i in p.selected.size():
        var index=p.selected[i]
        var uid=p.hands[0][index].uid
        var target=p.View.hand_rect(index,p.hands[0].size(),true).position
        entries[uid]={"from":p.drag_position+Vector2(i*25,-90),"to":target,"age":0.0,"duration":0.28,"arc":0.0,"from_angle":angle(p,index),"to_angle":p.View.hand_angle(index,p.hands[0].size(),true)}
