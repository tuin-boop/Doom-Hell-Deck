"""Decode original frames; finish with tools/prepare_smooth_terminator.gd."""
from pathlib import Path
from PIL import Image
import shutil
root = Path(__file__).resolve().parents[1]
source = Path(r'C:/Users/pvand/Downloads/Cyborggezicht met pulserend rood oog.gif')
backup = root/'art/originals/terminator-animation'
backup.mkdir(parents=True, exist_ok=True)
shutil.copy2(source, backup/source.name)
shutil.copy2(root/'assets/jokers/terminator.png', backup/'terminator-static.png')
folder = backup/'source-frames'
folder.mkdir(parents=True, exist_ok=True)
gif=Image.open(source)
lines=[f'[gd_resource type="AnimatedTexture" load_steps={gif.n_frames+1} format=3]', '']
durations=[]
for i in range(gif.n_frames):
    gif.seek(i)
    gif.convert('RGBA').save(folder/f'{i:02}.png', optimize=True)
    durations.append(gif.info.get('duration',150)/1000)
    lines.append(f'[ext_resource type="Texture2D" path="res://assets/jokers/terminator_animation/{i:02}.png" id="{i+1}"]')
lines+=['', '[resource]', f'frames = {gif.n_frames}', 'speed_scale = 1.0']
for i in range(gif.n_frames):
    lines += [f'frame_{i}/texture = ExtResource("{i+1}")',f'frame_{i}/duration = {durations[i]}']
(root/'assets/jokers/terminator.tres').write_text('\n'.join(lines)+'\n')
print(f'{gif.n_frames} source frames; original timing and backups preserved')
print('Next: Godot --headless --path . --script tools/prepare_smooth_terminator.gd, then --editor --import')
