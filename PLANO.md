# PLANO — etapas (fazer em ordem, uma por vez)

Prazo: **30/11/2026**. Prioridade sugerida pelo esforço: Q3 → Q1 → Q4 → Q2 (a Q2 é a maior).
Em cada etapa: deduzir em `relatorio/qX.md` → digitar comandos com `diary` → Simulink → figuras → avaliação.

---

## Etapa 0 — Preparação e autoteste (ver SETUP_CODEX.md e PROMPTS.md, Prompt 0)
- `verificar_ambiente.m` → `logs/ambiente.txt` com tudo OK (Simulink, Control Toolbox, exportgraphics).
- `autoteste.m` → os 5 tipos de evidência funcionando (log com >>, LGR com ponto, diagrama, scope real, scope reserva).
- Criar as pastas da estrutura do AGENTS.md.
- Digitar os valores de `PARAMETROS.md` §1 e §2 com `cw` e conferir que p1..p4 e J_L batem com 10 casas.
- **Pronto quando:** `logs/q0_parametros.txt` mostra p1..p4 iguais aos de PARAMETROS.md e todos os PNG de `teste/` foram abertos e estão corretos.

## Etapa 1 — Q3 (planta dada, mais direta)
**a) Compensador (avanço/atraso/cancelamento), ζ = 0.5, e_ss ≤ 4% ao degrau**
1. Montar G(s) e conferir polos/zero/ganho DC com PARAMETROS.md §4.
2. LGR de G com `sgrid(0.5,[])`. Verificar se só o ganho resolve; se não, projetar avanço (condição
   de ângulo: Σ∠zeros − Σ∠polos = ±180°, mostrar a conta do ângulo que falta) e/ou atraso para o erro.
3. Escrever a equação do LGR: 1 + K·C'(s)G(s) = 0.
4. `rlocfind` no ponto com ζ = 0.5 → K e polos de malha fechada.
5. Verificar e_ss = 1/(1+Kp) ≤ 0.04 com Kp = lim s→0 C(s)G(s).
6. Simulink + `stepinfo` (Mp esperado ≈ 16.3% para ζ = 0.5 se os polos dominarem).

**b) Observador + realimentação de estados, e_ss = 0, ζ = 0.707**
1. Espaço de estados (declarar a forma). `rank(ctrb(A,B))`, `rank(obsv(A,C))`.
2. Polos desejados: par dominante com ζ = 0.707 (ωn escolhido e justificado) + polos restantes mais rápidos.
3. e_ss = 0: integrador (estado aumentado, `acker`/`place` em [A 0; -C 0]) **ou** Nbar. Explicar a escolha.
4. Observador: `L = place(A',C',polos_obs)'` com polos 2 a 5× mais rápidos.
5. Simulink com 2 casos: (i) realimentação do estado real; (ii) estado estimado, com **x0_planta ≠ x0_observador**
   (ex.: planta [1;0;0] e observador [0;0;0]). Mostrar a convergência do erro de estimação.
- **Pronto quando:** CHECKLIST da Q3 completo.

## Etapa 2 — Q1 (PMSM)
**a) Kc:** deduzir W/Iqs_r (PARAMETROS.md §2, já verificado). LGR com a equação de Kc, `rlocfind`.
Critério: polos elétricos bem mais rápidos que o polo mecânico e bem amortecidos (justificar).
Mostrar a FT da malha interna resultante.
**b) C1(s):** PI (tipo 0 → precisa de integrador). Escolher o zero do PI (ex.: cancelar/aproximar do polo
mecânico lento), escrever 1 + Kp·[(s+z)/s]·Gint(s) = 0, LGR com `hold on` sobre o anterior, `rlocfind` em ζ = 0.707.
**c) Pré-filtro** F(s) = z/(s+z) na referência para cancelar o zero do PI em malha fechada; comparar
o overshoot com e sem F.
**d) Avaliação:** stepinfo, corrente/u(t) máximo, comparação com e sem Kc e com e sem pré-filtro.

## Etapa 3 — Q4 (Portão pivotante robô, opção 2)
**a) Modelo:** motor DC (elétrica + mecânica) + redutor 1:40 (sem fim/coroa, irreversível) + pneu (raio r_w
adotado) + portão girando no pivô (J_portão = Mp·a²/3). Deduzir J_eq e B_eq refletidos ao eixo do motor e a FT
ω_motor/Va. Relações: θ̇_portão = r_w·ω_coroa/a; deslocamento da ponta = a·θ.
**b) Velocidade:** PI, e_ss = 0, ts ≤ 4 s, referência 25 rpm na coroa (1000 rpm no motor). LGR + rlocfind.
Simulink: degrau.
**c) On/off com fim de curso:** lógica com relé/Stateflow ou com blocos lógicos: abrir até θ = 90°, parar,
fechar até 0°, parar. Gráficos de θ(t) (rotacional) e do deslocamento da ponta/pneu (translacional) num ciclo completo.
**d) Ajuste dos sensores:** considerar a parada (a inércia do motor continua girando depois do desligamento;
a sem fim/coroa trava). Posicionar os fins de curso antes do batente com uma margem calculada pela distância de
frenagem simulada, de modo que o portão não fique entreaberto nem force o batente.
(Observação: "pinhão sair da cremalheira" é do deslizante; no robô, o análogo é o pneu não ultrapassar o curso/batente. Comentar isso.)

## Etapa 4 — Q2 (hidráulica — a maior)
Base: PARAMETROS.md §3 e suposições §6. **Tudo em SI.**
**a) Caixas abertas, gravidade:**
- Estados: h1, h2. A1·ḣ1 = Qb·u_boia − q12; A2·ḣ2 = q12 − q_torn − q_chuv.
- q12 = ΔP12/R_cano1_total com ΔP12 = ρg(h1 + desnível − h2) (definir a geometria e declarar); q12 ≥ 0.
- Consumo: q_k = ρg·(pressão disponível)/(R_cano2 + R_ponto_k)·comando_k(t), onde comando_k é um trem de pulsos.
- Chuveiro só funciona se a pressão for ≥ 3.5 mca (senão q_chuv = 0).
- Boia com histerese (Relay: desliga a 0.9·H1, liga a 0.25·H1). Saturação dos níveis em [0, H] (Integrator com limites).
- Gráficos: níveis e vazões.
**b) Caixa 2 fechada (politrópico n = 1.2):** ar com p·V^1.2 = p0·V0^1.2; a pressão do ar soma à coluna d'água.
Mesmos pulsos de carga. Comparar com o item a.
**c) Bomba com inversor:** estados + w (bomba) e q no cano 1 (inertância Lh·ℓ1). Malha interna de velocidade (PI) e
externa de pressão (PI), referência 12 mca no chuveiro. Linearizar em torno do ponto de operação (`linmod`/derivação
analítica) para projetar no LGR; validar no modelo não linear.
**d) Avaliação:** comparar a vazão e a pressão no chuveiro nos 3 casos; verificar se a gravidade sozinha atinge 3.5 mca.

## Etapa 5 — Montagem do relatório
Montar o documento (Word) com, para cada questão: dedução → comandos e respostas → LGRs → Simulink → gráficos →
avaliação. Incluir na abertura a tabela de matrículas e a lista de suposições. Exportar como um único PDF.
