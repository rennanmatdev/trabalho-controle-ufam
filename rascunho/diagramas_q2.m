function diagramas_q2(mdl,prefixo)
% Exporta a hierarquia para que as equacoes possam ser lidas no relatorio.
subs=find_system(mdl,'LookUnderMasks','none','BlockType','SubSystem');
caminhos=[{mdl};subs(:)];
for indice=1:numel(caminhos)
    caminho=caminhos{indice};
    if strcmp(caminho,mdl)
        sufixo='simulink';
    elseif strcmp(caminho,[mdl '/Planta hidropneumatica'])
        sufixo='planta';
    else
        sufixo=lower(regexprep(caminho(numel(mdl)+2:end),'[^a-zA-Z0-9]+','_'));
    end
    print_modelo(caminho,[prefixo '_' sufixo '.png']);
end
end