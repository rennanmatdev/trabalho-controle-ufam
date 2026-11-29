function h = funcao_simulink(mdl,nome,codigo,pos)
b = [mdl '/' nome];
h = add_block('simulink/User-Defined Functions/MATLAB Function',b,'Position',pos);
raiz = sfroot;
chart = raiz.find('-isa','Stateflow.EMChart','Path',b);
chart.Script = codigo;
end
