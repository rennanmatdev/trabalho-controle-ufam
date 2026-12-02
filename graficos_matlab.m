%% Gráficos explicativos do relatório gerados no MATLAB (rascunho, NÃO vai para o relatório)
% Rodar na RAIZ do repositório, DEPOIS de descompactar o atualizacao_relatorio.zip.
% Sobrescreve 6 PNGs em figs/ com os mesmos nomes; o .tex não precisa mudar.
addpath('ferramentas'); addpath('rascunho');
cores = get(groot,'defaultAxesColorOrder');
vg = @(x,n) strrep(sprintf(['%.' num2str(n) 'f'],x),'.',',');   % número com vírgula
cinza = [0.45 0.45 0.45];

%% 1) Q1: polos em cada etapa do projeto -> figs/q1_mapa_polos.png
q1_dados;
Kc = 0.03076048224648719; Kp = 0.15179023619578932; zpi = 9.9758718834115303;
Dint = D0 + Kc*Kin*(Bm+s*J);
p0 = pole(1/D0); p1 = pole(1/Dint);
p2 = pole(feedback(Kp*(s+zpi)/s*(KT*Kin/Dint),1));
f = figure('Visible','off','Color','w','Position',[100 100 1150 470]);
tl = tiledlayout(f,1,2,'TileSpacing','compact','Padding','compact');
lim = {[-270 15],[-120 120]; [-22 2],[-15 15]};
titulos = {'Q1 — Polos em cada etapa do projeto','Ampliação perto da origem'};
for k = 1:2
    ax = nexttile(tl); hold(ax,'on'); grid(ax,'on'); box(ax,'on');
    xline(ax,0,'Color',cinza); yline(ax,0,'Color',cinza);
    r = [0 400]; a7 = acos(0.707);
    plot(ax,-r*cos(a7),r*sin(a7),':','Color',cinza); plot(ax,-r*cos(a7),-r*sin(a7),':','Color',cinza);
    h0 = plot(ax,real(p0),imag(p0),'x','Color',cores(1,:),'MarkerSize',11,'LineWidth',2);
    h1 = plot(ax,real(p1),imag(p1),'s','Color',cores(2,:),'MarkerSize',9,'LineWidth',1.5);
    h2 = plot(ax,real(p2),imag(p2),'^','Color',cores(5,:),'MarkerSize',9,'LineWidth',1.5);
    hz = plot(ax,-zpi,0,'o','Color',cores(4,:),'MarkerSize',9,'LineWidth',1.5);
    xlim(ax,lim{k,1}); ylim(ax,lim{k,2});
    xlabel(ax,'Parte real (s^{-1})'); ylabel(ax,'Parte imaginária (s^{-1})'); title(ax,titulos{k});
    if k == 1
        text(ax,-190,100,'par elétrico com K_c: \zeta_e = 0,9','FontSize',9);
        text(ax,-140,-25,'polos elétricos sem K_c','FontSize',9);
        lg = legend(ax,[h0 h1 h2 hz],{'Malha aberta (K_c = 0)',['Com K_c = ' vg(Kc,5)], ...
            'Malha final (com o PI)','Zero do PI (cancelado pelo pré-filtro)'},'NumColumns',4);
        lg.Layout.Tile = 'south';
    else
        text(ax,-21,12.5,'par dominante -10,6 \pm j10,6 (\zeta = 0,707)','FontSize',9);
        text(ax,-12,-3,'polo mecânico: -0,80 \rightarrow -0,64','FontSize',9);
    end
end
exportgraphics(f,fullfile('figs','q1_mapa_polos.png'),'Resolution',200); close(f);
disp('OK q1_mapa_polos.png');

%% Dados da Q2
q2_dados;
x1op = 0.5*H1; qop = 12/Rc;
Htop = qop*(Rc+R2h); x2op = fzero(@(x) x+Pg(x)-Htop,[0 0.99999*H2]);
Hbop = Htop - x2op - (h1+x1op-H2) + R1h*qop;
wop = sqrt((Hbop+a2*qop^2)/a0);
fprintf('Q2c: Hb = %.2f mca, x2 = %.5f m, w = %.3f rad/s (esperado 640.54, 3.53744, 48.414)\n',Hbop,x2op,wop);

