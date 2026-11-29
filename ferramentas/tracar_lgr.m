function h = tracar_lgr(sistema,ganhos,cor)
% Usa os polos retornados por rlocus para que a exportacao em lote seja fiel.
r = rlocus(sistema,ganhos);
h = plot(real(r.'),imag(r.'),'-','Color',cor,'LineWidth',1.6);
hold on;
p = pole(sistema);
z = zero(sistema);
plot(real(p),imag(p),'x','Color',cor,'MarkerSize',6,'HandleVisibility','off');
plot(real(z),imag(z),'o','Color',cor,'MarkerSize',6,'HandleVisibility','off');
grid on;
xlabel('Parte real (s^{-1})');
ylabel('Parte imaginaria (s^{-1})');
end
