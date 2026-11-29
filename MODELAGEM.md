# MODELAGEM — modelos de referência das plantas (Q1, Q2, Q3, Q4)

> **Versão v2 (leitura corrigida de pᵢ e J_L; ver PARAMETROS.md §6, item 2). Q2 não mudou.**
> **O Codex deve seguir ESTES modelos.** Eles foram deduzidos e conferidos: álgebra simbólica (sympy) e
> números (`calc/modelagem.py`). Aqui está **só a modelagem das plantas**; o projeto dos controladores é com o Codex.
> **Regra:** antes de projetar qualquer controlador, o Codex reproduz no MATLAB os **valores de referência** (marcados
> com ✔) e grava a comparação no log. Se algum número não bater, **PARE e avise**. Não ajuste o modelo para "fazer bater".
> As suposições estão em `PARAMETROS.md` §6 e devem ir para o relatório.

---

## Q1 — PMSM: ver `PARAMETROS.md` §2
O modelo já está deduzido e **verificado simbolicamente**. ✔ (v2, J = 0.1240911602) Polos com Kc = 0: −250, −142.219, −0.79936; zero do LGR de Kc: −0.161172.

## Q3 — planta dada: ver `PARAMETROS.md` §4
✔ (v2) Polos −0.953203 ± j2.894598 e −0.760593; zero −9.287293; G(0) = 65.7382.
Para o item b), use `[A,B,C,D] = tf2ss(num,den)` (forma canônica controlável) e escreva A, B, C no relatório.
Confira com `ss2tf(A,B,C,D)`, que deve devolver a mesma G(s).

---

## Q4 — Portão pivotante robô (opção 2)

### Hipóteses (declarar no relatório)
- O portão (placa rígida 3.00 × 2.5 m, massa Mp) gira em torno de um **eixo vertical** no pivô. **Não há torque da gravidade.**
- O motor e o redutor ficam na extremidade livre, a a = 3.0 m do pivô. O pneu (raio r_w = **0.075 m**, adotado) rola sem deslizar.
- Sem fim/coroa com N = 40, **irreversível** (autotravante) e com rendimento não dado, adotado ideal.
- Atritos do pivô e de rolamento desprezados (B_eq = Bm). Massa do conjunto motor e redutor desprezada.

### Cinemática
ω_c = ω_m/N; v_ponta = r_w·ω_c; θ̇ = v_ponta/a = **k·ω_m**, com **k = r_w/(a·N) = 6.25e−4**
Deslocamento translacional da ponta: x = a·θ (arco).

### Inércia refletida (pela energia cinética)
J_portão = Mp·a²/3 = **135.159641 kg·m²** (Mp = 45.0532137 kg, v2) (placa girando em torno da borda)
½·J_portão·θ̇² = ½·J_portão·k²·ω_m²  ⇒  J_ref = J_portão·k² = **5.279673e−5 kg·m²**
**J_eq = Jm + J_ref = 0.02505280 kg·m²** (o portão quase não pesa no motor por causa da relação de 1600:1 entre ω_m e θ̇, já que 1/k = a·N/r_w = 1600).

### Equações (verificadas simbolicamente)
La·di/dt = Va − Ra·i − Kb·ω_m
J_eq·dω_m/dt = Ki·i − Bm·ω_m
θ̇ = k·ω_m

**ω_m(s)/Va(s) = Ki / [ (La·s + Ra)(J_eq·s + Bm) + Ki·Kb ]**
✔ = 1.43697e6 / (s² + 8047.9 s + 742432) · polos **−7954.565 e −93.334** · ganho DC **1.935484 rad/s por V**
θ(s)/Va(s) = k·ω_m(s)/(s·Va(s))

### Números de referência ✔
- Referência de velocidade: 25 rpm na coroa → ω_m = 1000 rpm = **104.7198 rad/s** (Va em regime ≈ 54.11 V).
- v_ponta = 0.19635 m/s; θ̇ = 0.065450 rad/s; **abrir 90° leva 24.0 s**; arco de 90° na ponta = 4.7124 m.
- Os polos da planta são muito rápidos (dezenas de ms), então ts ≤ 4 s é folgado. O PI serve para garantir e_ss = 0.

### Itens c) e d) — fim de curso
- Estado de posição: θ = ∫k·ω_m dt. Fins de curso em θ_aberto (90°) e θ_fechado (0°) desligam o motor (Va = 0).
- Com Va = 0, ω_m decai pela dinâmica elétrica e mecânica (o polo de −93 s⁻¹ dá parada em cerca de 50 ms). Some-se a isso a
  **trava do sem fim**, que impede o movimento por inércia do portão. A distância de parada é a·k·∫ω_m dt após o
  desligamento: medir na simulação e **posicionar o fim de curso essa distância antes do batente**, mais uma folga declarada.

---

## Q2 — Sistema hidráulico

