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

Fórmula do PDF (pág. 5), **leitura adotada (v2)**: pᵢ = Σⱼ₌ᵢⁿ Cⱼ / Σⱼ₌ᵢⁿ Dⱼ, com a soma começando em **j = i**.
O "Dᵢ·(dezena da matrícula do aluno j)" do denominador é lido como **símbolo + descrição**, e não como produto. É o mesmo
padrão que o professor usa em "Dᵢ = Dezena da matrícula do aluno i" (pág. 9). Justificativa completa em §6, item 2.

| | conta | fração exata | valor |
|---|---|---|---|
| p1 | (362+336+624+359) / (62+36+24+59) | 1681/181 | 9.2872928177 |
| p2 | (336+624+359) / (36+24+59) | 1319/119 | 11.0840336134 |
| p3 | (624+359) / (24+59) | 983/83 | 11.8433734940 |
| p4 | 359 / 59 | 359/59 | 6.0847457627 |

```matlab
p1 = 1681/181, p2 = 1319/119, p3 = 983/83, p4 = 359/59
```

(Leitura antiga, literal com produto: p = 0.149795, 0.307890, 0.493474, 0.103131. Ver `calc/PARAMETROS_leitura_literal_ANTIGO.md`.)

## 2. Questão 1 — PMSM / FOC

Dados: Rs=1.2 Ω, Lq=8.4e-3 H, Kb=0.05 V·s/rad, KT=1.89 N·m/A, Bm=0.02 N·m·s/rad,
Jm=0.008 kg·m², Kin=13, Tin=0.004 s. (Ld=5 mH é dado mas NÃO entra no diagrama.)

- **Atenção:** no PDF os dois primeiros blocos estão rotulados "G₂". Pelo diagrama:
  **G1(s) = 1/(Rs + s·Lq)** (elétrico), **G2(s) = 1/(Bm + s·J)** (mecânico), G3(s) = Kin/(1 + s·Tin) (inversor).
- J_L (mesma leitura de pᵢ; com j de 1 a n):
  J_L = ΣC / (80 · ΣD) = 1681/(80·181) = 1681/14480 = **0.1160911602 kg·m²** (≈ 14,5 × Jm, uma carga típica)
- **J = Jm + J_L = 0.1240911602 kg·m²** (carga acoplada direto ao eixo, sem redutor).

### Malha interna (verificada simbolicamente)
Diagrama: V = G3·(Iqs_r − Kc·iqs); iqs = G1·(V − Kb·w); w = KT·G2·iqs

  W(s)/Iqs_r(s) = KT·Kin / Δ(s),
  Δ(s) = (Rs + sLq)(Bm + sJ)(1 + sTin) + Kb·KT·(1 + sTin) + Kc·Kin·(Bm + sJ)

**Equação do LGR para Kc** (forma 1 + Kc·P(s) = 0):

  1 + Kc · Kin(Bm + sJ) / [ (Rs + sLq)(Bm + sJ)(1 + sTin) + Kb·KT(1 + sTin) ] = 0

Valores de referência (para conferir o que o MATLAB mostrar):
- Denominador (Kc = 0): 4.169462983e-6 s³ + 1.638675315e-3 s² + 1.495513923e-1 s + 0.1185
- Polos com Kc = 0: **−250, −142.219, −0.79936**
- Zero do LGR de Kc: **−Bm/J = −0.161172**
- Interpretação: ao aumentar Kc, os polos elétricos ficam mais rápidos e o polo lento tende ao
  zero mecânico −Bm/J (o motor passa a ser alimentado por uma "fonte de corrente").

```matlab
Rs=1.2; Lq=8.4e-3; Kb=0.05; KT=1.89; Bm=0.02; Jm=0.008; Kin=13; Tin=0.004;
JL = 1681/14480, J = Jm + JL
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

- p4/8 = **0.7605932203** · (p1+p3)/p2 = **1.9064058310** · p1 = 9.2872928177
- Numerador: 50 s + 464.364640884
- Denominador: s³ + 2.666999051 s² + 10.737292168 s + 7.063851952
- **Polos: −0.953203 ± j2.894598 (par complexo: ωn = 3.047506, ζ = 0.312781) e −0.760593** · Zero: −9.287293
- G(0) = 65.7382 → com C = 1 o erro é 1.498%. A condição e_ss ≤ 4% ⇔ Kp_total = lim C(s)G(s) ≥ 24, ou seja,
  o ganho DC do compensador tem que ser ≥ 24/65.7382 = 0.3651. Verificar depois de ajustar o ganho para ζ = 0.5:
  se o ganho do LGR em ζ = 0.5 ficar abaixo disso, é preciso um **atraso de fase** para recuperar o erro.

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
- Mp = 40 + p1·p2/(p1+p2) = 40 + 5.0532 = **45.0532136980 kg**
- Portão 3.00 × 2.5 m girando em torno do pivô (largura a = 3.0 m): J_portão = Mp·a²/3 = **135.159641 kg·m²**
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
2. **Leitura das fórmulas de pᵢ e J_L (v2):** o denominador "Σ Dᵢ·(dezena da matrícula do aluno j)" foi lido como
   Σⱼ Dⱼ, isto é, símbolo seguido da descrição, como na definição "Dᵢ = Dezena da matrícula do aluno i" da pág. 9.
   Motivos: (a) na leitura literal com produto, o termo das matrículas na massa do portão vale ≈ 0,1 kg para
   **qualquer** equipe (mediana em 20 000 equipes simuladas: 0,095 kg), ou seja, não faria diferença nenhuma;
   na leitura adotada ele vale ≈ 5 kg; (b) os fatores de escala do professor (÷80 em J_L e ÷8 em p4) só fazem sentido
   com pᵢ da ordem de 10. Com eles, J_L ≈ 14,5·Jm e G(s) tem um par complexo pouco amortecido (ζ ≈ 0,31), o caso
   clássico para compensação em ζ = 0,5. Na leitura literal, os polos ficam reais e lentos (−0,0129), e J_L ≈ 0,23·Jm.
   Leitura alternativa (literal): p = 0.1498, 0.3079, 0.4935, 0.1031; J_L = 1.8724e-3; Mp = 40.1008 kg.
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
- **(PRIORIDADE)** Em pᵢ e J_L, o denominador é Σ Dⱼ (soma das dezenas) ou Dᵢ·Σ Dⱼ (produto)? A soma começa em j = i?
