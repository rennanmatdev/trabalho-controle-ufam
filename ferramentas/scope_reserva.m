function scope_reserva(t,r,y,u,prefixo,nomeY,nomeU)
% Compara referencia e saida e mostra separadamente a entrada da planta.
if nargin < 6, nomeY = 'y(t)'; end
if nargin < 7, nomeU = 'u(t)'; end
t = t(:);
r = r(:);
y = y(:);
u = u(:);
if isscalar(r), r = repmat(r,size(t)); end
if isscalar(u), u = repmat(u,size(t)); end
assert(isequal(size(t),size(r),size(y),size(u)), 'Os sinais devem usar o mesmo vetor de tempo.');
f1 = figure('Visible','off','Name','Scope 1: r(t) e y(t)','Color','w');
ax = axes(f1);
hr = plot(ax,t,r,'--','Color',[0 0.45 0.74],'LineWidth',1.5);
hold(ax,'on');
hy = plot(ax,t,y,'Color',[0.85 0.33 0.10],'LineWidth',1.5);
legend(ax,[hr hy],{'r(t) referência','y(t) saída'},'Location','best');
preparar_eixos(ax,t,nomeY);
ys = [r(:);y(:)];
folga = max(max(ys)-min(ys),max(abs(ys))*0.05+eps)*0.06;
ylim(ax,[min(ys)-folga max(ys)+folga]);
title(ax,'Scope 1: referência r(t) e saída y(t)');
salvar_fig([prefixo '_scope_ry.png'],f1);
close(f1);

f2 = figure('Visible','off','Name','Scope 2: u(t)','Color','w');
ax = axes(f2);
plot(ax,t,u,'Color',[0 0.45 0.74],'LineWidth',1.5);
preparar_eixos(ax,t,nomeU);
title(ax,'Scope 2: sinal de controle u(t)');
salvar_fig([prefixo '_scope_u.png'],f2);
close(f2);
end

function preparar_eixos(ax,t,unidade)
grid(ax,'on');
ax.Toolbar.Visible = 'off';
ax.XAxis.Exponent = 0;
ax.YAxis.Exponent = 0;
xlim(ax,[t(1) t(end)]);
xlabel(ax,'t (s)');
ylabel(ax,unidade);
end
