from pathlib import Path
import numpy as np, wave
from scipy.signal import butter,sosfilt
R=Path(__file__).resolve().parents[1]/'assets'/'expedition'
sr=32000; rng=np.random.default_rng(17)
def write(name,v):
 if v.ndim==1:v=np.stack((v,v),1)
 v=v/max(1,np.max(np.abs(v))/.88)
 with wave.open(str(R/(name+'.wav')),'wb') as w:
  w.setnchannels(2);w.setsampwidth(2);w.setframerate(sr);w.writeframes((v*32767).astype(np.int16).tobytes())
# A short rising harmonic field; sound begins when charge starts.
t=np.arange(int(.65*sr))/sr
freq=110+420*(t/.65)**1.4;phase=np.cumsum(freq)*2*np.pi/sr
env=np.minimum(1,t/.09)*np.minimum(1,(.65-t)/.08)
v=.16*(np.sin(phase)+.35*np.sin(phase*2.01)+.15*np.sin(phase*3.1))*env*(.5+.5*t/.65)
write('charge_build',v)
# Heavy electronic pressure release: folded metallic waveform, plunging bass, shaped noise,
# fast high transient and stereo reflections. Original synthesis, not a borrowed sample.
t=np.arange(int(.95*sr))/sr
freq=70+300*np.exp(-t*11);phase=np.cumsum(freq)*2*np.pi/sr
bass=np.sin(phase)*np.exp(-t*6)*.47
harm=np.tanh(2.6*(np.sin(phase*1.83)+.6*np.sin(phase*2.75)))*np.exp(-t*10)*.23
noise=rng.standard_normal(len(t));low=sosfilt(butter(2,[180,2100],btype='bandpass',fs=sr,output='sos'),noise)
grain=np.repeat(noise[::5],5)[:len(t)]
v=(bass+harm+.23*low*np.exp(-t*10)+.12*grain*np.exp(-t*26))*np.minimum(1,t/.002)
def delay(x,s,g):
 n=int(s*sr);return np.pad(x[:-n],(n,0))*g
l=v+delay(v,.078,.18)+delay(v,.174,.12);r=v+delay(v,.104,.22)+delay(v,.21,.1)
write('charge_release',np.stack((l,r),1))
# Anchor confirmation is intentionally soft and non-melodic, distinct from weapon feedback.
t=np.arange(int(.85*sr))/sr
v=np.zeros_like(t)
for f,amp,delay0 in [(220,.06,0),(329.63,.045,.10),(440,.035,.20)]:
 q=np.maximum(0,t-delay0);v+=amp*np.sin(2*np.pi*f*q)*np.minimum(1,q/.025)*np.exp(-q*3.7)*(t>=delay0)
write('anchor',v)
