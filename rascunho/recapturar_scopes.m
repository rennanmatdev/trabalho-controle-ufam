function recapturar_scopes
% Exporta os Scopes dos ensaios apresentados no relatório.
addpath('simulink');
ensaios = {
    'q1_pmsm','q1';
    'q2a_boia','q2a';
    'q2b_fechada','q2b';
    'q2c_bomba','q2c';
    'q3a','q3a';
    'q3b_obs','q3b';
    'q4b_vel','q4b';
    'q4c_fimcurso','q4c'};
for j = 1:size(ensaios,1)
    mdl=ensaios{j,1};
    item=ensaios{j,2};
    load_system(mdl);
    open_system([mdl '/Scope_ry']); open_system([mdl '/Scope_u']);
    switch item
        case {'q2a','q2b'}
            set_param([mdl '/Scope_u'],'TimeSpan','2000');
            set_param([mdl '/Scope_ry'],'TimeSpan','2000');
            sim(mdl,'StopTime','2000');
        case 'q2c'
            q2_dados;
            x1s=0.5*H1;
            qs=12/Rc;
            x2s=fzero(@(x) x+Pg(x)-12*(1+R2h/Rc),[0 0.99*H2]);
            Hbs=Pg(x2s)-(h1+x1s-H2)+R1h*qs;
            ws=sqrt((Hbs+a2*qs^2)/a0);
            is=(rho*g*Hbs*qs/(eta*ws)+Bb*ws)/Kt;
            in = Simulink.SimulationInput(mdl);
            in = in.setModelParameter('StopTime','150','MaxStep','0.15');
            in = in.setBlockParameter([mdl '/Comando torneira'],'Amplitude','0');
            in = in.setBlockParameter([mdl '/Comando chuveiro'],'PhaseDelay','0');
            in = in.setBlockParameter([mdl '/Comando chuveiro'],'PulseWidth','99');
            in = in.setBlockParameter([mdl '/Referencia'],'Before','11.5');
            ql = 11.5/Rc;
            x2l = fzero(@(x) x+Pg(x)-11.5*(1+R2h/Rc),[0 0.99*H2]);
            hl = Pg(x2l)-(h1+x1s-H2)+R1h*ql;
            wl = sqrt((hl+a2*ql^2)/a0);
            il = (rho*g*hl*ql/(eta*wl)+Bb*wl)/Kt;
            sub = [mdl '/Planta hidropneumatica'];
            in = in.setBlockParameter([sub '/Nivel caixa 2'],'InitialCondition',num2str(x2l,17));
            in = in.setBlockParameter([sub '/Vazao no cano 1'],'InitialCondition',num2str(ql,17));
            in = in.setBlockParameter([sub '/Rotacao da bomba'],'InitialCondition',num2str(wl,17));
            in = in.setBlockParameter([mdl '/PI de pressao/Integral'],'InitialCondition',num2str(wl-ws,17));
            in = in.setBlockParameter([mdl '/PI de velocidade/Integral'],'InitialCondition',num2str(il-is,17));
            sim(in);
        otherwise
            sim(mdl);
    end
    scope_print(mdl,'Scope_ry',['figs/' item '_scope_real_ry.png']);
    scope_print(mdl,'Scope_u',['figs/' item '_scope_real_u.png']);
    close_system(mdl,0);
end
end
