"""Muni 60 mm motor screen. Python 3 + NumPy + SciPy. Run: python motor.py
Air-core magnetoquasistatic filament integration, NOT FEA, not validated hardware.
Mean over initial rotor angle; RMS current drive. SI internally.
Model context: https://muni.works/research/vision
Induction reference: https://www.ocw.mit.edu/courses/6-685-electric-machines-fall-2013/0de9b020130c619030b631311d920070_MIT6_685F13_chapter8.pdf
"""
import numpy as np
from scipy.spatial.distance import cdist
from functools import lru_cache
import json,sys
pi=np.pi
rho=1.724e-8*(1+.00393*40) # assumed 60 C
q=24 # bars
a,b=.010,.026 # cage ring center lines
W=.0016 # radial bar width
Wr=.002 # ring width
th=.00014 # one 140 micron conducting sheet
ncoil=9
w=.00034 # 340 um track
layers=np.array([0,.00028,.00072,.001])
ns=384 if '--fine' in sys.argv else 192
quad=2 if '--fine' in sys.argv else 1
def edges(ri,ro,ti,to):
    # wedge loop; midpoints & line elements. Angular half width at both ends.
    def line(x,y):
        N=int(np.ceil(abs(y-x)/.00072))*quad
        return np.linspace(x,y,N+1)[:-1]
    def arc(r,t):
        return r*np.exp(1j*np.linspace(-t,t,int(np.ceil(2*r*abs(t)/.00072))*quad+1)[:-1])
    x=ri*np.exp(-1j*ti); y=ro*np.exp(-1j*to)
    pts=np.r_[line(x,y),arc(ro,to),line(y.conjugate(),x.conjugate()),arc(ri,-ti)]
    return .5*(pts+np.roll(pts,-1)),np.roll(pts,-1)-pts
def turns():
    # 9 nested closed loops approximate the spiral; alternate layers mirror and connect in series.
    for j in range(9):
        ri=.0107+.0005*j; ro=.0257-.0005*j
        ti=pi/9-np.arcsin((.00042+.0005*j)/ri)
        to=pi/9-np.arcsin((.00042+.0005*j)/ro)
        assert ti>0 and to>0
        yield edges(ri,ro,ti,to)
def cat(groups):return tuple(np.concatenate(v) for v in zip(*groups))
st=cat(turns())
cell=edges(a,b,pi/q,pi/q)
rs=3*4*np.sum(abs(st[1]))*rho/(w*.00007)*1.10 # 10% extra end links & vias
def xy(z):return np.c_[z.real,z.imag]
def neumann(loop,other,angle,z):
    # mu0/(4 pi) * integral dl dot dl' / distance
    p,dl=loop; h,dh=other; u=np.exp(1j*angle)
    d2=cdist(xy(p),xy(h*u),'sqeuclidean')
    dots=xy(dl)@xy(dh*u).T
    return 1e-7*sum(np.sum(dots/np.sqrt(d2+g*g)) for g in z)
# Uniform effective-radius approximation to regularize cage self/mutual L.
@lru_cache(None)
def Ls(reg):
    return np.fft.fft([neumann(cell,cell,2*pi*j/q,[reg]) for j in range(q)]).real
@lru_cache(None)
def harmonics(gap):
    mutual=np.array([neumann(st,cell,2*pi*i/ns,layers+gap) for i in range(ns)])
    return np.fft.fft(mutual)/ns
def run(p=3,f=500,rpm=1000,loss=5,gap=.0006,faces=1,thick=th,reg=.00038,detail=False,offset=20,trim=0):
    # e^(j omega t); winding sequence picks n = p mod 9, including backward waves.
    # Angularly averaged rotor reaction, one independent mesh current per cage cell.
    n=np.array([i for i in range(-65,66) if (i-p)%ncoil==0])
    slip=2*pi*(f-n*rpm/60)
    iph=np.sqrt(loss/(3*rs*faces))
    # Two independent current sets or equivalent series connection. Face B
    # rotated mechanically by offset, its local time phasors delayed by p*offset.
    array=1+(faces-1)*np.exp(1j*np.deg2rad((n-p)*offset+trim))
    flux=array*iph*ncoil*harmonics(gap)[n%ns]
    rb=rho*(b-a)/(W*thick)
    r=rho*2*pi*(a+b)/(q*Wr*thick)+2*rb*(1-np.cos(n*2*pi/q))
    L=Ls(reg)[n%q]
    assert np.min(L)>0
    ic=-1j*slip*flux/(r+1j*slip*L)
    heat=q*r*abs(ic)**2
    t=q*n*slip*abs(flux)**2*r/(r*r+(slip*L)**2)
    shaft=t.sum()*rpm*2*pi/60
    air=q*np.real(1j*2*pi*f*ic*np.conj(flux)).sum()
    assert abs(air-shaft-heat.sum())<1e-9
    if detail:
        for k in np.argsort(-abs(t))[:5]:
            print('harmonic',n[k],'uNm',round(t[k]*1e6,4),'cage loss mW',round(heat[k]*1e3,4),'L nH',round(L[k]*1e9,3))
    return np.array([t.sum()*1e6,shaft*1000,heat.sum()*1000,iph])
