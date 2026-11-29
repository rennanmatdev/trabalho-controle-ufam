# PARAMETROS — valores calculados a partir das matrículas

> Calculado e conferido fora do MATLAB (`calc/parametros.py`; a malha interna da Q1 foi
> verificada simbolicamente). **O Codex NÃO deve recalcular parâmetros de matrícula por
> conta própria**: use estes valores. Se algum valor divergir ao digitar no MATLAB, PARE e avise.

## 0. Equipe e matrículas (ordem FIXA — muda p1..p4)

| i | Aluno | Matrícula | dᵢ (último dígito) | Dᵢ (2 últimos) | Cᵢ (3 últimos) |
|---|-------|-----------|----|----|-----|
| 1 | Diogo | 22250362 | 2 | 62 | 362 |
| 2 | João  | 22251336 | 6 | 36 | 336 |
| 3 | Sofia | 22252624 | 4 | 24 | 624 |
| 4 | Rennan | 22250359 | 9 | 59 | 359 |

n = 4 · Σd = 21 · ΣD = 181 · ΣC = 1681 · max(D) = 62 · min(D) = 24 · max(d) = 9 · min(d) = 2

## 1. pᵢ (usado na Q3 e na massa do portão da Q4)

Fórmula do PDF (pág. 5): pᵢ = Σⱼ₌ᵢⁿ Cⱼ / ( Dᵢ · Σⱼ₌ᵢⁿ Dⱼ )  — a soma começa em **j = i**.

| | conta | fração exata | valor |
|---|---|---|---|
| p1 | (362+336+624+359) / (62·181) | 1681/11222 | 0.1497950454 |
| p2 | (336+624+359) / (36·119) | 1319/4284 | 0.3078898226 |
| p3 | (624+359) / (24·83) | 983/1992 | 0.4934738956 |
| p4 | 359 / (59·59) | 359/3481 | 0.1031312841 |

```matlab
p1 = 1681/11222, p2 = 1319/4284, p3 = 983/1992, p4 = 359/3481
```

## 2. Questão 1 — PMSM / FOC

Dados: Rs=1.2 Ω, Lq=8.4e-3 H, Kb=0.05 V·s/rad, KT=1.89 N·m/A, Bm=0.02 N·m·s/rad,
Jm=0.008 kg·m², Kin=13, Tin=0.004 s. (Ld=5 mH é dado mas NÃO entra no diagrama.)

- **Atenção:** no PDF os dois primeiros blocos estão rotulados "G₂". Pelo diagrama:
  **G1(s) = 1/(Rs + s·Lq)** (elétrico), **G2(s) = 1/(Bm + s·J)** (mecânico), G3(s) = Kin/(1 + s·Tin) (inversor).
- J_L (suposição: o índice i solto na fórmula vale i = 1):
  J_L = ΣC / (80 · D1 · ΣD) = 1681/(80·62·181) = 1681/897760 = **1.8724380681e-3 kg·m²**
- **J = Jm + J_L = 0.0098724381 kg·m²** (carga acoplada direto ao eixo, sem redutor).

### Malha interna (verificada simbolicamente)
Diagrama: V = G3·(Iqs_r − Kc·iqs); iqs = G1·(V − Kb·w); w = KT·G2·iqs

  W(s)/Iqs_r(s) = KT·Kin / Δ(s),
  Δ(s) = (Rs + sLq)(Bm + sJ)(1 + sTin) + Kb·KT·(1 + sTin) + Kc·Kin·(Bm + sJ)

**Equação do LGR para Kc** (forma 1 + Kc·P(s) = 0):

  1 + Kc · Kin(Bm + sJ) / [ (Rs + sLq)(Bm + sJ)(1 + sTin) + Kb·KT(1 + sTin) ] = 0

Valores de referência (para conferir o que o MATLAB mostrar):
- Denominador (Kc = 0): 3.31713919e-7 s³ + 1.30988182e-4 s² + 1.24889257e-2 s + 0.1185
- Polos com Kc = 0: **−250, −134.238, −10.645**
- Zero do LGR de Kc: **−Bm/J = −2.02584**
- Interpretação: ao aumentar Kc, os polos elétricos ficam mais rápidos e o polo lento tende ao
  zero mecânico −Bm/J (o motor passa a ser alimentado por uma "fonte de corrente").

```matlab
Rs=1.2; Lq=8.4e-3; Kb=0.05; KT=1.89; Bm=0.02; Jm=0.008; Kin=13; Tin=0.004;
JL = 1681/(80*62*181), J = Jm + JL
s = tf('s');
P0 = (Rs+s*Lq)*(Bm+s*J)*(1+s*Tin) + Kb*KT*(1+s*Tin)   % deve bater com os coeficientes acima
Pkc = Kin*(Bm+s*J)/P0                                  % planta do LGR de Kc
```

### Malha externa
Realimentação unitária. Malha aberta = C1(s) · KT·Kin/Δ(s) (com o Kc escolhido).
O sistema é tipo 0 (Bm ≠ 0), então e_ss = 0 ao degrau **exige integrador** → C1 PI ou PID.
O PDF não dá ts nem ωn: escolha e justifique (sugestão: ts entre 0,1 e 0,5 s, mantendo ζ = 0.707).

