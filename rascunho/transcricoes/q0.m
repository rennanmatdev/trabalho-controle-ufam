%% q0_parametros
format long g
mat = [22250362 22251336 22252624 22250359];
D = mod(mat,100)
C = mod(mat,1000)
p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)),1:numel(mat))
p1 = p(1); p2 = p(2); p3 = p(3); p4 = p(4);
JL = sum(C)/(80*sum(D))
J = 0.008 + JL
obtido = [p JL J]
referencia = [9.2872928177 11.0840336134 11.8433734940 6.0847457627 0.1160911602 0.1240911602]
diferenca = obtido - referencia
