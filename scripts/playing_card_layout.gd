extends RefCounted
## Shared printed-card margins. Visible artwork, rather than transparent
## padding, is fitted to a fixed portrait baseline above the footer.
static var regions={}
static func source(texture: Texture2D) -> Rect2:
    var key=texture.get_instance_id()
    if not regions.has(key):
        var image=texture.get_image()
        var box=Rect2(Vector2.ZERO,texture.get_size())
        if image!=null:
            if image.is_compressed():image.decompress()
            var used=image.get_used_rect()
            if used.size.x>0 and used.size.y>0:box=Rect2(used)
        regions[key]=box
    return regions[key]
static func geometry(texture: Texture2D,size: Vector2,pixel_art: bool) -> Dictionary:
    var scale=minf(size.x/112.0,size.y/152.0)
    var divider=size.y-28*scale
    var area=Rect2(24*scale,26*scale,size.x-48*scale,divider-32*scale)
    var region=source(texture)
    var fit=minf(area.size.x/region.size.x,area.size.y/region.size.y)
    if pixel_art and fit>=1:fit=floorf(fit)
    var dimensions=(region.size*fit).floor()
    var portrait=Rect2(Vector2(area.get_center().x-dimensions.x/2,area.end.y-dimensions.y).round(),dimensions)
    return {"scale":scale,"divider":divider,"area":area,"source":region,"portrait":portrait,"footer":size.y-10*scale,"bottom_suit":Vector2(size.x-13*scale,size.y-15*scale)}
