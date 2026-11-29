function agrupar_blocos(sistema,nome,blocos)
antes=find_system(sistema,'SearchDepth',1,'BlockType','SubSystem');
h=cellfun(@(b) getSimulinkBlockHandle([sistema '/' b]),blocos);
Simulink.BlockDiagram.createSubsystem(h);
depois=find_system(sistema,'SearchDepth',1,'BlockType','SubSystem');
novo=setdiff(depois,antes);
assert(isscalar(novo),'Falha ao identificar o subsistema.');
set_param(novo{1},'Name',nome);
Simulink.BlockDiagram.arrangeSystem([sistema '/' nome]);
end
