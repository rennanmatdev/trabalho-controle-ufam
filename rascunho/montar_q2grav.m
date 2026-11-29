function montar_q2grav(fechada)
% Monta os dois reservatorios, a histerese da boia e os pulsos de consumo.
q2_dados;
if fechada
    mdl = 'q2b_fechada';
    x20 = 0;
    limite2 = H2-1e-8;
    tipo='fechada';
else
    mdl = 'q2a_boia';
    x20 = H2;
    limite2 = H2;
    tipo='aberta';
end
if bdIsLoaded(mdl), close_system(mdl,0); end
new_system(mdl);
bloco_hidraulico([mdl '/Rede hidraulica'],tipo,[474 167 602 297]);
add_block('simulink/Sources/Pulse Generator',[mdl '/Comando torneira'], ...
    'Position',[305 235 351 267],'Period','7200','PulseWidth','100/12','PhaseDelay','0');
add_block('simulink/Sources/Pulse Generator',[mdl '/Comando chuveiro'], ...
    'Position',[305 299 351 331],'Period','7200','PulseWidth','100/12','PhaseDelay','3600');
add_block('simulink/Sources/Constant',[mdl '/Limite superior'], ...
    'Position',[45 25 108 55],'Value',num2str(0.9*H1,17));
add_block('simulink/Math Operations/Sum',[mdl '/Balanco caixa 1'], ...
    'Position',[320 89 349 119],'Inputs','+-');
add_block('simulink/Math Operations/Gain',[mdl '/Inverso A1'], ...
    'Position',[390 86 435 122],'Gain',num2str(1/A1,17));
integrador(mdl,'Nivel caixa 1',0.2*H1,H1,[490 86 540 122]);
add_block('simulink/Math Operations/Sum',[mdl '/Balanco caixa 2'], ...
    'Position',[693 175 723 211],'Inputs','+--');
add_block('simulink/Math Operations/Gain',[mdl '/Inverso A2'], ...
    'Position',[766 174 812 211],'Gain',num2str(1/A2,17));
integrador(mdl,'Nivel caixa 2',x20,limite2,[863 174 918 212]);
add_block('simulink/Math Operations/Gain',[mdl '/Inverte nivel 1'], ...
    'Position',[117 155 163 188],'Gain','-1','Orientation','left');
add_block('simulink/Discontinuities/Relay',[mdl '/Boia'], ...
    'Position',[46 155 87 188],'Orientation','left', ...
    'OnSwitchValue',num2str(-0.25*H1,17),'OffSwitchValue',num2str(-0.9*H1,17), ...
    'OnOutputValue','1','OffOutputValue','0');
add_block('simulink/Math Operations/Gain',[mdl '/Bomba do poco'], ...
    'Position',[156 87 223 123],'Gain',num2str(Qb,17));
links = {
    'Nivel caixa 1/1','Inverte nivel 1/1'; 'Inverte nivel 1/1','Boia/1';
    'Boia/1','Bomba do poco/1'; 'Bomba do poco/1','Balanco caixa 1/1';
    'Rede hidraulica/1','Balanco caixa 1/2'; 'Balanco caixa 1/1','Inverso A1/1';
    'Inverso A1/1','Nivel caixa 1/1'; 'Nivel caixa 1/1','Rede hidraulica/1';
    'Nivel caixa 2/1','Rede hidraulica/2'; 'Comando torneira/1','Rede hidraulica/3';
    'Comando chuveiro/1','Rede hidraulica/4'; 'Rede hidraulica/1','Balanco caixa 2/1';
    'Rede hidraulica/2','Balanco caixa 2/2'; 'Rede hidraulica/3','Balanco caixa 2/3';
    'Balanco caixa 2/1','Inverso A2/1'; 'Inverso A2/1','Nivel caixa 2/1'
};
for k = 1:size(links,1)
    add_line(mdl,links{k,1},links{k,2},'autorouting','on');
end
ligar_sinais(mdl,'Limite superior/1','Nivel caixa 1/1','Bomba do poco/1');
registrar_sinal(mdl,'Nivel caixa 2/1','x2',[984 174 1065 209]);
regs = {'q12','qt','qc','p_no','p_ch_teste'};
for k = 1:numel(regs)
    registrar_sinal(mdl,['Rede hidraulica/' num2str(k)],regs{k},[712 255+48*k 806 285+48*k]);
end
h = find_system(mdl,'SearchDepth',1,'FindAll','on','Type','block');
pos = get_param(h,'Position');
Simulink.BlockDiagram.arrangeSystem(mdl);
for k = 1:numel(h), set_param(h(k),'Position',pos{k}); end
locais = {'Registro_r',[128 25 200 55]; 'Registro_u',[242 38 304 67]; ...
    'Scope_u',[338 25 386 60]; 'Registro_y',[583 62 653 91]; ...
    'Mux_ry',[733 51 742 103]; 'Scope_ry',[794 53 844 99]};
for k = 1:size(locais,1), set_param([mdl '/' locais{k,1}],'Position',locais{k,2}); end
Simulink.BlockDiagram.routeLine(find_system(mdl,'SearchDepth',1,'FindAll','on','Type','line'));
set_param(mdl,'StopTime','86400','Solver','ode23t','MaxStep','20','RelTol','1e-7','AbsTol','1e-9', ...
    'ReturnWorkspaceOutputs','on');
agrupar_blocos(mdl,'Caixa 1',{'Balanco caixa 1','Inverso A1','Nivel caixa 1'});
agrupar_blocos(mdl,'Caixa 2',{'Balanco caixa 2','Inverso A2','Nivel caixa 2'});
Simulink.BlockDiagram.arrangeSystem(mdl);
save_system(mdl,fullfile(pwd,'simulink',[mdl '.slx']));
end

function integrador(mdl,nome,inicial,limite,pos)
add_block('simulink/Continuous/Integrator',[mdl '/' nome],'Position',pos, ...
    'InitialCondition',num2str(inicial,17),'LimitOutput','on', ...
    'LowerSaturationLimit','0','UpperSaturationLimit',num2str(limite,17));
end
