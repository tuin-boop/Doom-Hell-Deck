"""Import the supplied Wildling GIF without changing pixels, timing or alignment."""
from pathlib import Path
import shutil
import sys
from PIL import Image, ImageSequence

root = Path(__file__).resolve().parents[1]
source = Path(sys.argv[1]) if len(sys.argv) > 1 else root / 'art/originals/wildling/original-animation.gif'
backup = root / 'art/originals/wildling'
backup.mkdir(parents=True, exist_ok=True)
(backup / '.gdignore').touch()
original = backup / 'original-animation.gif'
if source.resolve() != original.resolve():
    shutil.copy2(source, original)
frames, durations = [], []
for frame in ImageSequence.Iterator(Image.open(original)):
    frames.append(frame.convert('RGBA').copy())
    durations.append(frame.info.get('duration', 150) / 1000)
boxes = [frame.getbbox() for frame in frames]
bounds = (min(b[0] for b in boxes), min(b[1] for b in boxes),
          max(b[2] for b in boxes), max(b[3] for b in boxes))
folder = root / 'assets/jokers/wildling_animation'
folder.mkdir(exist_ok=True)
unique, indices = {}, []
for frame in frames:
    frame = frame.crop(bounds)
    key = frame.tobytes()
    if key not in unique:
        unique[key] = len(unique)
        frame.save(folder / f'{unique[key]:02d}.png')
    indices.append(unique[key])
lines = [f'[gd_resource type="AnimatedTexture" load_steps={len(unique)+1} format=3]', '']
for i in range(len(unique)):
    lines.append(f'[ext_resource type="Texture2D" path="res://assets/jokers/wildling_animation/{i:02d}.png" id="{i+1}"]')
lines += ['', '[resource]', f'frames = {len(frames)}', 'speed_scale = 1.0']
for i, frame in enumerate(indices):
    lines += [f'frame_{i}/texture = ExtResource("{frame+1}")', f'frame_{i}/duration = {durations[i]:.3f}']
(root / 'assets/jokers/wildling.tres').write_text('\n'.join(lines) + '\n')
print(f'Imported {len(frames)} frames using {len(unique)} unique textures; shared bounds {bounds}')
