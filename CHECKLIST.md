# CHECKLIST de entrega (marcar [x] ao concluir)

## Etapa 0 — Preparação e autoteste
- [x] MATLAB R2024a, Simulink e Control System Toolbox verificados
- [x] Transcrição, LGR, diagrama e exportações dos Scopes verificados
- [x] Parâmetros de matrícula confirmados no MATLAB

## Geral (pág. 1 do PDF)
- [ ] Um único PDF da equipe, entregue até 30/11/2026
- [ ] Nomes e matrículas na ordem usada (Diogo, João, Sofia, Rennan)
- [ ] Lista de suposições adotadas (PARAMETROS.md §6)
- [ ] Desenvolvimento analítico dos modelos das plantas
- [ ] Cálculos como **comando + resposta do MATLAB** (copy/paste), **sem scripts**
- [ ] Equações dos LGRs num editor de equações
- [ ] LGRs com o ponto do `rlocfind` marcado + ganho e polos mostrados
- [ ] `hold on` quando houver mais de um ganho
- [ ] Diagrama do Simulink + Scope com r(t) e y(t) juntos + Scope separado com u(t)
- [ ] Avaliação de desempenho × especificações em cada questão

## Q1 — PMSM
- [x] Modelo e FT da malha interna deduzidos (com G1 = 1/(Rs+sLq), J = Jm + J_L)
- [x] a) LGR de Kc + equação + rlocfind + justificativa
- [x] b) C(s) com e_ss = 0 ao degrau e ζ = 0.707 (LGR + equação + rlocfind)
- [x] c) Pré-filtro para reduzir o overshoot do zero (comparação com e sem)
- [x] d) Avaliação de desempenho
- [x] Simulink + scopes

## Q2 — Hidráulica
- [ ] Tabela de parâmetros (R1, h1, Qb, R2, H2, bitolas, ℓ, N, resistências totais) em SI
- [ ] a) Modelo de estado não linear (caixas abertas) + boia 90%/25% + saturações + pulsos de torneira/chuveiro
- [ ] a) Gráficos de níveis e vazões; regra do chuveiro de 3.5 mca
- [ ] b) Caixa 2 fechada, politrópico n = 1.2, mesma carga
- [ ] c) Bomba + PI de pressão + PI de velocidade, referência 12 mca (LGRs + rlocfind)
- [ ] d) Avaliação comparando os casos a, b e c

## Q3
- [x] G(s) com p1..p4 (valores conferidos)
- [x] a) Compensador, ζ = 0.5, e_ss ≤ 4% (conta do ângulo, LGR, rlocfind, verificação de Kp)
- [x] b) Espaço de estados, controlabilidade e observabilidade
- [x] b) Realimentação de estados com e_ss = 0 e ζ = 0.707
- [x] b) Observador; simulação com estado real E com estado estimado (condições iniciais diferentes)
- [x] Simulink + scopes + avaliação

## Q4 — Portão (opção 2: pivotante robô)
- [x] Cálculo da opção: 1 + mod(181,5) = 2
- [x] a) Modelo (motor + redutor 1:40 + pneu + portão no pivô), Mp = 40.10 kg
- [x] b) Controlador de velocidade: e_ss = 0, ts ≤ 4 s, 25 rpm; resposta ao degrau
- [x] c) On/off com fins de curso; posição rotacional e translacional num ciclo; interpretação
- [x] d) Ajuste dos fins de curso (sem entreaberto, sem forçar o batente)