%% 2) Q2c: composição dos 640,5 mca -> figs/q2_perdas_carga.png
nomes = {'Conexões do cano 1 (78 peças)','Cano 1: 25,55 m de tubo','Conexões do cano 2 (25 peças)', ...
         'Cano 2: 5,73 m de tubo','Pressão pedida no chuveiro','Coluna d''água na caixa 2','Desnível da caixa 1'};
vals = [(39*0.85*75+39*1.2*75)*60*qop, 75*25.55*60*qop, (12*0.85*50+13*1.2*50)*60*qop, ...
        50*86/15*60*qop, 12, -x2op, -(h1+x1op-H2)];
tot = sum(vals);
f = figure('Visible','off','Color','w','Position',[100 100 1000 450]);
ax = axes(f); hold(ax,'on'); box(ax,'on'); grid(ax,'on'); ax.YGrid = 'off';
b = barh(ax,1:7,flip(vals),0.62,'FaceColor','flat');
for i = 1:7
    vi = vals(8-i);
    if vi < 0, b.CData(i,:) = cores(5,:); elseif i == 3, b.CData(i,:) = cores(2,:); else, b.CData(i,:) = cores(1,:); end
    text(ax,max(vi,0)+8,i,[vg(vi,1) ' mca (' vg(100*vi/tot,1) '%)'],'FontSize',9);
end
yticks(ax,1:7); yticklabels(ax,flip(nomes)); xline(ax,0,'k');
xlim(ax,[-30 520]); xlabel(ax,'Carga (mca)');
text(ax,515,0.6,['Total: ' vg(tot,1) ' mca'],'HorizontalAlignment','right','FontWeight','bold');
title(ax,['Q2c — Composição dos ' vg(tot,1) ' mca exigidos da bomba (chuveiro a 12 mca)']);
exportgraphics(f,fullfile('figs','q2_perdas_carga.png'),'Resolution',200); close(f);
disp('OK q2_perdas_carga.png');

%% 3) Q2c: curvas da bomba e curva da rede -> figs/q2c_curva_bomba.png
qs = linspace(0,80,321)/60000; Hrede = zeros(size(qs));
for i = 1:numel(qs)
    Ht = qs(i)*(Rc+R2h);
    if Ht > 0, x2i = fzero(@(x) x+Pg(x)-Ht,[0 0.99999*H2]); else, x2i = 0; end
    Hrede(i) = Ht - x2i - (h1+x1op-H2) + R1h*qs(i);
end
f = figure('Visible','off','Color','w','Position',[100 100 850 500]);
ax = axes(f); hold(ax,'on'); box(ax,'on'); grid(ax,'on');
ws = [40 44 wop 52]; cw4 = [cores(6,:); cores(1,:); cores(2,:); cores(4,:)]; hb = gobjects(1,4); rot = cell(1,4);
for k = 1:4
    Hb = a0*ws(k)^2 - a2*qs.^2; m = Hb >= 0;
    hb(k) = plot(ax,qs(m)*60000,Hb(m),'Color',cw4(k,:),'LineWidth',1.3+0.9*(k==3));
    rot{k} = ['Bomba a ' vg(ws(k),1) ' rad/s' repmat(' (ponto de operação)',1,double(k==3))];
end
hr = plot(ax,qs*60000,Hrede,'k','LineWidth',2);
plot(ax,qop*60000,Hbop,'o','MarkerSize',9,'MarkerFaceColor',cores(7,:),'MarkerEdgeColor',cores(7,:));
text(ax,26,1150,{'Ponto de operação',['q = ' vg(qop*60000,1) ' L/min'],['H_b = ' vg(Hbop,1) ' mca'], ...
    ['\omega = ' vg(wop,1) ' rad/s']},'EdgeColor','k','BackgroundColor','w','FontSize',9.5);
legend(ax,[hb hr],[rot {'Rede: carga exigida para cada vazão no chuveiro'}],'Location','northeast');
xlim(ax,[0 80]); ylim(ax,[0 2300]); xlabel(ax,'Vazão (L/min)'); ylabel(ax,'Carga da bomba (mca)');
title(ax,'Q2c — Curvas da bomba e curva da rede');
exportgraphics(f,fullfile('figs','q2c_curva_bomba.png'),'Resolution',200); close(f);
disp('OK q2c_curva_bomba.png');

