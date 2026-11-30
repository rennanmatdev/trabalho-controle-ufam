# CHECKLIST de entrega (marcar [x] ao concluir)

## Etapa 0 — Preparação e autoteste
- [x] MATLAB R2024a, Simulink e Control System Toolbox verificados
- [x] Transcrição, LGR, diagrama e exportações dos Scopes verificados
- [x] Parâmetros de matrícula confirmados no MATLAB

## Geral (pág. 1 do PDF)
- [x] Um único PDF da equipe pronto para entrega em 30/11/2026
- [x] Nomes e matrículas na ordem usada (Diogo, João, Sofia, Rennan)
- [x] Capa formatada com base no Lab 2
- [x] Lista de suposições adotadas (PARAMETROS.md §6)
- [x] Desenvolvimento analítico dos modelos das plantas
- [x] Cálculos como **comando + resposta do MATLAB** (copy/paste), **sem scripts**
- [x] Capturas do Command Window do MATLAB para as quatro questões no apêndice
- [x] Equações dos LGRs num editor de equações
- [x] LGRs com o ponto do `rlocfind` marcado + ganho e polos mostrados
- [x] `hold on` quando houver mais de um ganho
- [x] Diagrama do Simulink + Scope com r(t) e y(t) juntos + Scope separado com u(t)
- [x] Avaliação de desempenho × especificações em cada questão

## Q1 — PMSM
- [x] Modelo e FT da malha interna deduzidos (com G1 = 1/(Rs+sLq), J = Jm + J_L)
- [x] a) LGR de Kc + equação + rlocfind + justificativa
- [x] b) C(s) com e_ss = 0 ao degrau e ζ = 0.707 (LGR + equação + rlocfind)
- [x] c) Pré-filtro para reduzir o overshoot do zero (comparação com e sem)
- [x] d) Avaliação de desempenho
- [x] Simulink + scopes

## Q2 — Hidráulica
- [x] Tabela de parâmetros (R1, h1, Qb, R2, H2, bitolas, ℓ, N, resistências totais) em SI
- [x] a) Modelo de estado não linear (caixas abertas) + boia 90%/25% + saturações + pulsos de torneira/chuveiro
- [x] a) Gráficos de níveis e vazões; regra do chuveiro de 3.5 mca
- [x] b) Caixa 2 fechada, politrópico n = 1.2, mesma carga
- [x] c) Bomba + PI de pressão + PI de velocidade, referência 12 mca (LGRs + rlocfind)
- [x] d) Avaliação comparando os casos a, b e c

## Q3
- [x] G(s) com p1..p4 (valores conferidos)
- [x] a) Compensador, ζ = 0.5, e_ss ≤ 4% (conta do ângulo, LGR, rlocfind, verificação de Kp)
- [x] b) Espaço de estados, controlabilidade e observabilidade
- [x] b) Realimentação de estados com e_ss = 0 e ζ = 0.707
- [x] b) Observador; simulação com estado real E com estado estimado (condições iniciais diferentes)
- [x] Simulink + scopes + avaliação

## Q4 — Portão (opção 2: pivotante robô)
- [x] Cálculo da opção: 1 + mod(181,5) = 2
- [x] a) Modelo (motor + redutor 1:40 + pneu + portão no pivô), Mp = 45,0532137 kg
- [x] b) Controlador de velocidade: e_ss = 0, ts ≤ 4 s, 25 rpm; resposta ao degrau
- [x] c) On/off com fins de curso; posição rotacional e translacional num ciclo; interpretação
- [x] d) Ajuste dos fins de curso (sem entreaberto, sem forçar o batente)

## Correções v2
- [x] C-MAT — referências conferidas no MATLAB, Q1 e Q3 reprojetadas e Q4 regerada. Fontes e logs validados.

- [x] C-BLK — equações e PIs em blocos padrão, equivalência verificada e interiores dos subsistemas exportados.
- [x] C2 — proteção em 0,15546/0,38865 m, 11 bloqueios conferidos em 24 h, degrau local revalidado.
- [x] C3 — zoom de 2.000 s e dois ciclos Simulink, com religação aos 7,442 e 25,969 dias.
- [x] C-CMD — 23 transcrições com 578 comandos. Extração das linhas `>>` e reexecução em MATLAB limpo passaram na Q1, Q2, Q3 e Q4.
- [x] C4 — 16 capturas dos Scopes com fundo escuro, abertas e conferidas.
- [x] C5 — quatro transcrições regeneradas com cw e diary, sem os três trechos de limpeza.
- [x] C6 — escala já atendida na C-MAT. Degrau de 100 rad/s com picos de 45,091 A e 56,04 V no caso com pré-filtro.
- [x] C-PREM — premissas sobre FOC, unidades, pontos de consumo e curso do portão incluídas na abertura.
- [x] C-TXT — introdução geral, hipóteses e escolhas por item, quatro conclusões e síntese das especificações. As 69 figuras e 13 tabelas estão numeradas e citadas. Tempos da Q3 conferidos com os logs.
- [x] C-CW — quatro capturas v2 obtidas no MATLAB Desktop e inspecionadas.
- [x] C7 — Word COM indisponível. DOCX com 429 equações nativas e PDF exportado pelo LibreOffice com as vírgulas decimais conferidas.
- [x] C8 — PDF e DOCX finais conferidos. São 99 páginas, 69 figuras e 13 tabelas. Os logs finais passaram no MATLAB limpo para as quatro questões. As fontes de verdade v2 coincidem com o ZIP.

## Correções v4
- [x] Item 1 — revisão externa integrada nas fontes e PDF LaTeX compilado.
- [x] Item 2 — comparação antecipada removida da Q2a.
- [x] Item 3 — comparações com constantes digitadas removidas do corpo.
- [x] Item 4 — verificações numéricas reunidas em apêndice.
- [x] Item 5 — cinco LGRs refeitos com `rlocus`, `hold on` e registros `cw` antes das figuras.
- [x] Item 6 — F1: PIs da Q2c limitados a 58,096 rad/s e 961,7 A, simulação de 24 h e comparação Q2d atualizadas; F10: dois Scopes reais do ramo medido da Q3b; F13: acentos dos gráficos e unidade de $10^{-3}$ grau na Q4d. PDF LaTeX recompilado e páginas alteradas conferidas.
