extends SceneTree
const Face=preload("res://scripts/classic_poker_face.gd")
func _initialize():
    assert(Face.DECK.get_size()==Vector2(1846,760))
    var seen={}
    var image=Face.DECK.get_image()
    for suit in 4:
        for rank in range(2,15):
            var region=Face.region(rank,suit)
            assert(Rect2(Vector2.ZERO,Face.DECK.get_size()).encloses(region))
            assert(not seen.has(region));seen[region]=true
            assert(image.get_region(Rect2i(region)).get_used_rect().has_area())
    assert(seen.size()==52)
    assert(Face.region(2,1).position==Vector2.ZERO)
    assert(Face.region(14,0).position==Vector2(1704,570))
    assert(Face.region(11,2).position==Vector2(1278,380))
    var paper=Face.BASES.get_image().get_pixel(213,95)
    assert(paper.a>0.99 and paper.r>0.95 and paper.g>0.95 and paper.b>0.95)
    print("PASS: all 52 original Balatro atlas faces, exact rank/suit mapping, nonempty artwork and white card base")
    quit()
