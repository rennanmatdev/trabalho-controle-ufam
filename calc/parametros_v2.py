# Leitura corrigida: p_i = sum_{j=i}^n C_j / sum_{j=i}^n D_j ; J_L = sum C / (80 sum D)
import numpy as np
from fractions import Fraction as Fr
D=[62,36,24,59]; C=[362,336,624,359]
p=[Fr(sum(C[i:]),sum(D[i:])) for i in range(4)]
for i,x in enumerate(p): print(f"p{i+1} = {sum(C[i:])}/{sum(D[i:])} = {float(x):.10f}")
p1,p2,p3,p4=[float(x) for x in p]
JL=1681/14480; J=0.008+JL; print(f"JL={JL:.10e} J={J:.10f}")
Rs,Lq,Kb,KT,Bm,Kin,Tin=1.2,8.4e-3,0.05,1.89,0.02,13,0.004
D0=np.polyadd(np.polymul(np.polymul([Lq,Rs],[J,Bm]),[Tin,1]),Kb*KT*np.array([Tin,1]))
print("Q1 D0 =",["%.9e"%c for c in D0]); print("Q1 polos Kc=0:",np.sort(np.roots(D0).real)," zero:",-Bm/J)
a=(p1+p3)/p2; b=p4/8; den=np.polymul([1,b],[1,a,p1])
print(f"Q3 p4/8={b:.10f} (p1+p3)/p2={a:.10f}"); print("Q3 num: 50 s +",50*p1); print("Q3 den:",["%.9f"%c for c in den])
r=np.roots(den); print("Q3 polos:",r," zero:",-p1," G0:",50*p1/(b*p1))
wn=np.sqrt(p1); print(f"Q3 par complexo: wn={wn:.6f} zeta={a/(2*wn):.6f}")
print("Q3 Kp minimo p/ ess<=4% : 24 ; G0 sozinho =",50/b)
Mp=40+p1*p2/(p1+p2); Jg=Mp*9/3; k=0.075/120; Jref=Jg*k*k; Jeq=0.025+Jref
d=np.polyadd(np.polymul([0.25e-3,2],[Jeq,1.2]),[2.25]); dn=d/d[0]
print(f"Q4 Mp={Mp:.10f} Jg={Jg:.6f} Jref={Jref:.6e} Jeq={Jeq:.8f}")
print(f"Q4 w/Va = {9/d[0]:.6g}/(s^2+{dn[1]:.6g}s+{dn[2]:.6g}) polos={np.roots(d)} dc={9/d[2]:.8f}")
