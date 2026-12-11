"""Original musical cues. Smooth envelopes, loop-safe delay; no borrowed samples."""
from pathlib import Path
import numpy as np,wave
from scipy.signal import butter,sosfilt
P=Path(__file__).resolve().parents[1]/'assets'/'expedition'
sr=24000
rng=np.random.default_rng(18)
def write(name,data):
 data=np.asarray(data)
 if data.ndim==1:data=np.column_stack((data,data))
 data=np.clip(data,-.84,.84)
 with wave.open(str(P/(name+'.wav')),'wb') as f:
  f.setparams((2,2,sr,0,'NONE','not compressed'));f.writeframes((data*32767).astype('<i2').tobytes())
def score(name,roots,step,boss=False):
 dur=len(roots)*step;z=np.zeros((round(dur*sr),2))
 def note(at,length,midi,amp,voice,pan=0):
  n=round(length*sr);x=np.arange(n)/sr;f=440*2**((midi-69)/12)
  ph=2*np.pi*f*x
  if voice=='pad':
   y=(np.sin(ph)+.20*np.sin(ph*1.003)+.12*np.sin(ph*2)+.08*np.sin(ph*3.01))
   env=np.minimum(1,x/.36)*np.minimum(1,(length-x)/.42)
  elif voice=='bell':
   y=np.sin(ph+1.4*np.exp(-x*4)*np.sin(ph*2.013))+.14*np.sin(ph*3.55)
   env=np.minimum(1,x/.016)*np.exp(-x*2.1)*np.minimum(1,(length-x)/.15)
  else:
   y=.77*np.sin(ph)+.23*np.sin(ph*2)+.12*np.sin(ph*3)
   env=np.minimum(1,x/.01)*np.exp(-x*5)*np.minimum(1,(length-x)/.08)
  y*=amp*env;i=(np.arange(n)+round(at*sr))%len(z)
  np.add.at(z[:,0],i,y*(1-pan*.35));np.add.at(z[:,1],i,y*(1+pan*.35))
 for i,root in enumerate(roots):
  at=i*step
  for j,d in enumerate([0,7,12,19] if not boss else [0,7,12]):note(at,step+.5,root+d,.053 if j else .08,'pad',(-1)**j*.4)
  if boss:
   for j in range(8):
    note(at+j*step/8,.68,root-12,.15 if j in (0,4) else .07,'bass')
    if j%2==0:note(at+j*step/8+.11,1.05,root+[19,15,17,14][j//2],.071,'bell',(-1)**j*.55)
   for j in [0,3,6]:note(at+j*step/8,.35,root-5,.085,'bass')
  else:
   for j,d in enumerate([19,22,24,19]):note(at+.23+j*step/4,2.7,root+d,.047,'bell',(-1)**j*.6)
   if i%2==0:note(at+step*.64,2.2,root+29,.018,'bell',.8)
 # loop-compatible stereo echo, SNES-like restrained bandlimited tone
 dry=z.copy()
 for delay,g in [(.155,.17),(.271,.12),(.44,.06)]:
  for ch in [0,1]:z[:,ch]+=g*np.roll(dry[:,1-ch],round(delay*sr))
 z=sosfilt(butter(2,6500,fs=sr,output='sos'),z,axis=0)
 z*=.75/max(.75,np.max(abs(z)))
 # Match the loop seam without shortening the musical measure; distribute the
 # correction over two 30ms ramps to avoid an abrupt click or hard fade.
 n=round(.03*sr);mid=(z[0]+z[-1])/2
 r=(.5+.5*np.cos(np.linspace(0,np.pi,n)))[:,None]
 first_delta=mid-z[0];last_delta=mid-z[-1]
 z[:n]+=r*first_delta;z[-n:]+=r[::-1]*last_delta
 write(name,z)
score('pressure_score',[38,41,34,36,38,33,34,36],4,True)
score('restored_score',[41,45,43,38,41,48,43,40],5)
t=np.arange(int(.065*sr))/sr
p=2*np.pi*(690*t+1200*t*t)
y=.052*(np.sin(p)+.17*np.sin(p*2.02))*np.minimum(t/.005,1)*np.exp(-t*66)*np.minimum((.065-t)/.015,1)
write('text_tick',y)
