extends RefCounted
static var cache={}
static func lines(font: Font,value: String,width: float,size: int) -> Array[String]:
    var key=str(font.get_instance_id())+":"+str(width)+":"+str(size)+":"+value
    if cache.has(key):return cache[key]
    var rows: Array[String]=[]
    for paragraph in value.split("\n"):
        var line=""
        for word in paragraph.split(" "):
            var candidate=word if line.is_empty() else line+" "+word
            if not line.is_empty() and font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
                rows.append(line);line=word
            else:line=candidate
        rows.append(line)
    if cache.size()>=512:cache.erase(cache.keys()[0])
    cache[key]=rows
    return rows