## 3. Questão 2 — Caixas d'água (veja as SUPOSIÇÕES na seção 6)

| Grandeza | Fórmula do PDF | Valor | Observação |
|---|---|---|---|
| R1 | ΣD/(10n) "cm" | 4.525 | Em cm daria 155 m de altura para 1000 L → **absurdo**. Adotar **dm → R1 = 0.4525 m** (A1 = 0.643261 m², altura útil para 1000 L = 1.5546 m) |
| Capacidade 1 | — | 1000 L | |
| h1 | (maxD − minD)/10 | **3.8 m** | elevação da caixa 1 sobre os pontos de consumo |
| Qb | (maxD + min D₁)/2 | **43 L/min** | "min(D₁)" lido como min(Dᵢ). Literal daria 62 L/min |
| R2 | ΣD/(500n) "mm" | 0.0905 | Em mm é absurdo (0.09 mm). Adotar **R2 = 0.0905 m** (A2 = 0.025730 m²) |
| H2 | h1 + maxD/250 | **4.048 m** | volume ≈ 104.16 L. Coerente com o item b ("um pouco maior que o ponto de saída da caixa 1") |
| Bitola cano 1 | Σd/n = 5.25 > 5 | **1 ¼"** → R = 75 mca/(m³/min) por metro | |
| ℓ1 | maxD/40 + minD | **25.55 m** | |
| N1 | ℓ₁/n + 3·minD | 78.3875 → **78** | "min(Dᵢ)3" lido como 3·min(Dᵢ); "ℓᵢ" lido como ℓ₁ |
| Bitola cano 2 | maxD > 7 e minD ≤ 2 ? | literal com D: **3/4"** → R = 50 por metro | Se o professor quis dᵢ (dígito): max d = 9 > 7 e min d = 2 ≤ 2 → 1". **Perguntar** |
| ℓ2 | (maxD + minD)/15 | **5.7333 m** | no PDF o rótulo diz "cano 01", mas é o cano 2 |
| N2 | ℓ₂/n + minD | 25.4333 → **25** | |
| Torneira | R = 275 mca/(m³/min) | | |
| Chuveiro | R = 180 mca/(m³/min) | | mínimo de 3.5 mca para funcionar |
| Boia | desliga a 90% e religa a 25% da altura da caixa 1 | | |

**Resistência das conexões:** "acrescentar 0.85R" (curvas, luvas, uniões) ou "1.2R" (joelhos, Tês),
com R = resistência por metro da bitola. O PDF **não diz a divisão** entre os tipos → adotar e declarar
(sugestão: metade de cada tipo; N ímpar → o tipo extra é joelho/Tê, a favor da segurança).

**Unidades SI (obrigatório trabalhar em SI internamente):**
- 1 mca = ρg = 9810 Pa (ρ = 1000 kg/m³, g = 9.81 m/s²)
- 1 mca/(m³/min) = 9810·60 = **588600 Pa·s/m³**
- Qb = 43 L/min = 43/60000 m³/s = 7.1667e-4 m³/s

**Inertância (só no cano 1, só com bomba):** "Lh = 2.0x⁶" → adotar **2.0e6 Pa·s²/m³ por metro**.
Justificativa: ρ/A para cano 1" = 1.97e6 e para 1¼" = 1.26e6 Pa·s²/m³/m (mesma ordem, então é SI).
Total no cano 1: Lh·ℓ1 = 2.0e6 · 25.55 = 5.11e7 Pa·s²/m³.

**Bomba pressurizadora:** J = 0.008, B = 0.0012, Kt = 0.25, η = 0.72, Pb(w,q) = a0·w² − a2·q², a0 = 0.8, a2 = 1e9.
- **Unidade de Pb: adotar a leitura LITERAL do PDF, Pb em mca** (w em rad/s, q em m³/s, que é o que a2 = 1e9 implica).
  A análise completa do ponto de operação está em `MODELAGEM.md` (Q2c): com Pb em Pa, a bomba precisaria de cerca de 26 800 rpm.
  Em mca, ω* ≈ 462 rpm, mas o torque fica alto (≈ 200 N·m). Os dois são estranhos por causa das resistências do PDF.
  Fica o literal, com comentário crítico na avaliação.
- Mecânica: J·dw/dt = Kt·i − B·w − T_h, com T_h = ρg·Pb·q/(η·w) (Pb convertido para Pa; usar w com saturação
  mínima para não dividir por zero). Modelo completo em `MODELAGEM.md`.
- **Índice politrópico (item b):** o PDF diz "com índice." sem o valor; o "n=1.2" solto no item d) é esse índice.
  Adotar **n_poli = 1.2** (≠ do n = 4 de integrantes!): p·V^1.2 = constante.

## 4. Questão 3

G(s) = 50(s + p1) / [ (s + p4/8) (s² + ((p1+p3)/p2) s + p1) ]

