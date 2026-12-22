"""Finite annular back iron. Linear scalar-potential reaction field.
OPENBLAS_NUM_THREADS=1 python annulus.py --fine (after stack.py --fine).
Axisymmetric material, independent azimuthal Fourier orders, symmetric drive.
"""
import numpy as np, json,copy,sys
from scipy.sparse import diags,kron
from scipy.sparse.linalg import splu
from stack import modes,D,z,q,pi,report,point,quad
from scipy.special import jv
def mesh(x,mask,radial=False):
    # Piecewise linear elements; midpoint material & radial weights.
    dx=np.diff(x);w=(x[1:]+x[:-1])/2 if radial else np.ones_like(dx)
    def mat(a,b):
        return diags([b,np.r_[a,0]+np.r_[0,a],b],[-1,0,1],format='csr')
    v=w*mask/dx
    s=dx*w*mask/6
    m=dx/w*mask/6
    return mat(v,-v),mat(2*s,s),mat(2*m,m)
def plate_mesh(t,div,wide=False):
    r1,r2=(0,52) if wide else (7,30)
    def span(segments):
        return np.r_[tuple(np.linspace(a,b,n*div,endpoint=False) for a,b,n in segments)+(segments[-1][1],)]*.001
    r=span([(0,7,16),(7,r2,4*(r2-7)),(r2,r2+3,10),(r2+3,r2+12,8),(r2+12,95,10)])
    top=2.38+t
    y=span([(0,2.38,11),(2.38,top,round(4*t)),(top,top+3,9),(top+3,top+12,8),(top+12,95,10)])
    ir=(r>=r1*.001-1e-9)&(r<=r2*.001+1e-9)
    iy=(y>=D-1e-9)&(y<=top*.001+1e-9)
    def matrices(rr,yy):
        Kr,Mr,Tr=mesh(r,rr,True);Ky,My,_=mesh(y,yy)
        return (kron(Kr,My)+kron(Mr,Ky)).tocsc(),kron(Tr,My,format='csc')
    A,B=matrices(1,1)
    C,E=matrices(ir[1:]&ir[:-1],iy[1:]&iy[:-1])
    return r,y,ir,iy,A,B,C,E
def reaction(mesh,n,k,S,Cage,parity,mu):
    r,y,ir,iy,A,B,C,E=mesh
    # At the upper plate, potential of a positively oriented unit-current loop
    # is k F_n(k) J_n(kr) exp(-k dz) dk/(4 pi). Only plate values needed.
    basis=jv(n,r[ir,None]*k[None,:])*(k*(k[1]-k[0])/(4*pi))
    decay=np.exp(-k[:,None]*(y[iy]-D))
    front=np.exp(-k[:,None]*(D-z)).sum(axis=1)
    back=np.exp(-k[:,None]*(D+z)).sum(axis=1)
    incident=np.zeros((r.size,y.size,2))
    incident[np.ix_(ir,iy,[0,1])]=np.stack([(basis*(S*(front+parity*back)))@decay,
        (basis*(Cage*np.exp(-k*D)))@decay],axis=2)
    # Open domain approximated by zero reaction potential at 95 mm.
    # For aligned sheets H_z is even and potential is odd at the rotor.
    # Opposing sheets produce no cage linkage and use natural Neumann data.
    keep=np.ones((r.size,y.size),bool);keep[[0,-1],:]=False;keep[:,-1]=False
    if parity==1:keep[:,0]=False
    keep=keep.ravel()
    K=(mu-1)*(C+n*n*E)
    psi=incident.reshape(-1,2)
    b=K@psi
    M=(A+n*n*B+K)[keep,:][:,keep].tocsc()
    reaction=splu(M).solve(-b[keep])
    response=4e-7*pi*(4*pi)*(b[keep].T@(psi[keep]+reaction))
    assert np.allclose(response,response.T,atol=1e-13)
    assert np.linalg.eigvalsh(response).min()>-1e-15
    return response
def solve():
    mode='fine' if quad==2 else 'fast'
    base=json.load(open('stack-'+mode+'.json'))
    air=base['profiles'][0]
    data=list(modes())
    # Compare a much larger disk to the infinite sheet at n=3.
    n,k,_,S,C=data[0]
    test=reaction(plate_mesh(1.5,quad,True),n,k,S,C,1,2200)
    wide=air['terms'][0][1]+9*test[0,1]
    slab=base['profiles'][3]['terms'][0][1]
    print('M3 large disk vs infinite (uH)',wide*1e6,slab*1e6)
    assert abs(wide/slab-1)<.02
    results=[air]
    for profile in base['profiles'][1:]:
        mu,t=profile['mur'],profile['mm']
        mesh=plate_mesh(t,quad)
        v=copy.deepcopy(air);v.update(mur=mu,mm=t)
        corr=np.zeros(q)
        for n,k,_,S,C in data:
            h=n if n%9==3 else -n
            parity=1 if n%2 else -1
            if not n%9 and parity==-1: continue
            m=reaction(mesh,n,k,S,C,parity,mu)
            if parity==1:
                corr[n%q]+=q*m[1,1];corr[-n%q]+=q*m[1,1]
            if n%9==0: continue
            v['L']+=27*m[0,0]
            if parity==1:
                term=next(x for x in v['terms'] if x[0]==h)
                term[1]+=9*m[0,1]
        for term in v['terms']:term[3]+=corr[term[0]%q]
        results.append(v)
        print(mu,t,'M3 uH',v['terms'][0][1]*1e6,'L uH',v['L']*1e6,'start',point(v,0)['torque_uNm'])
    base.update(profiles=results,wide_M3=wide,infinite_M3=slab)
    for v in results:
        for f in [500,1000,2000,4000,8000]:
            for rpm in range(0,30001,100):
                point(v,rpm,f=f)
    print(report(results[3]))
    with open('annulus-'+mode+'.json','w') as out:json.dump(base,out,indent=2)
if __name__=='__main__':solve()
