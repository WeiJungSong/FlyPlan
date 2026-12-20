import numpy as np, trimesh, json, sys
# X-40 v4.7 Bowden route generator. Usage: python3 bowden_route_v4_7.py [outer_mold.stl]
# Edit H (rudder horn hole) / S (start) / E (exit) and re-run; paste the printed BOWDEN_PTS into the SCAD.
O=trimesh.load(sys.argv[1] if len(sys.argv)>1 else 'x40_rc_airframe_v4_7_1000mm_outer_mold.stl'); pq=trimesh.proximity.ProximityQuery(O)
S=np.array([4.0,-132.0,17.0]); E=np.array([297.0,-326.0,0]); H=np.array([305.0,-368.0,26.0])
def top(x,y):
    loc,_,_=O.ray.intersects_location(np.array([[x+0.011,y+0.013,300.]]),np.array([[0,0,-1.]])); return loc[:,2].max()
E[2]=top(E[0],E[1]); uE=(H-E)/np.linalg.norm(H-E)
def bez(P,t):
    t=t[:,None]; return (1-t)**3*P[0]+3*(1-t)**2*t*P[1]+3*(1-t)*t**2*P[2]+t**3*P[3]
def build(k1,k2,zmid,zspan):
    # plan-view cubic Bezier
    pe=uE[:2]/np.linalg.norm(uE[:2])
    P=[S[:2],S[:2]+[0,-k1],E[:2]-k2*pe,E[:2]]
    t=np.linspace(0,1,4001); xy=bez(P,t)
    s=np.r_[0,np.cumsum(np.linalg.norm(np.diff(xy,axis=0),axis=1))]; L=s[-1]
    # z: smooth profile: start S.z with zero slope, blend to zmid, end at E.z with slope tan(theta_end)
    th=np.arcsin(uE[2]); horiz=np.linalg.norm(uE[:2])
    gz=np.tan(th)  # dz/ds at end (s is plan arclength)
    # quintic Hermite on [0,L]: z(0)=S.z,z'(0)=0,z''(0)=0 ; z(L)=E.z, z'(L)=gz, z''(L)=0, plus pull towards zmid via two-segment
    # two quintic segments joined at s1 with z=zmid, slope 0
    s1=L-zspan
    def qh(u,z0,d0,z1,d1,h):
        h00=1-10*u**3+15*u**4-6*u**5; h10=u-6*u**3+8*u**4-3*u**5; h01=10*u**3-15*u**4+6*u**5; h11=-4*u**3+7*u**4-3*u**5
        return h00*z0+h10*d0*h+h01*z1+h11*d1*h
    z=np.where(s<=s1, qh(np.clip(s/s1,0,1),S[2],0,zmid,0,s1), qh(np.clip((s-s1)/(L-s1),0,1),zmid,0,E[2],gz,L-s1))
    return np.c_[xy,z]
def radius(C):
    d1=np.gradient(C,axis=0); d2=np.gradient(d1,axis=0)
    k=np.linalg.norm(np.cross(d1,d2),axis=1)/np.linalg.norm(d1,axis=1)**3
    return 1/np.maximum(k,1e-9)
def segdist(P,A,B):
    A=np.array(A,float);B=np.array(B,float);d=B-A;t=np.clip(((P-A)@d)/(d@d),0,1); return np.linalg.norm(P-(A+t[:,None]*d),axis=1)
def evaluate(C,bore=3.8,verbose=False):
    r=radius(C); n=len(C)
    wall=pq.signed_distance(C)-bore/2   # centre-line depth minus bore radius (outer skin)
    k=np.arange(n)<n-60                  # ignore exit (last ~ few mm)
    dsp=segdist(C,[-550,-195,1],[550,-195,1])-3.1-bore/2
    dwt=np.minimum(segdist(C,[0,-120,2],[286,-195,11]),segdist(C,[286,-195,11],[420,-228,3]))-3.5-bore/2
    dms=segdist(C,[-230,45,-2],[230,45,-2])-4.1-bore/2
    out=dict(Rmin=float(r[5:-5].min()),wall_min=float(wall[k].min()),wall_at=C[k][np.argmin(wall[k])].round(1).tolist(),
             spar=float(dsp.min()),wire_tunnel=float(dwt.min()),main_spar=float(dms.min()),len=float(np.linalg.norm(np.diff(C,axis=0),axis=1).sum()))
    return out
if __name__=='__main__':
    C=build(140,140,3,100); e=evaluate(C); print({k:v for k,v in e.items()})
    s_=np.r_[0,np.cumsum(np.linalg.norm(np.diff(C,axis=0),axis=1))]; ss=np.linspace(0,s_[-1],int(s_[-1]/6)+1)
    P=np.c_[[np.interp(ss,s_,C[:,k]) for k in range(3)]].T; P=np.vstack([P,E+4*uE])
    print('BOWDEN_PTS = [' + ', '.join('[%.2f, %.2f, %.2f]'%tuple(p) for p in P) + '];')