### Convenções (usar em TUDO)
- Cargas em **metros de coluna d'água (mca = m)**, vazões em **m³/s**, tempo em **s**.
- Resistências: R_h [m/(m³/s)] = 60 · R [mca/(m³/min)].
- **z = 0** na base da caixa 2, que é a altura dos pontos de consumo. O fundo (saída) da caixa 1 fica em z = h1 = 3.8 m.
- O cano 1 sai do fundo da caixa 1 e **despeja pelo topo da caixa 2** (como na figura), em z = H2 = 4.048 m.
  Logo, H2 > h1: a caixa 1 só alimenta a caixa 2 por gravidade se x1 > H2 − h1 = 0.248 m.
  O enunciado do item b ("um pouco maior que o ponto de saída da caixa 01") confirma essa geometria.
- p_atm/(ρg) = 101325/9810 = **10.3287 m**.

### Parâmetros ✔
| | valor | | valor |
|---|---|---|---|
| A1 = π·0.4525² | 0.643261 m² | H1 = 1/A1 (1000 L) | 1.554580 m |
| A2 = π·0.0905² | 0.025730 m² | H2 | 4.048 m |
| Qb | 7.16667e−4 m³/s (43 L/min) | h1 | 3.8 m |
| **R1tot** (1¼", 25.55 m, 78 conexões: 39 a 0.85R + 39 a 1.2R) | 7912.5 mca/(m³/min) = **474750 m/(m³/s)** | | |
| **R2tot** (3/4", 5.7333 m, 25 conexões: 12 a 0.85R + 13 a 1.2R) | 1576.667 mca/(m³/min) = **94600 m/(m³/s)** | | |
| R_torneira | 275 → 16500 m/(m³/s) | R_chuveiro | 180 → 10800 m/(m³/s) |

### Rede de consumo (algébrica, verificada simbolicamente)
O cano 2 leva da caixa 2 até um nó, e do nó saem a torneira e o chuveiro em paralelo. Sendo H_tq a carga na base da caixa 2:

**P_nó = H_tq / [ 1 + R2·( u_t/R_t + u_ch/R_ch ) ]**,  q_t = u_t·P_nó/R_t,  q_ch = u_ch·P_nó/R_ch

- u_t e u_ch são trens de pulsos (1 = abre, 0 = fecha) — blocos **Pulse Generator**.
- **Regra do chuveiro:** calcule P_nó com u_ch = 1. Se P_nó < 3.5 mca, o chuveiro não funciona:
  faça u_ch_efetivo = 0 e recalcule. É uma checagem algébrica, sem memória, então não oscila.

### a) Caixas abertas: estados x1 (nível da caixa 1) e x2 (nível da caixa 2)
A1·ẋ1 = Qb·u_boia − q12
A2·ẋ2 = q12 − q_t − q_ch
q12 = max(0, h1 + x1 − H2) / R1h   (e q12 = 0 se x2 ≥ H2, caixa 2 cheia)
H_tq = x2
- **Boia:** Relay com histerese, liga com x1 < 0.25·H1 = 0.38865 m e desliga com x1 > 0.9·H1 = 1.39912 m.
- **Saturações:** Integrators com limites [0, H1] e [0, H2] (não transborda, não esvazia abaixo de zero).
- **Valores de referência ✔** (caixa 2 cheia, x2 = H2):
  - só torneira: P_nó = 0.6012 mca, q_t = 2.186 L/min
  - só chuveiro (sem a regra): P_nó = 0.4148 mca → **< 3.5, então o chuveiro NÃO funciona por gravidade, nunca.**
    Essa é a conclusão central do item a) e a motivação do item c).
  - q12 por gravidade: 0.0178 L/min (x1 = 25%) a 0.1455 L/min (x1 = 90%), ou seja, **muito lenta**.
  - encher a caixa 1 de 25% a 90% com a bomba de poço: 15.1 min.
- **Escalas de tempo (atenção):** a caixa 2 leva **horas** para reabastecer. Simule **24 h = 86400 s**, com
  solver **ode23t ou ode15s** (é rígido por causa do relé), torneira de 10 min a cada 2 h e chuveiro em outro horário.
  Comece com x1 = 20% de H1 para mostrar a boia ligando e desligando.
  ✔ Na referência (x1(0) = 0.2·H1, x2(0) = H2, torneira 10 min a cada 2 h, sem chuveiro): x1 após 24 h ≈ 1.115 m (71.7%), x2 mínimo ≈ 2.54 m.

