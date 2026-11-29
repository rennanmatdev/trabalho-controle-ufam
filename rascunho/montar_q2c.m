function montar_q2c(mdl,x0,kp_par,kw_par)
q2_dados;
if bdIsLoaded(mdl), close_system(mdl,0); end
new_system(mdl);
add_block('simulink/Sources/Step',[mdl '/Referencia'],'Position',[32 92 77 127], ...
    'Time','0','Before','12','After','12');
for n = 1:2
    nomes = {'Comando torneira','Comando chuveiro'};
    add_block('simulink/Sources/Pulse Generator',[mdl '/' nomes{n}], ...
        'Position',[454 208+55*(n-1) 502 242+55*(n-1)], ...
        'Period','7200','PulseWidth','100/12','PhaseDelay',num2str(3600*(n-1)));
end
criar_pi([mdl '/PI de pressao'],kp_par,[155 85 272 153]);
criar_pi([mdl '/PI de velocidade'],kw_par,[338 85 460 153]);
sub = [mdl '/Planta hidropneumatica'];
add_block('built-in/Subsystem',sub,'Position',[566 86 720 324]);
for k = 1:3
    nomes = {'Corrente','Comando torneira','Comando chuveiro'};
    add_block('built-in/Inport',[sub '/' nomes{k}],'Port',num2str(k), ...
        'Position',[25 80+60*k 57 96+60*k]);
end
estados = {'Nivel caixa 1','Nivel caixa 2','Vazao no cano 1','Rotacao da bomba'};
limites = [H1 H2-1e-8 Inf Inf];
for k = 1:4
    y = 42+59*(k-1);
    add_block('simulink/Continuous/Integrator',[sub '/' estados{k}], ...
        'Position',[532 y 572 y+36],'InitialCondition',num2str(x0(k),17), ...
        'LimitOutput','on','LowerSaturationLimit','0','UpperSaturationLimit',num2str(limites(k),17));
end
add_block('simulink/Discontinuities/Relay',[sub '/Boia'],'Position',[190 20 229 56], ...
    'OnSwitchValue',num2str(-0.25*H1,17),'OffSwitchValue',num2str(-0.90*H1,17),'Orientation','left');
add_block('simulink/Math Operations/Gain',[sub '/Inverter nivel'],'Position',[289 21 326 55], ...
    'Gain','-1','Orientation','left');
add_block('simulink/Math Operations/Gain',[sub '/Bomba do poco'],'Position',[100 70 159 107], ...
    'Gain',num2str(Qb,17));
bloco_hidraulico([sub '/Rede de consumo'],'pressurizada',[202 285 329 405]);
bloco_hidraulico([sub '/Balancos e bomba'],'bomba',[380 78 485 266]);
ligar(sub,{'Nivel caixa 1/1','Inverter nivel/1';'Inverter nivel/1','Boia/1';'Boia/1','Bomba do poco/1'; ...
    'Nivel caixa 1/1','Balancos e bomba/1';'Vazao no cano 1/1','Balancos e bomba/2'; ...
    'Rotacao da bomba/1','Balancos e bomba/3';'Corrente/1','Balancos e bomba/4'; ...
    'Bomba do poco/1','Balancos e bomba/5';'Rede de consumo/1','Balancos e bomba/6'; ...
    'Rede de consumo/2','Balancos e bomba/7';'Rede de consumo/3','Balancos e bomba/8'; ...
    'Nivel caixa 2/1','Rede de consumo/1';'Comando torneira/1','Rede de consumo/2'; ...
    'Comando chuveiro/1','Rede de consumo/3'});
for k = 1:4
    add_line(sub,['Balancos e bomba/' num2str(k)],[estados{k} '/1'],'autorouting','on');
end
ports = {'P equivalente','Velocidade','Caixa 1','Caixa 2','Vazao cano 1','Torneira','Chuveiro','P no'};
origem = {'Rede de consumo/5','Rotacao da bomba/1','Nivel caixa 1/1','Nivel caixa 2/1', ...
    'Vazao no cano 1/1','Rede de consumo/2','Rede de consumo/3','Rede de consumo/4'};
for k = 1:numel(ports)
    y = 26+44*k;
    add_block('built-in/Outport',[sub '/' ports{k}],'Port',num2str(k),'Position',[667 y 701 y+18]);
    add_line(sub,origem{k},[ports{k} '/1'],'autorouting','on');
