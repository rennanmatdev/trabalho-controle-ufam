function scope_print(modelo, blocoScope, arquivo, pos)
% Exporta a janela grafica do proprio Scope no R2024a.
% Abra os Scopes antes de simular para que recebam os dados.
if nargin < 4, pos = [100 120 900 560]; end
blk = [modelo '/' blocoScope];
open_system(blk);
drawnow;
f = findall(groot,'Type','figure','Name',blocoScope, ...
    'Tag','SIMULINK_SIMSCOPE_FIGURE');
assert(isscalar(f),'Figura do Scope %s nao localizada.',blk);
set(f,'Position',pos);
drawnow;
pasta = fileparts(arquivo);
if ~isempty(pasta) && ~exist(pasta,'dir'), mkdir(pasta); end
set(f,'InvertHardcopy','off');
print(f,arquivo,'-dpng','-r150');
d = dir(arquivo);
assert(~isempty(d) && d.bytes > 5000,'PNG do Scope nao salvo: %s',arquivo);
fprintf('OK Scope: %s (%d bytes)\n',arquivo,d.bytes);
end
