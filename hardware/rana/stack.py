"""rana / stack 01. Run OPENBLAS_NUM_THREADS=1 python stack.py --fine
Uses the previous motor.py for geometry, copper resistance, air drag and air-core
reference integrals. See README for limits. No material or dyno calibration.
"""
from motor import st,cell,rs,pi,a,b,q,Wr,W,rho,th,neumann,layers,Ls,air,run,quad
import numpy as np, json,sys
from scipy.special import jv
from scipy.optimize import brentq
from scipy.integrate import quad as integrate
from numpy.polynomial.legendre import leggauss
gap=.0012
z=gap+layers
D=.00238 # midplane to ferrite: 1.20+1.00+0.08 cover+0.10 adhesive
def directL():
    # self and cross air inductance of series-connected, spatially shifted
    # three-phase sets. Sum rows of balanced winding impedance matrix.
    # Local straight self terms integrated instead of point-sampled.
    reg=.000095
    total=0
    for j in range(10):
        zz=z[:,None]-z[None,:] if j%2==0 else z[:,None]+z[None,:]
        dz,count=np.unique(np.round(zz.ravel(),8),return_counts=True)
        M=0
        for h,m in zip(dz,count):
            h1=np.sqrt(h*h+reg*reg)
            M+=m*neumann(st,st,j*pi/9,[h1])
            if j==0:
                line=abs(st[1])
                M+=m*1e-7*np.sum(2*(line*np.arcsinh(line/h1)-np.hypot(line,h1)+h1)-line**2/h1)
        total+=M*np.cos(j*pi/3)*(1 if j in (0,9) else 2)
    return 6*total
def modes():
    # F_n(k) = integral_A J_n(kr) exp(i n theta) dA for one sector.
    # Green identity converts closed path currents to area harmonics.
    # dM_n = 1e-7 k^2 F_n F'_n exp(-k |dz|) dk.
    nk=16 if quad==2 else 10
    dt=24 if quad==2 else 40
    k=np.arange(dt/2,30000 if quad==2 else 21000,dt)
    # Gauss quadrature in radial strips; boundaries at each winding edge.
    ends=np.unique(np.round([a,b]+[y for j in range(9) for y in [.0107+.0005*j,.0257-.0005*j]]+[.016,.018,.020],8))
    x,g=leggauss(nk)
    r=np.concatenate([(u+v)/2+(v-u)*x/2 for u,v in zip(ends,ends[1:])])
    wt=np.concatenate([(v-u)*g/2 for u,v in zip(ends,ends[1:])])*r
    ang=[]
    for j in range(9):
        ang.append(np.where((r>.0107+.0005*j)&(r<.0257-.0005*j),pi/9-np.arcsin((.00042+.0005*j)/r),0))
    kr=k[:,None]*r
    for n in range(3,91 if quad==2 else 67,3):
        J=jv(n,kr)
        S=J@(2*wt*np.sin(n*np.array(ang)).sum(axis=0)/n)
        C=(J@wt)*(2*np.sin(n*pi/q)/n)
        yield n,k,1e-7*k*k*dt,S,C
