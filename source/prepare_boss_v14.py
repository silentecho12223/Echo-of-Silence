from pathlib import Path
from PIL import Image
import numpy as np
from scipy.ndimage import label,binary_propagation
import ast
R=Path(__file__).resolve().parents[1]
tree=ast.parse((R/'source/prepare_art_v12.py').read_text())
for node in tree.body:
 if isinstance(node,ast.FunctionDef) and node.name in ('extract','place'):
  exec(compile(ast.Module(body=[node],type_ignores=[]),'<extract>','exec'))
im=Image.open(R/'reference/Custodian-v14.png')
folder=R/'assets/boss';folder.mkdir(exist_ok=True)
for i in range(8):
 p=extract(im,i%4,i//4)
 # Shared width scale; maintain height variation rather than inflate crouch.
 scale=760/max(p.width,1)
 p=p.resize((760,round(p.height*scale)),Image.Resampling.NEAREST)
 out=Image.new('RGBA',(840,520));out.alpha_composite(p,((840-p.width)//2,520-p.height-4));out.save(folder/f'boss_{i}.png')