### b) Caixa 2 hermética, ar politrópico (n_poli = 1.2)
Ar acima da água: V_ar = A2·(H2 − x2). Condição inicial: x2(0) = 0, ar a p_atm (declarar).
p_ar,abs·V_ar^1.2 = p_atm·(A2·H2)^1.2  ⇒  **p_g = 10.3287·[ (H2/(H2 − x2))^1.2 − 1 ]** (mca, manométrica)
- O cano 1 descarrega no espaço de ar: **q12 = max(0, h1 + x1 − H2 − p_g)/R1h**
- Carga para o consumo: **H_tq = x2 + p_g** (resto igual ao item a)
- **Valores de referência ✔ (equilíbrio sem consumo):**
  - x1 = 25%: x2 = 0.0454 m (1.17 L), p_g = 0.1406 mca
  - x1 = 90%: x2 = 0.3412 m (8.78 L), p_g = 1.1511 mca
  - O ar comprimido "trava" a entrada: a caixa 2 guarda menos água. O chuveiro continua sem funcionar (P_nó ≈ 0.15 mca).

### c) Bomba pressurizadora com inversor: modelo e ponto de operação
**Posição da bomba (suposição, declarar e perguntar):** no **cano 1**, entre a caixa 1 e a caixa 2 hermética, como
num sistema **hidropneumático**. Motivos: o PDF manda considerar a inertância "só no cano 01 quando estiver com bomba",
e o item b) prepara a caixa fechada.

Estados: x1, x2, **q12** (agora dinâmico pela inertância), **ω** (bomba)
L_t·q̇12 = (h1 + x1 − H2) + H_b(ω, q12) − p_g − R1h·q12,   com L_t = (Lh/(ρg))·ℓ1 = (2e6/9810)·25.55 = **5208.97 s²/m²**
J·ω̇ = Kt·i − B·ω − T_h,   **T_h = ρg·H_b·q12 / (η·max(ω, ω_min))**   (potência hidráulica / rendimento / velocidade)
H_b(ω,q) = a0·ω² − a2·q², com a0 = 0.8 e a2 = 1e9 (q em m³/s)
- Válvula de retenção: q12 ≥ 0 (Integrator com limite inferior 0).
- Entrada de controle: i (corrente/torque; inversor e parte elétrica são ideais, como manda o PDF).
- Malhas: interna de **velocidade** (PI: ω_ref → i) e externa de **pressão** (PI: P_nó = 12 mca no chuveiro → ω_ref).
  Projetar sobre o modelo **linearizado no ponto de operação** (`linmod` ou derivadas analíticas) e **validar no não linear**.

**Ponto de operação ✔** (chuveiro aberto a 12 mca, torneira fechada, x1 = 50% de H1 = 0.7773 m):
- q* = 12/180 m³/min = **1.1111e−3 m³/s (66.67 L/min)**
- H_tq* = 12 + R2·q* = **117.111 mca** ⇒ x2* = 3.5374 m e p_g* = 113.574 mca (pela politrópica)
- H_b* = p_g* − (h1 + x1 − H2) + R1h·q* = **640.54 mca**

**⚠ Unidade de H_b (decisão que muda tudo):**
| interpretação | ω* | T_h* | i* |
|---|---|---|---|
| **H_b em mca (literal do PDF), q em m³/s** | **48.41 rad/s (462 rpm)** | 200.3 N·m | 801 A |
| H_b em Pa | 2802.9 rad/s (26 766 rpm) | 3.46 N·m | 27.3 A |

As duas dão números fisicamente estranhos, porque as resistências do PDF são muito altas (cerca de 640 mca para empurrar
66.7 L/min). **Usar a interpretação literal (mca)**: é o que o PDF escreve. Comentar na avaliação de desempenho que a
corrente e o torque exigidos são irreais por causa dos dados de resistência. Isso é crítica de engenharia e vale ponto.
(Isso substitui a suposição anterior de "Pb em Pa".)

---

## Testes de modelagem (o Codex grava todos com `cw` em `logs/q*_modelo.txt`)
1. Q1: `pole(P0)`, `zero(Pkc)` → valores ✔ de PARAMETROS §2. Mais: FT pelo diagrama (`feedback`) − fórmula ≈ 0 (`minreal`).
2. Q3: `pole(G)`, `zero(G)`, `dcgain(G)` ✔; `ss2tf(tf2ss(...))` devolve G.
3. Q4: J_ref, J_eq, `pole(Gm)`, `dcgain(Gm)` ✔; simbólico (Symbolic Math): resolver as 2 equações e comparar.
4. Q2a: P_nó dos 3 casos ✔ (função de linha `P = @(H,ut,uc) H/(1+R2*(ut/Rt+uc/Rc))`); q12 nos 2 níveis ✔.
5. Q2b: equilíbrio com `fzero` nos 2 níveis ✔.
6. Q2c: ponto de operação ✔ com `fzero`/`fsolve`, depois `linmod` e polos do linearizado.
7. **Simulink vs. referência:** a simulação de 24 h do item a) deve dar x1(24 h) ≈ 1.115 m e x2_min ≈ 2.54 m
   (com a mesma condição inicial e os mesmos pulsos). Se der diferente, o modelo Simulink está errado.
