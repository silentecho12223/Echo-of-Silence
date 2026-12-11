"""Original cinematic electronic pressure blast, 48 kHz stereo.
A hard electrical crack, low cannon-body impulse, tearing plasma noise, and space tail.
No samples from existing games or movies."""
import numpy as np
from scipy.signal import butter,sosfilt
from pathlib import Path
import wave
SR=48000
rng=np.random.default_rng(8360)
def noise(x,lo,hi):
 return sosfilt(butter(2,[lo,hi],btype='bandpass',fs=SR,output='sos'),rng.normal(0,1,len(x)))
def phase(f,t):return 2*np.pi*np.cumsum(f)/SR
t=np.arange(int(.82*SR))/SR
# Impulsive compressed air and electrical arc. All envelopes fade smoothly.
a=np.minimum(t/.0025,1)
boom=.75*np.sin(phase(42+73*np.exp(-t*13),t))*np.exp(-t*9)*a
boom+=.25*np.sin(phase(87+96*np.exp(-t*18),t))*np.exp(-t*16)*a
thump=.85*noise(t,36,440)*np.exp(-t*15)*a
crack=1.25*noise(t,380,5700)*np.exp(-t*49)*a
arc=.45*noise(t,800,5800)*np.exp(-t*11)*(1-np.exp(-t*130))
# A synthetic, descending, unstable metallic discharge rather than a pure laser whistle.
ph=phase(105+260*np.exp(-t*16),t)
plasma=(.14*np.sin(ph+.85*np.exp(-t*10)*np.sin(ph*2.8))+.075*np.sin(ph*1.98))*np.exp(-t*13)*a
y=boom+thump+crack+arc+plasma
y=np.tanh(y*1.3)
y*=np.minimum((.82-t)/.085,1)
def delayed(s,delay):
 k=int(delay*SR);v=np.zeros_like(s);v[k:]=s[:-k];return v
left=y+.18*delayed(y,.075)+.10*delayed(y,.149)
right=y*.95+.20*delayed(y,.098)+.09*delayed(y,.182)
out=np.column_stack([left,right]);out*=.85/np.max(np.abs(out))
p=Path(__file__).resolve().parents[1]/'assets'/'shot.wav'
with wave.open(str(p),'wb') as w:w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR);w.writeframes(np.asarray(out*32767,dtype='<i2').tobytes())
print('Cannon',len(out)/SR,'seconds, peak',np.abs(out).max(),'RMS',np.sqrt(np.mean(out*out)))
