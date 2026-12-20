import trimesh, numpy as np, warnings; warnings.filterwarnings('ignore')
from shapely.geometry import Polygon, LineString
def prof(f,x):
    m=trimesh.load(f,force='mesh')
    s=m.section(plane_origin=[x,0,0],plane_normal=[1,0,0])
    P,_=s.to_2D(to_2D=np.array([[0,1,0,0],[0,0,1,0],[1,0,0,-x],[0,0,0,1]]))
    polys=P.polygons_full
    big=max(polys,key=lambda p:Polygon(p.exterior).area)
    ext=Polygon(big.exterior)
    return ext
for f,x in [('motor-rib-1.3mf',-17.5),('r2-mid-rib.3mf',-56),('r2-mid-rib.3mf',-61.5),('r1-mid-rib.3mf',-112.7)]:
    ext=prof(f,x); b=ext.bounds
    print('==',f,'x=',x,'Y %.1f-%.1f'%(b[0],b[2]), 'Z %.1f..%.1f'%(b[1],b[3]))
    out=[]
    for y in range(60,320,10):
        l=LineString([(y,-50),(y,50)]).intersection(ext)
        if l.is_empty: out.append((y,None)); continue
        zb=l.bounds; out.append((y,round(zb[1],1),round(zb[3],1),round(zb[3]-zb[1],1)))
    print(out)
bh=trimesh.load('battery-holder-r.3mf',force='mesh')
for x in [10,34,60]:
    s=bh.section(plane_origin=[x,0,0],plane_normal=[1,0,0])
    P,_=s.to_2D(to_2D=np.array([[0,1,0,0],[0,0,1,0],[1,0,0,-x],[0,0,0,1]]))
    for pf in P.polygons_full: print('batt x',x,np.round(pf.bounds,2), 'interiors',[np.round(Polygon(i).bounds,2).tolist() for i in pf.interiors])
for z in [0,10]:
    s=bh.section(plane_origin=[0,0,z],plane_normal=[0,0,1])
    P,_=s.to_2D(to_2D=np.eye(4))
    for pf in P.polygons_full: print('batt plan z',z,np.round(pf.bounds,2),'interiors',[np.round(Polygon(i).bounds,2).tolist() for i in pf.interiors])
