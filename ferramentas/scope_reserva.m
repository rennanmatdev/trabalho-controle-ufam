function scope_reserva(t, r, y, u, prefixo, nomeY, nomeU)
% SCOPE_RESERVA  Gráficos no formato exigido, a partir de sinais logados (To Workspace / logsout):
%   Figura 1 = "Scope 1": r(t) e y(t) JUNTOS;  Figura 2 = "Scope 2": u(t).
%   Usar SEMPRE junto com o print real do scope (ou no lugar dele, se scope_print falhar).
%   scope_reserva(t, r, y, u, 'figs/q1', '\omega (rad/s)', 'i_{qs,r} (A)')
if nargin < 6, nomeY = 'y(t)'; end
if nargin < 7, nomeU = 'u(t)'; end
f1 = figure('Name', 'Scope 1: r(t) e y(t)', 'Color', 'w');
plot(t, r, '--', 'LineWidth', 1.5); hold on; plot(t, y, 'LineWidth', 1.5); grid on;
legend('r(t) referência', 'y(t) saída', 'Location', 'best');
xlabel('t (s)'); ylabel(nomeY); title('Scope 1: referência r(t) e saída y(t)');
salvar_fig([prefixo '_scope_ry.png'], f1);
f2 = figure('Name', 'Scope 2: u(t)', 'Color', 'w');
plot(t, u, 'LineWidth', 1.5); grid on;
xlabel('t (s)'); ylabel(nomeU); title('Scope 2: sinal de controle u(t)');
salvar_fig([prefixo '_scope_u.png'], f2);
end
