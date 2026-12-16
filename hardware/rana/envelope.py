"""Build and round-trip the plate stack. Requires cadquery-ocp-novtk 8.0.1.1.0."""
from OCP.BRepPrimAPI import BRepPrimAPI_MakeCylinder as Cyl
from OCP.BRepAlgoAPI import BRepAlgoAPI_Cut
from OCP.BRepCheck import BRepCheck_Analyzer
from OCP.gp import gp_Pnt,gp_Ax2,gp_Dir
from OCP.STEPControl import STEPControl_Writer, STEPControl_AsIs, STEPControl_Reader
from OCP.IFSelect import IFSelect_RetDone
from OCP.BRepGProp import BRepGProp
from OCP.GProp import GProp_GProps
from OCP.BRepExtrema import BRepExtrema_DistShapeShape
from OCP.TopExp import TopExp_Explorer
from OCP.TopAbs import TopAbs_SOLID
import re, math
params=dict((k,float(v)) for k,v in re.findall(r'\[defparam (\w+) ([\d.]+)\]',open('rana.loon').read()))
bore,outer,rotor,tr,g,cover,board,film,plate=[params[k] for k in 'boreRadius outerRadius rotorRadius rotorThickness copperSpacing faceCover statorThickness bondThickness plateThickness'.split()]
f=g-cover
def cyl(r,h,z):return Cyl(gp_Ax2(gp_Pnt(0,0,z),gp_Dir(0,0,1)),r,h).Shape()
layers=[(-tr/2,rotor,tr)]
for z,t in [(f,board),(f+board,film),(f+board+film,plate)]:
    layers.extend([(z,outer,t),(-z-t,outer,t)])
file='rana-stack.step'
w=STEPControl_Writer()
for z,r,h in sorted(layers):
    ring=BRepAlgoAPI_Cut(cyl(r,h,z),cyl(bore,h+2,z-1)).Shape()
    assert w.Transfer(ring,STEPControl_AsIs)==IFSelect_RetDone
assert w.Write(file)==IFSelect_RetDone
reader=STEPControl_Reader()
assert reader.ReadFile(file)==IFSelect_RetDone
reader.TransferRoots()
exp=TopExp_Explorer(reader.OneShape(),TopAbs_SOLID)
solids=[]
while exp.More():
    body=exp.Current()
    assert BRepCheck_Analyzer(body).IsValid()
    props=GProp_GProps()
    BRepGProp.VolumeProperties_s(body,props)
    solids.append((props.CentreOfMass().Z(),props.Mass(),body))
    exp.Next()
assert len(solids)==7
solids.sort()
for (z0,r,h),(z,v,body) in zip(sorted(layers),solids):
    assert abs(z-z0-h/2)<1e-6 and abs(v-math.pi*(r*r-bore*bore)*h)<1e-5
    print('z center %.3f mm, volume %.4f mm3'%(z,v))
for j in [2,4]:
    gap=BRepExtrema_DistShapeShape(solids[3][2],solids[j][2]).Value()
    print('Rotor to PCB %.6f mm'%gap)
    assert abs(gap-(f-tr/2))<1e-6