- p4/8 = **0.0128914105** · (p1+p3)/p2 = **2.0892828987** · p1 = 0.1497950454
- Numerador: 50 s + 7.48975227
- Denominador: s³ + 2.10217431 s² + 0.176728849 s + 0.00193106942
- **Polos: −2.01494, −0.074342, −0.012891 (todos reais)** · Zero: −0.149795
- G(0) = Kp = 3878.55 → com C = 1 o erro já é 0.026%. A condição e_ss ≤ 4% ⇔ Kp_total ≥ 24
  (verificar se continua valendo depois que o ganho for ajustado para ζ = 0.5).

```matlab
s = tf('s');
G = 50*(s+p1)/((s+p4/8)*(s^2+(p1+p3)/p2*s+p1))
pole(G), zero(G), dcgain(G)
```

Item b: modelo de estado (ex. `[A,B,Cm,Dm] = tf2ss(...)` ou forma canônica controlável),
verificar `rank(ctrb)` = 3 e `rank(obsv)` = 3. Para e_ss = 0: ação integral (estado aumentado) — recomendado —
ou ganho de pré-compensação Nbar (declarar qual). ζ = 0.707; ωn/ts a escolher e justificar; polos do observador
de 2 a 5× mais rápidos que os do controlador.

## 5. Questão 4 — Portão

- Opção = 1 + mod(ΣD, 5) = 1 + mod(181, 5) = 1 + 1 = **2 → Portão Pivotante Robô**
  (parafuso sem fim/coroa → pneu sobre o piso; o motor fica na extremidade livre do portão e "empurra como um carrinho").
- Mp = 40 + p1·p2/(p1+p2) = **40.1008 kg**
- Portão 3.00 × 2.5 m girando em torno do pivô (largura a = 3.0 m): J_portão = Mp·a²/3 = **120.302 kg·m²**
- Motor: Ra = 2 Ω, La = 0.25e-3 H, Ki = 9 N·m/A, Kb = 0.25 V·s/rad, Jm = 0.025 kg·m², Bm = 1.2 N·m·s/rad,
  redução N = 40, nominal 1540 rpm (= 161.27 rad/s → 38.5 rpm na coroa).
- **Velocidade desejada "Portão pivotante 25 rpm":** interpretar como **25 rpm na coroa/pneu**
  (→ 1000 rpm = 104.72 rad/s no motor, abaixo do nominal). 25 rpm no próprio portão daria 90° em 0.6 s, o que é perigoso e irreal.
- **Falta no PDF:** raio do pneu r_w → adotar e declarar (sugestão: 0.075 m).
  Velocidade linear na ponta = r_w·ω_coroa; θ̇_portão = r_w·ω_coroa / a.
  Inércia do portão refletida no motor: J_portão·(r_w/(a·N))². É desprezível frente a Jm, **mas deve ser mostrada**.
- Motor DC: ω/Va = Ki / [ (Ra + sLa)(J_eq s + Bm) + Ki·Kb ].

## 6. Suposições adotadas (todas devem aparecer no relatório)

1. Ordem dos alunos conforme a tabela da seção 0.
2. J_L com i = 1.
3. Qb com min(Dᵢ) (43 L/min).
4. R1 em dm (0.4525 m); R2 em m (0.0905 m).
5. N1 = ℓ1/n + 3·min(D); N1 e N2 arredondados (78 e 25).
6. Bitola do cano 2 pela regra literal com D (3/4"). Alternativa: 1" se a regra for com d.
7. Divisão das conexões entre os tipos 0.85R e 1.2R (definir e declarar).
8. Resistências hidráulicas lineares (ΔP = R·q), como as unidades mca/(m³/min) indicam.
9. Lh = 2.0e6 Pa·s²/m³ por metro.
10. Pb em mca, literal (w em rad/s, q em m³/s).
11. Índice politrópico 1.2; caixa 2 começa vazia, com ar a p_atm.
12. Q4: 25 rpm na coroa; raio do pneu r_w = 0.075 m; sem fim ideal e irreversível; sem torque de gravidade (eixo vertical).
13. Q2: z = 0 na base da caixa 2 (pontos de consumo); o cano 1 despeja pelo TOPO da caixa 2 (z = H2), como na figura.
14. Q2c: a bomba pressurizadora fica no cano 1 (sistema hidropneumático com a caixa 2 hermética).
15. Q2: a regra do chuveiro (≥ 3.5 mca) é avaliada com a pressão calculada COM o chuveiro aberto.

## 7. Perguntas para o professor (se der tempo)
- R1 e R2: quais são as unidades corretas?
- Pb(w,q): está em mca ou em Pa? Quais as unidades de w e q?
- Na Q2c, a bomba pressurizadora fica no cano 1 (antes da caixa 2) ou no cano 2 (distribuição)?
- As resistências estão mesmo em mca/(m³/min)? Com elas, a gravidade nunca dá 3.5 mca no chuveiro.
- Cano 2: a regra de bitola usa Dᵢ ou dᵢ?
- J_L e pᵢ: o índice i na fórmula está certo (soma de j = i até n)?