def coefficients(cases):
    L0=directL()
    assert L0>0
    tab=[dict(mur=mu,mm=thickness,L0=L0,L=L0,terms=[]) for mu,thickness in cases]
    data=list(modes())
    Lr0=Ls(.00038)
    for v in tab:
        mu,t=v['mur'],v['mm']/1000
        r=(mu-1)/(mu+1)
        corr=np.zeros(q)
        for n,k,kernel,S,C in data:
            # Layered magnetic Green function for a lossless air / ferrite / air
            # sheet on each side. Multiple reflections included. Infinite extent.
            u=np.exp(-2*k*t)
            gamma=r*(1-u)/(1-r*r*u)
            d=gamma*np.exp(-2*k*D)
            # Corrections to rotor mesh inductances. Include spatial aliases.
            extra=q*np.sum(kernel*C*C*2*d/(1-d))
            corr[n%q]+=extra;corr[-n%q]+=extra
            if n%9==0: continue
            h=n if n%9==3 else -n
            parity=(-1.)**((h-3)//9)
            # same-mode contribution of images to series primary inductance
            v1=np.exp(-k[:,None]*(D-z)).sum(axis=1)
            v2=np.exp(-k[:,None]*(D+z)).sum(axis=1)
            v['L']+=54*np.sum(kernel*S*S*gamma*(v1+parity*v2)**2/(1-parity*d))
            if parity<0:continue
            incident=np.exp(-k[:,None]*z).sum(axis=1)
            linkage=18*np.sum(kernel*S*C*(incident+gamma*np.exp(-k*D)*v1)/(1-d))
            R=rho*(2*pi*(a+b)/(q*Wr)+2*(b-a)/W*(1-np.cos(h*2*pi/q)))/th
            v['terms'].append([h,float(linkage),float(R)])
        for term in v['terms']:
            n=term[0]
            term.append(float(Lr0[n%q]+corr[n%q]))
        v['L']=float(v['L']);v['L0']=float(v['L0'])
    return tab
def point(v,rpm,f=4000,bus=48,cu=5,drag=5):
    n,M,R,L=np.array(v['terms']).T
    omega=2*pi*f; shaft=rpm*2*pi/60; slip=omega-n*shaft
    mesh=-1j*slip*M/(R+1j*slip*L) # per A of phase current
    Z=2*rs+1j*omega*(v['L']+q/3*np.sum(M*mesh))
    available=.90*bus/np.sqrt(6) # phase rms; 10% voltage reserve
    target=np.sqrt(cu/(6*rs))
    I=min(target,available/abs(Z))
    T=q*np.sum(n*R*slip*M**2/(R**2+(slip*L)**2))*I**2
    heat=q*np.sum(R*abs(mesh)**2)*I**2
    copper=6*rs*I**2
    Pin=3*Z.real*I**2
    assert abs(Pin-(copper+heat+T*shaft))<1e-9
    return dict(torque_uNm=T*1e6,net_uNm=T*1e6-drag-air(rpm,gap),
                phase_Arms=I,phase_Vrms=abs(Z)*I,cap_Vrms=available,rotor_W=heat,
                shaft_W=shaft*T,stator_W=copper,ideal_W=Pin,bus_A=Pin/bus)
def report(v,**kw):
    fn=lambda r:point(v,r,**kw)['net_uNm']
    eq=brentq(fn,0,50000) if fn(0)>0 and fn(50000)<0 else None
    sec=integrate(lambda r:5*pi/30/fn(r),0,1000)[0] if eq and eq>1000 else None
    return dict(start=point(v,0,**kw),at1000=point(v,1000,**kw),rpm=eq,seconds=sec)
if __name__=='__main__':
    profiles=coefficients([(1,0),(50,1.5),(2200,.75),(2200,1.5),(2200,3)])
    for v in profiles:
        print(v['mur'],v['mm'],'L uH',v['L']*1e6, 'M3 uH',v['terms'][0][1]*1e6)
        print(json.dumps(report(v)))
    old=run(3,4000,1000,gap=gap,faces=2)[0]
    now=point(profiles[0],1000)['torque_uNm']
    print('air-core baseline uNm direct vs spectral',old,now)
    assert abs(now/old-1)<.025
    for bus in (36,48,60):print('bus',bus,point(profiles[3],1000,bus=bus))
    for hz in [1000,2000,4000,8000]:
        for drag in [5,10,20,40]:print('Hz, drag, rpm',hz,drag,report(profiles[3],f=hz,drag=drag)['rpm'])
    # Exact powers for the retained harmonic model; sensitivity calculations.
    for v in profiles:
        for hz in (500,1000,2000,4000,8000):
            for rpm in range(0,30001,50):
                point(v,rpm,f=hz)
    with open('stack-fine.json' if quad==2 else 'stack-fast.json','w') as out:
        json.dump(dict(R=rs,profiles=profiles),out,indent=2)
