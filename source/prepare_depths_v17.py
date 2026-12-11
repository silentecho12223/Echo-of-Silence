from pathlib import Path
from PIL import Image,ImageDraw,ImageEnhance
import numpy as np, math, wave
R=Path(__file__).resolve().parents[1];D=R/'assets/expedition';D.mkdir(exist_ok=True)
a=Image.open(R/'reference/Depths_Background_Atlas.png').convert('RGB')
for i,n in enumerate(['cistern','gallery','archive']):
 im=a.crop((0,round(i*a.height/3)+2,a.width,round((i+1)*a.height/3)-2))
 im.save(D/f'{n}.png')
# Tiny, original biomechanical glider; sculpted polygon pixel clusters with articulated fins.
for i in range(12):
 im=Image.new('RGBA',(128,88));d=ImageDraw.Draw(im)
 f=math.sin(i*math.tau/12);g=math.cos(i*math.tau/12)
 # flowing membrane behind body: layered articulated facets
 for sign in [-1,1]:
  tip=(int(64+sign*(48+5*g)),int(39-15*f))
  root=(64+sign*10,41);q=(64+sign*30,int(54+8*f))
  d.polygon([root,(64+sign*24,22),tip,q,(64+sign*9,57)],fill='#142e36',outline='#476470')
  d.polygon([root,(64+sign*22,29),tip,(64+sign*29,44)],fill='#365b61')
  d.line([root,(64+sign*25,30),tip],fill='#83a1a0',width=2)
  d.line([root,q,tip],fill='#50777c',width=2)
  for k in range(4):d.line([(64+sign*(11+k*7),42),(64+sign*(16+k*7),48-int(f*5))],fill='#27494f',width=2)
 # armored shell, ventral fins, sensor.
 d.polygon([(45,36),(51,23),(65,17),(79,24),(86,37),(84,51),(75,59),(67,66),(56,62),(44,51)],fill='#20333f',outline='#8aa3a3')
 d.polygon([(50,36),(55,25),(65,23),(74,28),(79,37),(73,36),(65,32),(56,37)],fill='#779293')
 d.polygon([(47,41),(56,36),(64,43),(73,37),(82,42),(77,52),(66,59),(53,53)],fill='#3c5962')
 d.polygon([(57,45),(65,40),(73,45),(70,54),(62,56),(56,51)],fill='#172833',outline='#54747b')
 d.polygon([(60,46),(65,43),(70,46),(68,51),(62,51)],fill='#d59e62')
 d.point((65,46),fill='#f9d999')
 for s in [-1,1]:
  d.line([(64+s*8,58),(64+s*14,69),(64+s*11,79+round(g*3))],fill='#698f8d',width=2)
  d.point((64+s*11,78+round(g*3)),fill='#c1d7c8')
 im.save(D/f'drifter_{i:02d}.png')
# Original 48s ambient texture designed as a quiet change from the shore melody, no copied notes.
sr=32000;T=48;n=sr*T;t=np.arange(n)/sr
rng=np.random.default_rng(17)
# Harmonic cycles align to the loop; sparse metallic notes, stereo delay, warm distant drone.
m=np.zeros(n)
for freq,amp,ph in [(55,.13,.3),(82.5,.06,1.2),(110,.035,.6),(164.5,.026,1.7),(220,.014,2.1)]:
 f=round(freq*T)/T
 m+=amp*np.sin(2*np.pi*f*t+ph)*(0.55+.45*np.sin(2*np.pi*t/24+ph)**2)
for at,f in [(1.4,293.66),(8.4,349.23),(15.8,261.63),(23.5,220),(31.8,329.63),(39,293.66),(44.5,196)]:
 length=7;tt=np.arange(int(length*sr))/sr
 e=(1-np.exp(-tt*10))*np.exp(-tt*.58)
 q=(np.sin(2*np.pi*f*tt)+.21*np.sin(2*np.pi*f*2.001*tt)+.07*np.sin(2*np.pi*f*3.012*tt))*e*.07
 ids=(np.arange(len(q))+int(at*sr))%n
 np.add.at(m,ids,q)
# circular reverb maintains an exact loop at the boundary
l=m+.22*np.roll(m,int(sr*.31))+.12*np.roll(m,int(sr*.73))
r=m+.21*np.roll(m,int(sr*.46))+.10*np.roll(m,int(sr*1.11))
st=np.stack([l,r],axis=1);st=st/max(.7,np.max(np.abs(st)))*.8
with wave.open(str(D/'depths.wav'),'wb') as w:w.setnchannels(2);w.setsampwidth(2);w.setframerate(sr);w.writeframes(np.int16(st*32767).tobytes())
