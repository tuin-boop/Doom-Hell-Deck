extends RefCounted
## A tiny rigid-body drift: stable per-card phases, no scaling or game RNG.
static func sample(clock: float,uid: int,strength: float=1.0) -> Vector3:
    var phase=fposmod(float(uid)*2.399963,TAU)
    var fade=smoothstep(0.0,0.8,clock)*strength
    return Vector3(sin(clock*1.12+phase)*0.45,sin(clock*1.55+phase)*1.6,sin(clock*1.30+phase+0.7)*0.0065)*fade
