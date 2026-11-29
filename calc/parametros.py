import numpy as np
from fractions import Fraction as F
mat = [22250362, 22251336, 22252624, 22250359]  # ordem: 1 Diogo, 2 Joao, 3 Sofia, 4 Rennan
n = len(mat)
d = [m % 10 for m in mat]; D = [m % 100 for m in mat]; C = [m % 1000 for m in mat]
print("n =", n, " d =", d, " D =", D, " C =", C)
print("sum d =", sum(d), " sum D =", sum(D), " sum C =", sum(C))
# p_i = sum_{j=i}^n C_j / (D_i * sum_{j=i}^n D_j)
p = []
for i in range(n):
    num = sum(C[i:]); den = D[i]*sum(D[i:])
    p.append(F(num, den))
    print(f"p{i+1} = {num}/({D[i]}*{sum(D[i:])}) = {num}/{den} = {float(F(num,den)):.10f}")
p1,p2,p3,p4 = [float(x) for x in p]
# Q1
JL = F(sum(C), 80*D[0]*sum(D)); print(f"\nQ1: J_L (i=1) = {sum(C)}/(80*{D[0]}*{sum(D)}) = {float(JL):.10e} kg m^2")
Jm=0.008; J=Jm+float(JL); print(f"J_total = Jm + J_L = {J:.10f}")
Rs,Lq,Kb,KT,Bm,Kin,Tin = 1.2,8.4e-3,0.05,1.89,0.02,13,0.004
# den(Kc) = (Rs+sLq)(Bm+sJ)(1+sTin) + Kb*KT*(1+sTin) + Kc*Kin*(Bm+sJ)
a = np.polymul(np.polymul([Lq,Rs],[J,Bm]),[Tin,1]); a = np.polyadd(a, Kb*KT*np.array([Tin,1]))
print("P0(s) = (Rs+sLq)(Bm+sJ)(1+sTin)+Kb*KT(1+sTin) =", a, " raizes:", np.roots(a))
print("Z(s) = Kin(Bm+sJ) =", Kin*np.array([J,Bm]), " zero:", -Bm/J)
# Q2
print("\nQ2:")
R1 = sum(D)/(10*n); print("R1 formula =", R1, "(cm literal -> m:", R1/100, "; dm ->", R1/10, "m)")
for lab,r in [("cm",R1/100),("dm",R1/10)]:
    A=np.pi*r**2; print(f"  {lab}: A1={A:.6f} m2, altura p/ 1000 L = {1/A:.4f} m")
h1 = (max(D)-min(D))/10; print("h1 =", h1, "m")
print("Qb (min Di) =", (max(D)+min(D))/2, "L/min ; Qb literal min(D1) =", (max(D)+D[0])/2)
R2 = sum(D)/(500*n); print("R2 formula =", R2, "(mm literal; em m ->", R2, "m)")
H2 = h1 + max(D)/250; print("H2 =", H2, "m ; vol caixa2 (R2 em m) =", np.pi*R2**2*H2*1000, "L")
md = sum(d)/n; print("sum d/n =", md, "-> cano1", "1 pol" if md<=5 else "1 1/4 pol")
l1 = max(D)/40 + min(D); print("l1 =", l1, "m")
N1 = l1/n + 3*min(D); print("N1 = l1/n + 3*min(D) =", N1)
print("cano2 c/ D: ", "1 pol" if (max(D)>7 and min(D)<=2) else "3/4 pol", "; c/ d:", "1 pol" if (max(d)>7 and min(d)<=2) else "3/4 pol")
l2 = (max(D)+min(D))/15; print("l2 =", l2, "m"); N2 = l2/n + min(D); print("N2 =", N2)
rho,g=1000,9.81
print("1 mca/(m3/min) =", rho*g*60, "Pa.s/m3")
A1p = np.pi*(0.0254*1.25/2)**2; A1 = np.pi*(0.0254/2)**2; A34=np.pi*(0.0254*0.75/2)**2
print("rho/A (Pa.s2/m3 por m): 1 1/4:", rho/A1p, " 1:", rho/A1, " 3/4:", rho/A34)
w12 = np.sqrt(12*rho*g/0.8); print("Pb em Pa: w p/ 12 mca shutoff =", w12, "rad/s =", w12*60/2/np.pi, "rpm")
print("Pb em mca: w p/ 12 mca =", np.sqrt(12/0.8), "rad/s")
# Q3
print("\nQ3:")
num = 50*np.array([1,p1]); den = np.polymul([1,p4/8],[1,(p1+p3)/p2,p1])
print("p4/8 =", p4/8, " (p1+p3)/p2 =", (p1+p3)/p2)
print("num =", num, "\nden =", den, "\npolos =", np.roots(den), " zero =", -p1)
G0 = np.polyval(num,0)/np.polyval(den,0); print("G(0) = Kp =", G0, " ess com C=1:", 1/(1+G0))
print("Kp minimo p/ ess<=4%: 1/(1+Kp)<=0.04 -> Kp>=24")
# Q4
print("\nQ4:")
op = 1 + sum(D) % 5; print("Opcao = 1+mod(", sum(D), ",5) =", op)
Mp = 40 + p1*p2/(p1+p2); print("Mp = 40 + p1p2/(p1+p2) =", Mp, "kg")
print("Jgate (placa 3 m em torno da borda) = Mp*3^2/3 =", Mp*9/3)
print("vel. max coroa = 1540/40 =", 1540/40, "rpm ; 25 rpm na coroa -> motor", 25*40, "rpm =", 25*40*2*np.pi/60, "rad/s")
