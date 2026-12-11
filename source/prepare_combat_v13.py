"""Rebuild only corrected horizontal combat frames, retaining the approved v12 art elsewhere."""
from pathlib import Path
from PIL import Image,ImageDraw
import ast
import numpy as np
from scipy.ndimage import binary_propagation,label
R=Path(__file__).resolve().parents[1]
F=R/'reference'
folder=R/'assets/combat_v12'
# Reuse the existing native sprite extraction, not the old flawed batch.
tree=ast.parse((R/'source/prepare_art_v12.py').read_text())
for node in tree.body:
    if isinstance(node,ast.FunctionDef) and node.name in ('extract','place','extract_rows'):
        exec(compile(ast.Module(body=[node],type_ignores=[]),'<extract>','exec'))
# Corrected source cell selections, after visual inspection.
air=Image.open(F/'Sentinel-held-air-fire-v13.png')
for i in (0,1,3):
    p=place(extract(air,i,1),[249,224,235,248][i],(400,320),.60,12)
    p.save(folder/f'air_fire_{i}.png')
run=Image.open(F/'Sentinel-runfire-idle-v13.png')
p=place(extract_rows(run,3,1,3),238,(400,320),.61,3)
p.save(folder/'run_fire_14.png')
# No blended silhouettes: use checked neighboring keyframes for the suspect interpolants.
for dest,src in [(13,12),(15,14)]:
    Image.open(folder/f'run_fire_{src}.png').save(folder/f'run_fire_{dest}.png')
