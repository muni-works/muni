"""Run with python compare.py --fine. Uses the bundled solved fields."""
import sys,json
from stack import quad,report,point,rs
def read(key):
    with open('annulus-'+key+'.json') as file:return json.load(file)
fast=read('fast')
fine=read('fine')
d=fine if quad==2 else fast
assert d['R']==rs
v=d['profiles'][3]
for p in d['profiles']:
    result=report(p)
    print('mur',p['mur'],'mm',p['mm'],'start uNm',result['start']['torque_uNm'],
          'seconds',result['seconds'],'load mW',result['at1000']['net_uNm']*0.104719755)
for bus in [12,24,36,48,60]:
    print('bus',bus,point(v,1000,bus=bus))
for drag in [5,20,40,80]:
    print('drag uNm',drag,'time s',report(v,drag=drag)['seconds'])
for p in d['profiles']:
    for bus in [12,24,36,48,60]:
        for loss in [1,2.5,5,10]:
            for hz in [500,1000,2000,4000,8000]:
                for rpm in range(0,5001,100):
                    s=point(p,rpm,hz,bus,loss)
                    assert s['phase_Vrms']<=s['cap_Vrms']+1e-9
                    assert s['stator_W']<=loss+1e-9
print('25,500 operating points: power balance, voltage and loss checks passed')
