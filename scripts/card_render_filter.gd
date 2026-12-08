extends RefCounted
static var enabled=false
static var contours={}
static var meshes={}
# Card artwork always keeps its original sampler. Anti-aliasing belongs to the
# paper silhouette, never to the rank glyphs, pips, or portraits inside it.
static func card(texture: Texture2D) -> Texture2D:return texture
static func apply(viewport: Viewport) -> void:
    if RenderingServer.get_current_rendering_method()!="gl_compatibility":
        viewport.msaa_2d=Viewport.MSAA_4X if enabled else Viewport.MSAA_DISABLED
static func raw(texture: Texture2D) -> Texture2D:
    while texture is CanvasTexture:texture=texture.diffuse_texture
    return texture
static func outline(texture: Texture2D,source: Rect2) -> Array:
    var key=str(texture.get_instance_id())+str(source)
    if not contours.has(key):
        var image=raw(texture).get_image()
        if image==null:return []
        var crop=image.get_region(Rect2i(source))
        var bitmap=BitMap.new();bitmap.create_from_image_alpha(crop,0.5)
        contours[key]=bitmap.opaque_to_polygons(Rect2i(Vector2i.ZERO,crop.get_size()),0.65)
    return contours[key]
static func mesh(texture: Texture2D,source: Rect2,size: Vector2) -> ArrayMesh:
    var key=str(texture.get_instance_id())+str(source)+str(size.round())
    if meshes.has(key):return meshes[key]
    var vertices=PackedVector3Array();var uv=PackedVector2Array();var colors=PackedColorArray();var indices=PackedInt32Array()
    var scale=size/source.size
    for polygon in outline(texture,source):
        if polygon.size()<3:continue
        var area=0.0
        for i in polygon.size():area+=polygon[i].cross(polygon[(i+1)%polygon.size()])
        var core=PackedVector2Array();var outer=PackedVector2Array()
        for i in polygon.size():
            var before=(polygon[i]-polygon[(i-1+polygon.size())%polygon.size()])*scale
            var after=(polygon[(i+1)%polygon.size()]-polygon[i])*scale
            var n1=Vector2(before.y,-before.x).normalized()*signf(area)
            var n2=Vector2(after.y,-after.x).normalized()*signf(area)
            var normal=(n1+n2).normalized()
            var inset=normal*minf(1.3,0.65/maxf(0.5,normal.dot(n2)))
            core.append(polygon[i]*scale-inset);outer.append(polygon[i]*scale+inset)
        var triangles=Geometry2D.triangulate_polygon(core)
        if triangles.is_empty():continue
        var start=vertices.size()
        for i in core.size():
            vertices.append(Vector3(core[i].x,core[i].y,0));colors.append(Color.WHITE)
            uv.append((source.position+core[i]/scale)/texture.get_size())
        for index in triangles:indices.append(start+index)
        # Outer vertices reuse the opaque inner UV, so only alpha fades across
        # the 1.3 screen-pixel fringe. The print itself stays nearest sampled.
        for i in core.size():
            vertices.append(Vector3(outer[i].x,outer[i].y,0));colors.append(Color(1,1,1,0))
            uv.append((source.position+core[i]/scale)/texture.get_size())
        for i in core.size():
            var a=start+i;var b=start+(i+1)%core.size();var n=core.size()
            indices.append_array(PackedInt32Array([a,b,a+n,b,b+n,a+n]))
    if vertices.is_empty():return null
    var arrays=[];arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_COLOR]=colors;arrays[Mesh.ARRAY_INDEX]=indices
    var result=ArrayMesh.new();result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    if meshes.size()>384:meshes.clear()
    meshes[key]=result;return result
static func region(g,texture: Texture2D,box: Rect2,source: Rect2,tint: Color=Color.WHITE) -> void:
    if enabled:
        var edge=mesh(texture,source,box.size)
        if edge!=null:
            g.draw_mesh(edge,texture,Transform2D(0,box.position),tint);return
    g.draw_texture_rect_region(texture,box,source,tint)
static func face(g,texture: Texture2D,box: Rect2,tint: Color=Color.WHITE) -> void:
    region(g,texture,box,Rect2(Vector2.ZERO,texture.get_size()),tint)
