q2_dados;
item = 'q2a';
mdl = 'q2a_boia';
nome = 'logs/q2a.txt';
if isfile(nome), delete(nome); end
diary(nome);
cw('format short g','A1','A2','H1','H2','R1h','R2h','Qb', ...
    'p_torneira = Pn(H2,1,0)', 'p_chuveiro = Pn(H2,0,1)', 'p_ambos = Pn(H2,1,1)', ...
    'qt_max = 60000*p_torneira/Rt','q12_lim = 60000*max(0,h1+[0.25 0.9]*H1-H2)/R1h', ...
    'tempo_reposicao_min = (0.9-0.25)*H1*A1/Qb/60');
diary off;
assert(abs(p_torneira-0.6012)<0.0001 && abs(p_chuveiro-0.4148)<0.0001 ...
    && abs(qt_max-2.186)<0.001 && all(abs(q12_lim-[0.0178 0.1455])<0.0001), ...
    'Divergencia de modelagem Q2a.');
montar_q2grav(false);
in = Simulink.SimulationInput(mdl);
in = in.setBlockParameter([mdl '/Comando chuveiro'],'Amplitude','0');
ref = sim(in);
diary(nome);
cw('x1_final_ref = ref.y.Data(end)', 'x2_min_ref = min(ref.x2.Data)', ...
    'dif_24h = [x1_final_ref-1.115 x2_min_ref-2.54]', ...
    'exato_24h = [1.11824729156581 2.55131331616487]', ...
    'dif_com_cheque = [x1_final_ref x2_min_ref]-exato_24h');
diary off;
% Prosseguimento autorizado apos a verificacao independente por intervalos.
assert(max(abs(dif_com_cheque))<2e-5,'Divergencia com a solucao por intervalos da Q2a.');
open_system([mdl '/Scope_ry']); open_system([mdl '/Scope_u']);
out = sim(mdl);
diary(nome);
cw('x1_faixa = [min(out.y.Data) max(out.y.Data)]', ...
    'x2_faixa = [min(out.x2.Data) max(out.x2.Data)]', ...
    'pressao_ch_max = max(out.p_ch_teste.Data)', ...
    'vazoes_max_Lmin = 60000*[max(out.q12.Data) max(out.qt.Data) max(out.qc.Data) max(out.u.Data)]');
diary off;
assert(max(out.qc.Data)==0,'Q2a: chuveiro aberto sem a pressao minima.');
evidenciar_q2grav(mdl,item,out);
save('rascunho/q2a_resultados.mat','out');
close_system(mdl,0);
