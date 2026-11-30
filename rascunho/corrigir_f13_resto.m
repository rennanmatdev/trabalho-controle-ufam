% Regenera os demais gráficos com títulos, eixos e legendas acentuados.
cd('C:/Users/rondy/Downloads/trabalho_controle/trabalho_controle');
addpath('ferramentas'); addpath('rascunho');

q2_dados;
qa=load('rascunho/q2a_resultados.mat','out');
qb=load('rascunho/q2b_resultados.mat','out');
plotar_grav('q2a',qa.out,H1);
plotar_grav('q2b',qb.out,H1);

q1_dados;
mdl='q1_pmsm'; load_system(fullfile('simulink',[mdl '.slx']));
com=sim(mdl);
in=Simulink.SimulationInput(mdl);
sem=sim(in.setBlockParameter([mdl '/Ativar prefiltro'],'Value','0'));
sem_kc=sim(in.setBlockParameter([mdl '/Realimentacao Kc'],'Gain','0'));
fig=figure('Visible','off','Color','w');
plot(com.y.Time,com.y.Data,'LineWidth',1.7); hold on;
plot(sem.y.Time,sem.y.Data,'LineWidth',1.7);
plot(sem_kc.y.Time,sem_kc.y.Data,'LineWidth',1.7);
yline(100,'k--'); grid on;
xlabel('Tempo (s)'); ylabel('Velocidade (rad/s)');
legend('K_c e pré-filtro','K_c sem pré-filtro','Pré-filtro com K_c = 0','Referência','Location','southeast');
title('Q1 — Efeito da realimentação de corrente e do pré-filtro');
salvar_fig('figs/q1_comparacao.png',fig); close(fig);
close_system(mdl,0);

q3_dados;
mdl='q3b_obs'; load_system(fullfile('simulink',[mdl '.slx']));
out=sim(mdl); t=out.y.Time;
y_real=out.y_real.Data; y_obs=out.y.Data;
norma_e=vecnorm(out.erro_estado.Data,2,2);
fig=figure('Visible','off','Color','w');
plot(t,y_real,'LineWidth',1.6); hold on; plot(t,y_obs,'--','LineWidth',1.6); yline(1,':');
grid on; xlim([0 4]); xlabel('Tempo (s)'); ylabel('Saída (u.a.)');
title('Q3b — Efeito do erro inicial de estimação');
legend('Estado medido','Estado estimado','Referência','Location','southeast');
salvar_fig('figs/q3b_comparacao.png',fig); close(fig);
fig=figure('Visible','off','Color','w');
semilogy(t,max(norma_e,eps),'LineWidth',1.8); grid on;
xlabel('Tempo (s)'); ylabel('Norma euclidiana do erro (u.a.)');
title('Q3b — Erro de estimação dos estados');
salvar_fig('figs/q3b_erro_estimacao.png',fig); close(fig);
close_system(mdl,0);

q4_dados;
mdl='q4c_fimcurso'; load_system(fullfile('simulink',[mdl '.slx']));
out=sim(mdl); t=out.y.Time;
fig=figure('Visible','off','Color','w');
tiledlayout(3,1,'Padding','compact','TileSpacing','compact');
nexttile; plot(t,rad2deg(out.r.Data),'k--',t,rad2deg(out.y.Data),'LineWidth',1.6);
grid on; ylabel('Ângulo (graus)'); legend('Comando','Posição','Location','best');
title('Q4c — Ciclo com fins de curso');
nexttile; plot(t,out.arco_ponta.Data,'LineWidth',1.6);
grid on; ylabel('Arco na ponta (m)');
nexttile; plot(t,out.u.Data,'LineWidth',1.6);
grid on; ylabel('Tensão (V)'); xlabel('Tempo (s)');
salvar_fig('figs/q4c_ciclo.png',fig); close(fig);
close_system(mdl,0);
disp('F13: gráficos restantes regenerados.');

function plotar_grav(item,out,H1)
th=out.y.Time/3600;
fig=figure('Visible','off','Color','w','Position',[50 50 950 650]);
tiledlayout(3,1,'TileSpacing','compact','Padding','compact');
nexttile;
plot(th,out.y.Data,'LineWidth',1.5); hold on;
plot(th,out.x2.Data,'LineWidth',1.5); yline(0.25*H1,'k:'); yline(0.9*H1,'k--');
grid on; ylabel('Nível (m)'); title([upper(item) ' — Níveis e vazões em 24 h']);
legend('Caixa 1','Caixa 2','Religa boia','Desliga boia','Location','best');
nexttile;
plot(th,60000*out.q12.Data,th,60000*out.qt.Data,th,60000*out.qc.Data,'LineWidth',1.3);
grid on; ylabel('Vazão (L/min)');
legend('Cano 1','Torneira','Chuveiro','Location','best');
nexttile;
plot(th,out.p_ch_teste.Data,'LineWidth',1.4); hold on; yline(3.5,'k--');
grid on; ylabel('Pressão (mca)'); xlabel('Tempo (h)');
legend('Se o chuveiro abrisse','Mínimo do chuveiro','Location','best');
salvar_fig(['figs/' item '_niveis_vazoes.png'],fig); close(fig);
end
