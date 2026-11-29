% Planta fornecida no enunciado e parametros conferidos na etapa 0.
dados_matriculas;
p1 = p(1); p2 = p(2); p3 = p(3); p4 = p(4);
a = (p1+p3)/p2;
s = tf('s');
G = 50*(s+p1)/((s+p4/8)*(s^2+a*s+p1));
[num,den] = tfdata(G,'v');
