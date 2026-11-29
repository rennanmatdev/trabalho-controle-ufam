qa = load('rascunho/q2a_resultados.mat','out');
qb = load('rascunho/q2b_resultados.mat','out');
qc = load('rascunho/q2c_resultados.mat','out');
a = qa.out;
b = qb.out;
c = qc.out;
tA = a.y.Time;
tB = b.y.Time;
tC = c.y.Time;
teste_a = mod(tA,7200)>3601 & mod(tA,7200)<4199;
teste_b = mod(tB,7200)>3601 & mod(tB,7200)<4199;
teste_c = mod(tC,7200)>3601 & mod(tC,7200)<4199;
estavel_c = mod(tC,7200)>3900 & mod(tC,7200)<4199;
nome = 'logs/q2d.txt';
if isfile(nome), delete(nome); end
diary(nome);
cw('format short g','p_ch_max = [max(a.p_ch_teste.Data(teste_a)) max(b.p_ch_teste.Data(teste_b)) max(c.y.Data(teste_c))]', ...
    'p_ch_min_c = min(c.y.Data(teste_c))', ...
    'p_ch_faixa_regime = [min(c.y.Data(estavel_c)) max(c.y.Data(estavel_c))]', ...
    'q_ch_pico = 60000*[max(a.qc.Data) max(b.qc.Data) max(c.qc.Data)]', ...
    'q_t_pico = 60000*[max(a.qt.Data) max(b.qt.Data) max(c.qt.Data)]', ...
    'vol_ch_L = 1000*[trapz(tA,a.qc.Data) trapz(tB,b.qc.Data) trapz(tC,c.qc.Data)]', ...
    'q_ch_faixa_regime = 60000*[min(c.qc.Data(estavel_c)) max(c.qc.Data(estavel_c))]');
diary off;
f = figure('Visible','off','Color','w','Position',[50 50 920 560]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile;
plot(tA/60,a.p_ch_teste.Data,tB/60,b.p_ch_teste.Data,tC/60,c.y.Data,'LineWidth',1.65);
hold on; yline(3.5,'k:'); yline(12,'k--'); grid on;
xlim([60 70]); ylabel('Pressao (mca)'); title('Q2d - Primeiro comando do chuveiro');
legend('Abertas','Hermetica por gravidade','Pressurizada','Minimo','Referencia','Location','eastoutside');
nexttile;
plot(tA/60,60000*a.qc.Data,'LineWidth',1.6); hold on;
plot(tB/60,60000*b.qc.Data,'--','LineWidth',1.8);
plot(tC/60,60000*c.qc.Data,'LineWidth',1.65);
grid on; xlim([60 70]); ylabel('Vazao (L/min)'); xlabel('Tempo (min)');
legend('Abertas','Hermetica por gravidade','Pressurizada','Location','eastoutside');
salvar_fig('figs/q2d_comparacao.png',f); close(f);
