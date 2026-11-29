q2_dados;
addpath('simulink');
if ~exist('casos_boia','var'), casos_boia=1:2; end
for k=casos_boia
    modelos={'q2a_boia','q2b_fechada'};
    mdl=modelos{k};
    item=sprintf('q2%c','a'+k-1);
    load_system(mdl);
    open_system([mdl '/Scope_ry']); open_system([mdl '/Scope_u']);
    set_param([mdl '/Scope_u'],'TimeSpan','2000');
    set_param([mdl '/Scope_ry'],'TimeSpan','2000');
    arq=['logs/' item '_boia.txt'];
    if isfile(arq), delete(arq); end
    diary(arq);
    cw('format long g','limiares = [0.25 0.90]*H1', ...
        'zoom = sim(mdl,''StopTime'',''2000'');', ...
        't_zoom = zoom.u.Time;', 'boia_zoom = zoom.u.Data>0;', ...
        'desliga_zoom_s = t_zoom(find(diff(boia_zoom)<0,1)+1)');
    diary off;
    scope_print(mdl,'Scope_ry',['figs/' item '_scope_real_ry.png']);
    scope_print(mdl,'Scope_u',['figs/' item '_scope_real_u.png']);
    grafico_boia(zoom,limiares,1,'Tempo (s)',['figs/' item '_boia_zoom.png']);
    if k==1
        close_system([mdl '/Scope_ry']); close_system([mdl '/Scope_u']);
        diary(arq);
        cw('ciclo = sim(mdl,''StopTime'',''691200'');', ...
            't_boia = ciclo.u.Time;', 'boia = ciclo.u.Data>0;', ...
            't_desliga_s = t_boia(find(diff(boia)<0,1)+1)', ...
            't_religa_s = t_boia(find(diff(boia)>0,1)+1)', ...
            'lambda = 1/(A1*R1h); hzero = H2-h1;', ...
            't_abastecimento_s = -log((Qb*R1h-0.90*H1+hzero)/(Qb*R1h-0.20*H1+hzero))/lambda;', ...
            't_liga_seguinte = t_abastecimento_s-log((0.25*H1-hzero)/(0.9*H1-hzero))/lambda', ...
            'diferenca_percentual = 100*(t_religa_s-t_liga_seguinte)/t_liga_seguinte', ...
            'nivel_nas_comutacoes = ciclo.y.Data([find(diff(boia)<0,1) find(diff(boia)>0,1)]+1)');
        diary off;
        assert(~isempty(t_desliga_s) && ~isempty(t_religa_s) && abs(diferenca_percentual)<3,'C3: ciclo aberto fora da faixa.');
        grafico_boia(ciclo,limiares,86400,'Tempo (dias)','figs/q2a_boia_ciclo.png');
    else
        % Estimativa por integracao independente dos balancos a cada comutacao da torneira.
        % O chuveiro permanece fechado, conforme a pressao maxima de teste da Q2b.
        diary(arq);
        cw('estado = [zoom.y.Data(end);zoom.x2.Data(end)]; t_atual=t_zoom(end);', ...
            'retencao = @(v) max(0,h1+v(1)-H2-Pg(v(2)))/R1h;', ...
            'balanco = @(v,ut) [-retencao(v)/A1; (retencao(v)-ut*Pn(v(2)+Pg(v(2)),ut,0)/Rt)/A2];', ...
            'opcoes = odeset(''RelTol'',1e-8,''AbsTol'',1e-10);');
        diary off;
        comando=['while estado(1)>limiares(1) && t_atual<365*86400, ' ...
            'inicio=7200*floor(t_atual/7200); ut=mod(t_atual,7200)<600; ' ...
            'fim=inicio+600*ut+7200*(1-ut); ' ...
            'sol=ode45(@(t,x) balanco(x,ut),[t_atual fim],estado,opcoes); ' ...
            'estado=sol.y(:,end); if estado(1)<=limiares(1), ' ...
            't_atual=fzero(@(t) deval(sol,t,1)-limiares(1),[t_atual fim]); estado=deval(sol,t_atual); ' ...
            'else, t_atual=fim; end; end'];
        diary(arq);
        cw(comando,'estimativa_religa_s = t_atual','estimativa_religa_dias = t_atual/86400','nivel_estimado_religa = estado(1)');
        diary off;
        if estimativa_religa_dias<=30
            close_system([mdl '/Scope_ry']); close_system([mdl '/Scope_u']);
            diario=['segunda = sim(mdl,''StopTime'',''' num2str(ceil(1.02*t_atual)) ''');'];
            diary(arq);
            cw(diario, 't_segunda = segunda.u.Time;', 'boia_segunda = segunda.u.Data>0;', ...
                't_religa_fechada_s = t_segunda(find(diff(boia_segunda)>0,1)+1)');
            diary off;
            assert(~isempty(t_religa_fechada_s),'C3: a caixa fechada nao religou na janela prevista.');
            grafico_boia(segunda,limiares,86400,'Tempo (dias)','figs/q2b_boia_ciclo.png');
        end
    end
    close_system(mdl,0);
end

function grafico_boia(out,limiares,escala,unidade,arquivo)
f=figure('Visible','off','Color','w','Position',[50 50 940 720]);
tiledlayout(3,1,'TileSpacing','compact','Padding','compact');
tempo=out.y.Time/escala;
nexttile; plot(tempo,out.y.Data,'LineWidth',1.6); hold on;
yline(limiares(1),'--','25%'); yline(limiares(2),':','90%'); grid on;
ylim([0.15 1.60]); ylabel('Nível x_1 (m)'); title('Comutação por nível na caixa 1'); xlim([0 tempo(end)]);
nexttile; stairs(tempo,double(out.u.Data>0),'LineWidth',1.6); grid on;
ylabel('Comando da boia'); yticks([0 1]); ylim([-0.12 1.12]); xlim([0 tempo(end)]);
nexttile; plot(tempo,out.x2.Data,'LineWidth',1.5); grid on;
ylabel('Nível x_2 (m)'); xlabel(unidade); xlim([0 tempo(end)]);
salvar_fig(arquivo,f); close(f);
end
