import numpy as np
st=[(0,300),(61.5,270.2),(112.7,236.6),(163.7,241.8),(249.7,171.9),(335.7,153.3),(421.7,134.6),(507.7,115.9),(593.7,97.3),(600,96.2)]
x=np.array([a for a,b in st]); c=np.array([b for a,b in st])
A_half=np.trapezoid(c,x); A=2*A_half
print('rib-region planform area mm2 both halves',round(A),'=',round(A/1e6,4),'m2')
elev=2*430*61; print('elevon area m2',elev/1e6)
Sdep=2*A*1.03/1e6; print('Depron skin area m2 (top+bottom, x1.03)',round(Sdep,4))
for d in (99,120): print(' depron g',d,round(Sdep*d,1))
# V spar length
ang=np.arctan(0.5745); Lv=2*602.2/np.cos(ang); Lt=2*220; print('sweep deg',np.degrees(ang),'Vspar mm',round(Lv),'transverse ~',Lt)
wet=(Sdep+2*elev/1e6); print('wetted area for foil m2',round(wet,3))
# LE length
Lle=2*np.hypot(600,406.6-47.1); print('LE length mm',round(Lle))
