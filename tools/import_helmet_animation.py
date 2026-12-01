"""Decode the supplied GIF unchanged; Godot handles scaling and blue-key removal."""
from pathlib import Path
from PIL import Image
import shutil

root = Path(__file__).resolve().parents[1]
source = Path(r'C:/Users/pvand/Downloads/Geanimeerde helmblik-animatie.gif')
backup = root / 'art/originals/helmet-glance'
backup.mkdir(parents=True, exist_ok=True)
shutil.copy2(source, backup / source.name)
shutil.copy2(root / 'assets/jokers/helmet_doomguy.tres', backup / 'helmet_doomguy-before.tres')
folder = root / 'assets/jokers/helmet_glance'
folder.mkdir(exist_ok=True)
gif = Image.open(source)
durations = []
for i in range(gif.n_frames):
    gif.seek(i)
    gif.convert('RGBA').save(folder / f'{i:02}.png', optimize=True)
    durations.append(gif.info.get('duration', 100) / 1000)
order = list(range(gif.n_frames)) + list(range(gif.n_frames - 2, 0, -1))
lines = [f'[gd_resource type="AnimatedTexture" load_steps={gif.n_frames + 1} format=3]', '']
for i in range(gif.n_frames):
    lines.append(f'[ext_resource type="Texture2D" path="res://assets/jokers/helmet_glance/{i:02}.png" id="{i+1}"]')
lines += ['', '[resource]', f'frames = {len(order)}', 'speed_scale = 1.0']
for n, i in enumerate(order):
    lines += [f'frame_{n}/texture = ExtResource("{i+1}")', f'frame_{n}/duration = {durations[i]}']
(root / 'assets/jokers/helmet_doomguy.tres').write_text('\n'.join(lines) + '\n')
print(f'{gif.n_frames} unique frames, {len(order)} ping-pong steps; original preserved.')
