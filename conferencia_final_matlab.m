%% Conferência final no MATLAB (rascunho, NÃO vai para o relatório)
% Rodar na pasta do repositório. Cada bloco imprime o valor obtido e o esperado.
% Confere os números que entraram no texto sem transcrição do MATLAB.
format short g
addpath('simulink');

%% 1) Q4d: avanço residual se o relé ABRIR o circuito (só o atrito freia)
p = [1681/181 1319/119 983/83 359/59];
Mp = 40 + p(1)*p(2)/(p(1)+p(2));
k = 0.075/(3*40);
Jeq = 0.025 + (Mp*3^2/3)*k^2;
wref = 25*40*2*pi/60;
dtheta_aberto = k*wref*Jeq/1.2                         % esperado 0.001366 rad
q4d_aberto = [rad2deg(dtheta_aberto) 3e3*dtheta_aberto] % esperado 0.0783 graus e 4.10 mm

%% 2) Q3a: fase que falta para zeta = 0,5 em vários wn (Figura 63 e texto)
s = tf('s');
G = 50*(s+p(1))/((s+p(4)/8)*(s^2+(p(1)+p(3))/p(2)*s+p(1)));
falta = @(wn) mod(rad2deg(angle(-1/evalfr(G,wn*(-0.5+1i*sqrt(0.75))))),360);
fases = arrayfun(falta,[4 6 8 10])                     % esperado 155.06 129.59 116.71 106.79
wn_120 = fzero(@(w) falta(w)-120,[6 8])                % esperado 7.43

%% 3) Q2c: decomposição dos 640,5 mca (Figura 60 e texto)
Rc = 10800; qs = 12/Rc; x1s = 0.5/(pi*0.4525^2); x2s = 3.53743972073745;
perdas = [(39*0.85*75+39*1.2*75)*60*qs, 75*25.55*60*qs, ...
          (12*0.85*50+13*1.2*50)*60*qs, 50*86/15*60*qs, 12, -x2s, -(3.8+x1s-4.048)]
total = sum(perdas)                                     % esperado 640.54
percentuais = 100*perdas/total                          % esperado 62.4 19.9 13.4 3.0 1.9 -0.6 -0.1

%% 4) Q3b: o stepinfo mede a partir de zero quando não se informa o valor inicial?
% O relatório (após a Tabela 10) afirma que sim. Se a == b, está certo.
% Se a == c, avise: o parágrafo precisa ser ajustado.
out = sim('q3b_obs'); y = out.y_real.Data; t = out.y_real.Time;
a = stepinfo(y,t,1,'SettlingTimeThreshold',0.02);
b = stepinfo(y,t,1,0,'SettlingTimeThreshold',0.02);
c = stepinfo(y,t,1,y(1),'SettlingTimeThreshold',0.02);
sobressinal_padrao_zero_inicial = [a.Overshoot b.Overshoot c.Overshoot]
subida_padrao_zero_inicial = [a.RiseTime b.RiseTime c.RiseTime]
