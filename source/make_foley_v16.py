"""Original synthetic wet step, dry stone step, and Custodian charge. No borrowed samples."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
from scipy.io.wavfile import write
R=Path(__file__).resolve().parents[1]/'assets'
sr=32000
rng=np.random.default_rng(1803)
def noise(t,lo,hi):
 return sosfilt(butter(2,[lo,hi],fs=sr,btype='bandpass',output='sos'),rng.normal(0,1,len(t)))
def render(name,x):
 x=np.asarray(x);x*=np.minimum(1,np.arange(len(x))/60);x*=np.minimum(1,np.arange(len(x))[::-1]/160)
 x=.74*x/max(.74,np.max(np.abs(x)));write(R/f'{name}.wav',sr,np.int16(x*32767))
for name,wet in [('step',True),('step_stone',False)]:
 t=np.arange(int(sr*.19))/sr
 thud=np.sin(2*np.pi*(100*t-36*t*t))*np.exp(-t*41)*.50
 grit=noise(t,180,1400)*np.exp(-t*34)*.42
 alloy=(np.sin(2*np.pi*690*t)+.3*np.sin(2*np.pi*1030*t))*np.exp(-t*86)*.11
 spray=noise(t,1200,6200)*np.exp(-t*17)*.26 if wet else noise(t,500,2800)*np.exp(-t*37)*.18
 render(name,thud+grit+alloy+spray)
t=np.arange(int(sr*.82))/sr
env=np.sin(np.pi*np.minimum(t/.82,1))**1.4
phase=2*np.pi*(64*t+48*t*t)
charge=(.42*np.sin(phase)+.17*np.sin(phase*1.51)+.15*np.sin(phase*3.01))*env
charge+=noise(t,320,2100)*env*.10
render('custodian_charge',charge)
