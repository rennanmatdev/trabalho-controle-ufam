function registrar_sinal(mdl,porta,nome,pos)
b = ['Registro_' nome];
add_block('simulink/Sinks/To Workspace',[mdl '/' b],'Position',pos, ...
    'VariableName',nome,'SaveFormat','Timeseries');
add_line(mdl,porta,[b '/1'],'autorouting','on');
end
