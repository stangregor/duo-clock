# Draws the default placeholder wallpaper (a simple desert) into web/wallpaper/.
# Needs: pip install numpy pillow
import numpy as np
from PIL import Image
W,H=2853,2007
rng=np.random.default_rng(7)  # draws the default wallpaper: python3 scripts/make-wallpaper.py
x=np.arange(W)
def noise1d(n, oct=6, seed=0):
    r=np.random.default_rng(seed); out=np.zeros(n)
    for o in range(oct):
        k=2**o*3; pts=r.uniform(-1,1,k+2)
        out+=np.interp(np.linspace(0,k+1,n),np.arange(k+2),pts)/(1.6**o)
    return out
def ridge(base, amp, seed, peakx=0.52):
    n=noise1d(W,7,seed)
    hump=np.exp(-((x/W-peakx)/0.28)**2)
    return base - amp*hump - 0.035*H*n
def make(day):
    y=np.arange(H)[:,None]/H
    if day:
        top=np.array([138,166,196]); hor=np.array([233,214,190])
    else:
        top=np.array([18,24,48]); hor=np.array([120,92,110])
    t=np.clip(y/0.5,0,1)**1.2
    img=np.empty((H,W,3)); 
    for c in range(3): img[:,:,c]=top[c]*(1-t[:,0:1])+hor[c]*t[:,0:1]
    if not day:
        s=rng.random((H,W))>0.9993; img[s & (np.arange(H)[:,None]<H*0.45)]=[230,230,240]
    layers=[(0.47,0.075,1,(150,128,108),(70,62,78)),(0.52,0.06,2,(118,98,82),(52,46,60)),(0.58,0.05,3,(88,72,60),(38,34,46))]
    for base,amp,seed,cd,cn in layers:
        r=ridge(base*H,amp*H,seed)
        mask=np.arange(H)[:,None]>=r[None,:]
        img[mask]=cd if day else cn
    # dunes
    d=0.72*H-0.14*H*((x/W-0.5)*2)**2 - 0.012*H*np.sin(x/W*7)
    m=np.arange(H)[:,None]>=d[None,:]
    yy=(np.arange(H)[:,None]-d[None,:])/H
    sand=np.array([226,208,182]) if day else np.array([96,84,98])
    shade=np.clip(1-yy*0.6,0.6,1)
    ripple=1+0.03*np.sin(np.arange(H)[:,None]*0.9+x[None,:]*0.02)
    for c in range(3): img[:,:,c]=np.where(m, sand[c]*shade*ripple, img[:,:,c])
    return Image.fromarray(np.clip(img,0,255).astype(np.uint8))
for day,n in [(1,'light'),(0,'dark')]:
    make(day).save(f'{__import__("os").path.dirname(__file__)}/../web/wallpaper/{n}.png')
