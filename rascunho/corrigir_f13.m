% Regenera as figuras afetadas pelo item 6 com rótulos em português e unidades explícitas.
cd('C:/Users/rondy/Downloads/trabalho_controle/trabalho_controle');
addpath('ferramentas'); addpath('rascunho');

load('rascunho/q2c_resultados.mat','out');
tempo=out.y.Time; th=tempo/3600; libera=out.habilitada.Data;
fig=figure('Visible','off','Color','w','Position',[60 60 1000 820]);
tiledlayout(5,1,'Padding','compact','TileSpacing','compact');
nexttile; plot(th,out.x1.Data,th,out.x2.Data,'LineWidth',1.3); grid on; xlim([0 24]);
ylabel('Nível (m)'); title('Q2c — Pressurização limitada em 24 h'); legend('Caixa 1','Caixa 2','Location','best');
nexttile; plot(th,out.y.Data,th,12*ones(size(th)),'--','LineWidth',1.25); grid on; xlim([0 24]);
ylabel('Pressão (mca)'); legend('Equivalente no chuveiro','Referência','Location','best');
nexttile; plot(th,60000*out.qt.Data,th,60000*out.qc.Data,'LineWidth',1.2); grid on; xlim([0 24]);
ylabel('Vazão (L/min)'); legend('Torneira','Chuveiro','Location','best');
nexttile; plot(th,out.u.Data,'LineWidth',1.2); grid on; xlim([0 24]);
ylabel('Corrente (A)'); xlabel('Tempo (h)');
nexttile; stairs(th,1-libera,'Color',[0.65 0.12 0.10],'LineWidth',1.5); grid on;
xlim([0 24]); ylim([-0.15 1.15]); yticks([0 1]);
yticklabels({'Liberada','Bloqueada'}); xlabel('Tempo (h)'); ylabel('Proteção');
salvar_fig('figs/q2c_pulsos.png',fig); close(fig);
avaliar_q2;

q4_dados;
mdl='q4c_fimcurso';
if bdIsLoaded(mdl), close_system(mdl,0); end
load_system(fullfile('simulink',[mdl '.slx']));
ajustado=sim(mdl);
in=Simulink.SimulationInput(mdl);
in=in.setBlockParameter([mdl '/Fim aberto'],'OnSwitchValue',num2str(pi/2,17));
in=in.setBlockParameter([mdl '/Fim aberto'],'OffSwitchValue',num2str(pi/2-1e-5,17));
in=in.setBlockParameter([mdl '/Fim fechado'],'OnSwitchValue','0');
in=in.setBlockParameter([mdl '/Fim fechado'],'OffSwitchValue','-1e-5');
no_batente=sim(in);
t_d=ajustado.y.Time; theta_d=ajustado.y.Data;
t_c=no_batente.y.Time; theta_c=no_batente.y.Data;
fig=figure('Visible','off','Color','w');
tiledlayout(2,1,'Padding','compact','TileSpacing','compact');
nexttile; plot(t_c,1000*(rad2deg(theta_c)-90),t_d,1000*(rad2deg(theta_d)-90),'LineWidth',1.6);
yline(0,'k:'); xlim([23.96 24.15]); ylim([-80 90]); grid on;
ylabel('Desvio de 90 graus (10^{-3} grau)');
title('Q4d — Efeito do adiantamento dos sensores');
legend('Sensor no batente','Sensor antecipado','Location','southeast');
nexttile; plot(t_c,1000*rad2deg(theta_c),t_d,1000*rad2deg(theta_d),'LineWidth',1.6);
yline(0,'k:'); xlim([53.95 54.2]); ylim([-90 80]); grid on;
ylabel('Desvio de 0 grau (10^{-3} grau)'); xlabel('Tempo (s)');
salvar_fig('figs/q4d_batentes.png',fig); close(fig);
close_system(mdl,0);
disp('F13: figuras Q2c, Q2d e Q4d regeneradas.');
