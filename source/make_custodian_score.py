import numpy as np,wave
from pathlib import Path
sr=24000;dur=32;t=np.arange(sr*dur)/sr
z=np.zeros((len(t),2));rng=np.random.default_rng(12)
# Original slow ritual pulse, broken minor harmony and sparse bell motif.
def note(start,length,midi,amp,kind):
 k=int(start*sr);n=min(int(length*sr),len(t)-k);x=np.arange(n)/sr;f=440*2**((midi-69)/12)
 if kind==0:
  y=(np.sin(2*np.pi*f*x)+.24*np.sin(2*np.pi*f*2*x))*np.exp(-x*3.2)
 else:
  y=(np.sin(2*np.pi*f*x)+.17*np.sin(2*np.pi*f*1.005*x)+.13*np.sin(2*np.pi*f*3*x))*np.minimum(x/.45,1)*np.minimum((length-x)/.8,1)
 y*=np.minimum(x/.015,1)*amp
 z[k:k+n,0]+=y;z[k:k+n,1]+=y*.92
for j,root in enumerate([38,34,41,36,38,34,41,33]):
 for m in [root,root+7,root+12]:note(j*4,4,m,.065,1)
 for i in range(8):note(j*4+i*.5,.42,root-12,.13 if i%4==0 else .07,0)
 for i,m in enumerate([root+19,root+15,root+17]):note(j*4+.25+i*1.1,1.3,m,.06,0)
for ch,delay in [(0,.155),(1,.215)]:z[:,ch]+=.24*np.roll(z[:,1-ch],int(sr*delay))
z*=.71/max(abs(z).max(),.71)
with wave.open(str(Path(__file__).resolve().parents[1]/'assets/custodian_music.wav'),'wb') as w:w.setparams((2,2,sr,0,'NONE','not compressed'));w.writeframes((z*32767).astype('<i2').tobytes())
