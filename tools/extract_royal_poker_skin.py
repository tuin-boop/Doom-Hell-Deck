"""Extract the supplied contact sheet into a regular runtime atlas and matching back."""
from collections import deque
from pathlib import Path
import sys
import json
import shutil
from PIL import Image, ImageDraw

source = Path(sys.argv[1])
root = Path(__file__).resolve().parents[1]
out = root / 'assets/poker/royal'
out.mkdir(parents=True, exist_ok=True)
im = Image.open(source).convert('RGB')
w, h = im.size
assert (w, h) == (1448, 1086), 'This crop map belongs to the supplied sheet.'
mask = bytearray(w * 766)
pix = im.load()
for y in range(766):
    for x in range(65, w):
        if min(pix[x, y]) > 175:
            mask[y*w+x] = 1
cards = []
queue = deque()
for i in range(len(mask)):
    if not mask[i]:
        continue
    mask[i] = 0
    queue.append(i)
    n, x0, y0, x1, y1 = 0, w, h, 0, 0
    while queue:
        k = queue.popleft()
        y, x = divmod(k, w)
        n += 1
        x0, y0, x1, y1 = min(x0,x), min(y0,y), max(x1,x), max(y1,y)
        for a in (k-1, k+1, k-w, k+w):
            if 0 <= a < len(mask) and mask[a]:
                mask[a] = 0
                queue.append(a)
    if n > 3000:
        cards.append((x0, y0, x1+1, y1+1))
cards.sort(key=lambda box: (box[1]//180, box[0]))
assert len(cards) == 52
shutil.copyfile(source,out/'source-sheet.png')
(out/'regions.json').write_text(json.dumps(cards),encoding='utf-8')

def face(box):
    image = im.crop(box).convert('RGBA').resize((142,190), Image.Resampling.LANCZOS)
    alpha = Image.new('L', image.size)
    ImageDraw.Draw(alpha).rounded_rectangle((0,0,141,189),radius=10,fill=255)
    image.putalpha(alpha)
    return image

atlas = Image.new('RGBA',(142*13,190*4))
for i, box in enumerate(cards):
    atlas.paste(face(box), ((i%13)*142,(i//13)*190))
atlas.save(out/'faces.png',optimize=True)
# The foremost back on the stack, excluding the stack's layered edges/shadow.
face((284,795,448,1029)).save(out/'back.png',optimize=True)
print('Extracted 52 royal faces and matching back:', out)
