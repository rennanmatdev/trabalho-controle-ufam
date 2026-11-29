function evidenciar_q2grav(mdl,item,out)
q2_dados;
p = ['figs/' item];
scope_print(mdl,'Scope_ry',[p '_scope_real_ry.png']);
scope_print(mdl,'Scope_u',[p '_scope_real_u.png']);
print_modelo(mdl,[p '_simulink.png']);
scope_reserva(out.y.Time,out.r.Data,out.y.Data,60000*out.u.Data,p, ...
    'Nivel da caixa 1 (m)','Vazao da bomba do poco (L/min)');

th = out.y.Time/3600;
f = figure('Visible','off','Color','w','Position',[50 50 950 650]);
tiledlayout(3,1,'TileSpacing','compact','Padding','compact');
nexttile;
plot(th,out.y.Data,'LineWidth',1.5); hold on;
plot(th,out.x2.Data,'LineWidth',1.5); yline(0.25*H1,'k:'); yline(0.9*H1,'k--');
grid on; ylabel('Nivel (m)'); title([upper(item) ' - Niveis e vazoes em 24 h']);
legend('Caixa 1','Caixa 2','Religa boia','Desliga boia','Location','best');
nexttile;
plot(th,60000*out.q12.Data,th,60000*out.qt.Data,th,60000*out.qc.Data,'LineWidth',1.3);
grid on; ylabel('Vazao (L/min)'); legend('Cano 1','Torneira','Chuveiro','Location','best');
nexttile;
plot(th,out.p_ch_teste.Data,'LineWidth',1.4); hold on; yline(3.5,'k--');
grid on; ylabel('Pressao (mca)'); xlabel('Tempo (h)');
legend('Se o chuveiro abrisse','Minimo do chuveiro','Location','best');
salvar_fig([p '_niveis_vazoes.png'],f); close(f);
end
