L={'printed':264.07*0.5,'depron':0.4425*99,'spar':1.818*43.4,'balsaLE':1.40*80*0.095,'elevon':0.05246*3*95/1000*1000/1000*1,'foil':0.547*25,'glue':10}
U={'printed':264.07*0.8,'depron':0.4425*120,'spar':1.818*55.3,'balsaLE':1.40*150*0.16,'elevon':0.05246*5*160,'foil':0.547*80,'glue':25}
L['elevon']=0.05246*1e6*3/1000*0.095  # mm2*mm -> mm3/1000=cm3 *g/cm3
U['elevon']=0.05246*1e6*5/1000*0.16
EL={'motor':50,'prop':15,'esc':25,'servo':18,'fc':24.5,'rx':2.2,'vtx':15,'bec':8,'pi':10,'gps':8,'wire':15}
EU={'motor':70,'prop':30,'esc':36,'servo':24,'fc':35,'rx':3,'vtx':39.4,'bec':32,'pi':46,'gps':10,'wire':40}
for k in L: print(k, round(L[k],1), round(U[k],1))
a=sum(L.values()); b=sum(U.values()); print('airframe',round(a,1),round(b,1))
c=sum(EL.values()); d=sum(EU.values()); print('elec',round(c,1),round(d,1))
print('batt',170,238); print('TOTAL',round(a+c+170,1),round(b+d+238,1)); print('no batt',round(a+c,1),round(b+d,1))
