import numpy as np, wave
from scipy.signal import butter,sosfilt
from pathlib import Path
rng=np.random.default_rng(1987)
sr=32000;n=int(sr*.67);t=np.arange(n)/sr
# Sample-and-hold cartridge-like excitation, pitched downward in discrete steps.
freq=95+570*np.exp(-t*17)
freq=np.round(freq/22)*22
ph=2*np.pi*np.cumsum(freq)/sr
pulse=(np.sin(ph)+.34*np.sin(2*ph)+.19*np.sin(3*ph))*np.exp(-t*12)
sub=np.sin(2*np.pi*np.cumsum(43+100*np.exp(-t*23))/sr)*np.exp(-t*17)
noise=np.repeat(rng.uniform(-1,1,(n+3)//4),4)[:n]
crunch=sosfilt(butter(2,[280,5500],fs=sr,btype='bandpass',output='sos'),noise)
y=np.tanh((pulse*.78+sub*.85+crunch*1.3*np.exp(-t*24))*1.9)
y*=np.minimum(t/.0015,1)*np.minimum((.67-t)/.06,1)
y=np.round(y*127)/127
def delay(x,s):k=int(sr*s);return np.r_[np.zeros(k),x[:-k]]
z=np.column_stack([y+.23*delay(y,.069)+.13*delay(y,.147),y*.94+.25*delay(y,.091)+.12*delay(y,.183)])
z*=.88/abs(z).max()
with wave.open(str(Path(__file__).resolve().parents[1]/'assets/shot.wav'),'wb') as w:
 w.setparams((2,2,sr,0,'NONE','not compressed'));w.writeframes((z*32767).astype('<i2').tobytes())
print('retro cannon',len(z)/sr,'peak',abs(z).max(),'RMS',np.sqrt(np.mean(z*z)))