end
arrumar(sub,{});
ligar(mdl,{'Referencia/1','PI de pressao/1';'Planta hidropneumatica/1','PI de pressao/2'; ...
    'PI de pressao/1','PI de velocidade/1';'Planta hidropneumatica/2','PI de velocidade/2'; ...
    'PI de velocidade/1','Planta hidropneumatica/1';'Comando torneira/1','Planta hidropneumatica/2'; ...
    'Comando chuveiro/1','Planta hidropneumatica/3'});
add_block('simulink/Discontinuities/Relay',[mdl '/Protecao por nivel'], ...
    'OnSwitchValue',num2str(0.25*H1,17),'OffSwitchValue',num2str(0.10*H1,17), ...
    'OnOutputValue','1','OffOutputValue','0','Position',[420 405 465 440]);
ligar(mdl,{'Planta hidropneumatica/3','Protecao por nivel/1'; ...
    'Protecao por nivel/1','PI de pressao/3';'Protecao por nivel/1','PI de velocidade/3'});
registrar_sinal(mdl,'Protecao por nivel/1','habilitada',[530 408 610 440]);
registrar_sinal(mdl,'PI de pressao/1','omega_ref',[314 34 390 60]);
ligar_sinais(mdl,'Referencia/1','Planta hidropneumatica/1','PI de velocidade/1');
regs = {'omega','x1','x2','q12','qt','qc','p_no'};
for k = 1:numel(regs)
    registrar_sinal(mdl,['Planta hidropneumatica/' num2str(k+1)],regs{k},[841 116+45*k 925 146+45*k]);
end
add_block('simulink/Continuous/Integrator',[mdl '/Volume do chuveiro'],'Position',[840 488 885 525]);
add_line(mdl,'Planta hidropneumatica/7','Volume do chuveiro/1','autorouting','on');
registrar_sinal(mdl,'Volume do chuveiro/1','volume',[946 485 1025 519]);
arrumar(mdl,{'Registro_r',[34 27 110 57];'Registro_u',[475 25 547 53];'Scope_u',[579 21 624 61]; ...
    'Registro_y',[762 34 841 64];'Mux_ry',[895 28 908 90];'Scope_ry',[960 36 1010 80]});
set_param(mdl,'StopTime','86400','Solver','ode23tb','MaxStep','20','RelTol','2e-6', ...
    'AbsTol','1e-9','ReturnWorkspaceOutputs','on');
save_system(mdl,fullfile(pwd,'simulink',[mdl '.slx']));
end

function criar_pi(sub,ganhos,pos)
add_block('built-in/Subsystem',sub,'Position',pos);
add_block('built-in/Inport',[sub '/Referencia']);
add_block('built-in/Inport',[sub '/Medida'],'Port','2');
add_block('built-in/Inport',[sub '/Habilitada'],'Port','3');
add_block('built-in/Outport',[sub '/Comando']);
add_block('simulink/Math Operations/Product',[sub '/Liberar comando']);
add_block('simulink/Math Operations/Product',[sub '/Liberar integral']);
add_block('simulink/Continuous/Integrator',[sub '/Integral'],'InitialCondition','0');
bloco_hidraulico([sub '/Ganho e limitacao'],'pi',[130 65 235 125],ganhos);
ligar(sub,{'Referencia/1','Ganho e limitacao/1';'Medida/1','Ganho e limitacao/2'; ...
    'Integral/1','Ganho e limitacao/3';'Ganho e limitacao/1','Liberar comando/1'; ...
    'Ganho e limitacao/2','Liberar integral/1';'Habilitada/1','Liberar comando/2'; ...
    'Habilitada/1','Liberar integral/2';'Liberar comando/1','Comando/1';'Liberar integral/1','Integral/1'});
Simulink.BlockDiagram.arrangeSystem(sub);
end

function ligar(mdl,links)
for k = 1:size(links,1)
    add_line(mdl,links{k,1},links{k,2},'autorouting','on');
end
end
function arrumar(mdl,locais)
h = find_system(mdl,'SearchDepth',1,'FindAll','on','Type','block');
pos = get_param(h,'Position');
Simulink.BlockDiagram.arrangeSystem(mdl);
for k = 1:numel(h), set_param(h(k),'Position',pos{k}); end
for k = 1:size(locais,1), set_param([mdl '/' locais{k,1}],'Position',locais{k,2}); end
Simulink.BlockDiagram.routeLine(find_system(mdl,'SearchDepth',1,'FindAll','on','Type','line'));
end