def pm(B=.20,loss=5):
    # Bz = B cos(6 theta), RMS stator currents aligned for peak mean torque.
    # Area harmonic via boundary integral 1/2 int exp(j p theta) r^2 dtheta.
    z,dz=st
    area=abs(np.sum(.5*np.imag(np.conj(z)*dz)*np.exp(6j*np.angle(z))))
    return 9*6*B*4*area*np.sqrt(loss/(3*rs))/np.sqrt(2)*1e6
def air(rpm,gap,faces=2):
    # Parallel-disk laminar Couette estimate, 0.20 mm per side allowance
    # between conductor centerlines and air. No open-side windage on one face.
    # https://engineering.purdue.edu/~wassgren/teaching/ME30900/Examples/viscosity_11.pdf
    # https://pmc.ncbi.nlm.nih.gov/articles/PMC12824350/table/Tab2/
    return 1e6*faces*pi/2*1.85e-5*(rpm*2*pi/60)*(.029**4-.007**4)/(gap-.0002)
def spin(p=3,f=4000,gap=.0006,faces=2,drag=5,inertia=5e-6,wind=False,**kw):
    # Constant resisting torque (micro-N m); simplified breakaway, not a bearing spec.
    speeds=np.arange(0,10001,50)
    torque=np.array([run(p,f,v,gap=gap,faces=faces,**kw)[0] for v in speeds])
    if wind:torque-=air(speeds,gap,faces)
    def advance(h):
        om=0
        for i in range(round(600/h)):
            rpm=om*60/(2*pi)
            if rpm>=1000:return i*h
            net=np.interp(rpm,speeds,torque)-drag
            if net<=0:return None
            om+=net*1e-6*h/inertia
        return None
    return [advance(.02),advance(.01)]
def sweep():
    return [dict(p=p,f=f,gap=g,faces=s,um=u,results=[run(p,f,rpm,5,g/1000,s,u*1e-6).round(8).tolist() for rpm in range(0,6001,100)])
            for p in (3,6) for f in (100,250,500,1000,2000,4000) for g in (.35,.6,1.2) for s in (1,2) for u in (70,140)]
if __name__=='__main__':
    if '--json' in sys.argv:
        print(json.dumps(dict(r=rs,pm=pm(),sweep=sweep()),separators=(',',':')))
        quit()
    print('phase resistance',rs,'PM uNm 0.2T',pm())
    print('p, Hz, rpm: uNm, shaft mW, cage mW, Arms')
    for p in (6,3):
        for f in (100,250,500,1000,2000,4000):
            for rpm in (0,1000):
                print(p,f,rpm,run(p,f,rpm,detail=f==500 and rpm==1000))
    for gap in [.00035,.0006,.0012]:
        print('gap',gap,run(gap=gap,faces=2))
    for reg in [.0002,.00038,.00055]:
        print('L sensitivity',reg,run(reg=reg))
    for f in (250,500,1000,2000,4000):
        print('dual 3p 350um',f,run(f=f,gap=.00035,faces=2))
    for p in (3,6):
        for f in (2000,4000):
            print('pair',p,f,'at start, 1k rpm, time to 1k s',run(p,f,0,faces=2),run(p,f,1000,faces=2),spin(p,f))
    for drag in (0,5,10,15,20):
        print('drag uNm, startup time',drag,spin(drag=drag))
    for gap in (.00035,.0006,.0012):
        from scipy.optimize import brentq
        def net(rpm):
            return run(3,4000,rpm,faces=2,gap=gap)[0]-5-air(rpm,gap)
        print('with air: gap, time to 1k, eq rpm, margin uNm at 1k',gap,spin(gap=gap,wind=True),brentq(net,0,5000),net(1000))