%% 4) Q2b: o ar como mola -> figs/q2b_ar_mola.png
x2v = linspace(0,3.95,800);
g90 = h1+0.9*H1-H2; g25 = h1+0.25*H1-H2;
e90 = H2*(1-(1+g90/pa)^(-1/npol)); e25 = H2*(1-(1+g25/pa)^(-1/npol));
fprintf('Q2b: equilíbrios %.4f e %.6f m (esperado 0.3412 e 0.045368)\n',e90,e25);
f = figure('Visible','off','Color','w','Position',[100 100 1150 450]);
tl = tiledlayout(f,1,2,'TileSpacing','compact','Padding','compact');
ax = nexttile(tl); hold(ax,'on'); box(ax,'on'); grid(ax,'on');
m = x2v <= 0.6;
ha = plot(ax,x2v(m),Pg(x2v(m)),'Color',cores(1,:),'LineWidth',2);
h9 = yline(ax,g90,'--','Color',cores(2,:),'LineWidth',1.3);
h2 = yline(ax,g25,'--','Color',cores(5,:),'LineWidth',1.3);
plot(ax,[e90 e25],[g90 g25],'ko','MarkerFaceColor','k');
text(ax,e90+0.01,g90-0.12,['para em ' vg(e90,3) ' m'],'FontSize',9);
text(ax,e25+0.01,g25+0.12,['para em ' vg(e25,3) ' m'],'FontSize',9);
legend(ax,[ha h9 h2],{'Pressão do ar P_g(x_2)',['Carga por gravidade, caixa 1 a 90% (' vg(g90,3) ' m)'], ...
    ['Carga por gravidade, caixa 1 a 25% (' vg(g25,3) ' m)']},'Location','northwest','FontSize',8.5);
xlim(ax,[0 0.6]); ylim(ax,[0 2]); xlabel(ax,'Nível da caixa 2, x_2 (m)'); ylabel(ax,'Pressão manométrica do ar (mca)');
title(ax,'Q2b — Por gravidade (sem consumo)');
ax = nexttile(tl);
semilogy(ax,x2v(2:end),Pg(x2v(2:end)),'Color',cores(1,:),'LineWidth',2); hold(ax,'on'); box(ax,'on'); grid(ax,'on');
plot(ax,x2op,Pg(x2op),'o','MarkerSize',8,'MarkerFaceColor',cores(7,:),'MarkerEdgeColor',cores(7,:));
plot(ax,e90,g90,'ko','MarkerFaceColor','k');
text(ax,0.4,300,{'com a bomba (Q2c):',['x_2 = ' vg(x2op,3) ' m, P_g = ' vg(Pg(x2op),1) ' mca']},'FontSize',9);
text(ax,e90+0.1,g90/2,'gravidade','FontSize',9);
xline(ax,H2,':','H_2 = 4,048 m','Color',cinza,'LabelVerticalAlignment','bottom');
xlim(ax,[0 4.2]); ylim(ax,[0.01 3000]); xlabel(ax,'Nível da caixa 2, x_2 (m)'); ylabel(ax,'Pressão manométrica do ar (mca)');
title(ax,'Faixa completa (escala logarítmica)');
exportgraphics(f,fullfile('figs','q2b_ar_mola.png'),'Resolution',200); close(f);
disp('OK q2b_ar_mola.png');

%% Dados da Q3
q3_dados;
falta = @(wn) mod(rad2deg(angle(-1/evalfr(G,wn*(-0.5+1i*sqrt(0.75))))),360);

%% 5) Q3a: fase a compensar x wn -> figs/q3a_fase_wn.png
wns = linspace(3.6,14,300); fs = arrayfun(falta,wns);
f = figure('Visible','off','Color','w','Position',[100 100 850 450]);
ax = axes(f); hold(ax,'on'); box(ax,'on'); grid(ax,'on');
hf = plot(ax,wns,fs,'Color',cores(1,:),'LineWidth',2);
h60 = yline(ax,60,'--','Color',cores(2,:),'LineWidth',1.2);
h120 = yline(ax,120,'--','Color',cores(5,:),'LineWidth',1.2);
for w = [4 6 8]
    plot(ax,w,falta(w),'o','Color',cores(1,:),'MarkerFaceColor',cores(1,:),'MarkerSize',5);
    text(ax,w+0.15,falta(w)+4,[vg(falta(w),1) '°'],'FontSize',9);
