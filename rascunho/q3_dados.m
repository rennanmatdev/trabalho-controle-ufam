% Planta fornecida no enunciado e parametros conferidos na etapa 0.
p1 = 1681/11222;
p2 = 1319/4284;
p3 = 983/1992;
p4 = 359/3481;
a = (p1+p3)/p2;
s = tf('s');
G = 50*(s+p1)/((s+p4/8)*(s^2+a*s+p1));
[num,den] = tfdata(G,'v');
