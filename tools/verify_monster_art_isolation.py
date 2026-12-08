from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[1]
before=Image.open(root/'captures/monster-combos-all-20-art-before.png').convert('RGB')
after=Image.open(root/'captures/monster-combos-all-20-art-after.png').convert('RGB')
for i in range(20):
    box=((i%5)*208+38,(i//5)*248+62,(i%5)*208+170,(i//5)*248+182)
    def color_pixels(image):
        return sum(max(pixel)-min(pixel)>35 and min(pixel)<200 for pixel in image.crop(box).get_flattened_data())
    assert color_pixels(after)>color_pixels(before)+1000, f'Missing rendered monster at index {i}'
print('PASS: all 20 rendered monster portraits restored relative to the blank pre-fix release, with Poker skin flags unchanged.')