end
f10 = falta(10);
plot(ax,10,f10,'o','MarkerSize',8,'MarkerFaceColor',cores(7,:),'MarkerEdgeColor',cores(7,:));
text(ax,10.4,138,{'escolha: \omega_n = 10 rad/s',['faltam ' vg(f10,2) '° (2 × ' vg(f10/2,1) '°)']},'FontSize',9.5);
legend(ax,[hf h60 h120],{'Fase que falta no ponto com \zeta = 0,5','Máximo prático de 1 estágio de avanço (≈ 60°)', ...
    'Máximo prático de 2 estágios (≈ 120°)'},'Location','southwest');
xlim(ax,[3.6 14]); ylim(ax,[0 180]); xlabel(ax,'Frequência natural desejada \omega_n (rad/s)'); ylabel(ax,'Fase a compensar (graus)');
title(ax,'Q3a — Avanço de fase necessário em função de \omega_n');
exportgraphics(f,fullfile('figs','q3a_fase_wn.png'),'Resolution',200); close(f);
disp('OK q3a_fase_wn.png');

%% 6) Q3a: condição de ângulo -> figs/q3a_condicao_angulo.png
sd = -5 + 1i*8.6603; pG = pole(G); zp = -p(1); zc = -10.75;
f = figure('Visible','off','Color','w','Position',[100 100 850 530]);
ax = axes(f); hold(ax,'on'); box(ax,'on'); grid(ax,'on');
xline(ax,0,'Color',cinza); yline(ax,0,'Color',cinza);
rr = [0 12]; plot(ax,-rr*0.5,rr*sqrt(0.75),':','Color',cinza); text(ax,-2.9,3.5,'\zeta = 0,5','Color',cinza,'FontSize',9);
for k = 1:numel(pG)
    plot(ax,[real(pG(k)) real(sd)],[imag(pG(k)) imag(sd)],'Color',cores(1,:));
    plot(ax,real(pG(k)),imag(pG(k)),'x','Color',cores(1,:),'MarkerSize',11,'LineWidth',2);
end
plot(ax,[zp real(sd)],[0 imag(sd)],'Color',cores(5,:)); plot(ax,zp,0,'o','Color',cores(5,:),'MarkerSize',8,'LineWidth',1.5,'MarkerFaceColor','w');
plot(ax,[zc real(sd)],[0 imag(sd)],'Color',cores(2,:)); plot(ax,zc,0,'o','Color',cores(2,:),'MarkerSize',8,'LineWidth',1.5,'MarkerFaceColor','w');
plot(ax,real(sd),imag(sd),'s','Color',cores(7,:),'MarkerSize',10,'LineWidth',2);
text(ax,real(sd)+0.3,imag(sd)+0.3,'s_d = -5 + j8,66','FontSize',10);
ang_z = rad2deg(angle(sd-zc)); th = linspace(0,ang_z,40);
plot(ax,zc+1.5*cosd(th),1.5*sind(th),'Color',cores(2,:)); text(ax,zc+1.6,0.55,[vg(ang_z,1) '°'],'Color',cores(2,:),'FontSize',9);
text(ax,zc,-1.3,{'zero do avanço','-10,75 (duplo)'},'HorizontalAlignment','center','Color',cores(2,:),'FontSize',9);
text(ax,-8,-1.3,{'zero da planta','-9,29'},'HorizontalAlignment','center','Color',cores(5,:),'FontSize',9);
text(ax,-1.3,-1.6,'polos da planta','HorizontalAlignment','center','Color',cores(1,:),'FontSize',9);
fG = rad2deg(angle(evalfr(G,sd)));
text(ax,-13.3,9.2,{['\angle G(s_d) = ' vg(fG,2) '°'],['\angle C(s_d) = 180° - ' vg(fG,2) '° = ' vg(falta(10),2) '°'], ...
    ['= 2 × (' vg(ang_z,1) '° - ' vg(ang_z-falta(10)/2,1) '°)  [zero - polo de cada estágio]'], ...
    'polos do avanço em -168,91 (duplo), fora do gráfico'},'VerticalAlignment','top','EdgeColor','k','BackgroundColor','w','FontSize',9);
xlim(ax,[-13.5 1.5]); ylim(ax,[-3.6 10.5]); xlabel(ax,'Parte real (s^{-1})'); ylabel(ax,'Parte imaginária (s^{-1})');
title(ax,'Q3a — Condição de ângulo no ponto desejado');
exportgraphics(f,fullfile('figs','q3a_condicao_angulo.png'),'Resolution',200); close(f);
disp('OK q3a_condicao_angulo.png');
disp('FIM: abra os 6 PNGs em figs/ e confira antes de recompilar.');
