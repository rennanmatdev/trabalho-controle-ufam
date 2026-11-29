---
pagetitle: Projeto de controle no domínio do tempo
lang: pt-BR
---

::: {custom-style="Capa Brasão"}
![](figs/brasao_ufam.png){width=2.65cm}
:::

::: {custom-style="Capa Instituição"}
UNIVERSIDADE FEDERAL DO AMAZONAS
:::

::: {custom-style="Capa Vínculo"}
Departamento de Eletricidade

Sistema de Controle e Laboratório de Controle
:::

::: {custom-style="Capa Categoria"}
PROJETO
:::

::: {custom-style="Title"}
Controle no domínio do tempo
:::

::: {custom-style="Capa Equipe"}
Integrantes
:::

::: {custom-style="Capa Nome"}
Diogo Loreiro Campos - 22250362

João Vitor Aguiar de Ribeiro - 22251336

Sofia Almeida da Costa - 22252624

Rennan Matheus Pereira de Jesus Teles - 22250359
:::

::: {custom-style="Capa Semestre"}
Semestre 2026/2
:::

::: {custom-style="Capa Local"}
Manaus - 30 de novembro de 2026
:::

# Premissas e convenções

Este trabalho apresenta o modelo, o projeto e a avaliação dos controladores do PMSM, dos reservatórios hidráulicos, da planta de terceira ordem e do portão pivotante robô. As grandezas de simulação são expressas em SI. Na rede hidráulica usamos também mca para indicar carga de pressão e L/min para facilitar a comparação das vazões.

- A ordem dos quatro integrantes segue a lista da capa. A inércia de carga do PMSM usa $i=1$ na fórmula do enunciado. O bloco elétrico é identificado como $G_1$ pelo diagrama, com $L_q$ no eixo em quadratura.
- Na Q2, lemos $\min(D_1)$ como $\min(D_i)$, o que dá 43 L/min para a bomba de poço. Adotamos o raio da caixa 1 em decímetros e o da caixa 2 em metros. Esses valores dão alturas e capacidades da ordem das dimensões descritas.
- Lemos $N_1=\ell_1/n+3\min(D_i)$ e arredondamos $N_1,N_2$ para 78 e 25. A regra de bitola para o cano 2 usa $D_i$ conforme escrito e fornece 3/4 pol.
- Dividimos as conexões entre os acréscimos $0{,}85R$ e $1{,}2R$. Nas 25 conexões do cano 2, a conexão excedente recebe $1{,}2R$. As perdas são lineares na vazão. Usamos $L_h=2{,}0\times10^6\ \mathrm{Pa\,s^2/m^3}$ por metro no cano 1 com a bomba.
- O eixo vertical da rede hidráulica tem origem na base da caixa 2, na altura dos pontos de consumo. O cano 1 descarrega no topo da caixa 2. A bomba pressurizadora fica nesse cano e alimenta a caixa 2 hermética. A curva $P_b$ é em mca, com $\omega$ em rad/s e vazão em $\mathrm{m^3/s}$.
- O índice politrópico vale 1,2. Para a caixa hermética alimentada por gravidade, o estado inicial é caixa 2 vazia com ar à pressão atmosférica. O limiar do chuveiro é avaliado com a pressão que resulta da sua abertura.
- Na Q4, os 25 rpm são medidos na coroa. O raio do pneu é 0,075 m. Consideramos redução ideal e irreversível, rolamento sem deslizamento e pivô vertical. Desprezamos a inércia do conjunto montado na ponta, o atrito do pivô e o atrito de rolamento.

## Verificação dos parâmetros de matrícula

~~~text
>> format long g
~~~

~~~text
>> p1 = 1681/11222

p1 =

         0.149795045446444
~~~

~~~text
>> p2 = 1319/4284

p2 =

         0.307889822595705
~~~

~~~text
>> p3 = 983/1992

p3 =

         0.493473895582329
~~~

~~~text
>> p4 = 359/3481

p4 =

          0.10313128411376
~~~

~~~text
>> JL = 1681/897760

JL =

       0.00187243806808056
~~~

~~~text
>> J = 0.008 + JL

J =

       0.00987243806808056
~~~

~~~text
>> obtido = [p1 p2 p3 p4 JL]

obtido =

         0.149795045446444         0.307889822595705         0.493473895582329          0.10313128411376       0.00187243806808056
~~~

~~~text
>> referencia = [0.1497950454 0.3078898226 0.4934738956 0.1031312841 0.0018724380681]

referencia =

              0.1497950454              0.3078898226              0.4934738956              0.1031312841           0.0018724380681
~~~

~~~text
>> diferenca = obtido - referencia

diferenca =

      4.64444871450809e-11     -4.29500879306488e-12     -1.76706982379926e-11       1.3760409478536e-11     -1.94438649209205e-14
~~~

# Questão 1 — Controle de velocidade do PMSM

Os parâmetros do enunciado são $R_s=1{,}2\ \Omega$, $L_q=8{,}4\ \mathrm{mH}$, $K_b=0{,}05\ \mathrm{V\,s/rad}$, $K_T=1{,}89\ \mathrm{N\,m/A}$, $B_m=0{,}02\ \mathrm{N\,m\,s/rad}$, $J_m=0{,}008\ \mathrm{kg\,m^2}$, $K_{in}=13$ e $T_{in}=0{,}004\ \mathrm s$. O eixo acopla diretamente o rotor à carga. Assim, $J=J_m+J_L=9{,}8724381\times10^{-3}\ \mathrm{kg\,m^2}$. As relações de tensão, corrente e velocidade do diagrama FOC são

$$
\begin{gathered}
V_q = \frac{K_{in}}{1+sT_{in}}\bigl(I_{qs,r}-K_c I_{qs}\bigr),\\
(R_s+sL_q)I_{qs} = V_q-K_b W,\\
(B_m+sJ)W = K_T I_{qs}.
\end{gathered}
$$

Substituindo $W$ na equação elétrica e reunindo os termos de $I_{qs}$, segue que

$$
\left[(R_s+sL_q)+\frac{K_b K_T}{B_m+sJ}+
       \frac{K_{in}K_c}{1+sT_{in}}\right] I_{qs}
  =\frac{K_{in}}{1+sT_{in}} I_{qs,r}.
$$

Multiplicando pelos denominadores e aplicando $W/I_{qs}=K_T/(B_m+sJ)$, obtemos

$$
\begin{gathered}
D_0(s)=(R_s+sL_q)(B_m+sJ)(1+sT_{in})+K_bK_T(1+sT_{in}),\\
G_{\mathrm{int}}(s)=\frac{W(s)}{I_{qs,r}(s)}
=\frac{K_TK_{in}}{D_0(s)+K_cK_{in}(B_m+sJ)}.
\end{gathered}
$$

Montamos também $G_3\operatorname{feedback}(G_1,K_bK_TG_2)$ como o caminho da corrente. Em seguida, fechamos a realimentação $K_c$ e multiplicamos por $K_TG_2$. Os dois caminhos deram os mesmos polos e coeficientes de referência e respostas em frequência com diferença máxima inferior a $8\times10^{-13}$ no teste.

~~~text
>> format long g
~~~

~~~text
>> [~,den0] = tfdata(P0,'v')

den0 =

      3.31713919087507e-07      0.000130988182498663        0.0124889256816967                    0.1185
~~~

~~~text
>> polos_abertos = sort(pole(P0))

polos_abertos =

                      -250
         -134.238156430832
         -10.6448284586519
~~~

~~~text
>> z_kc = zero(Pkc)

z_kc =

          -2.0258420323409
~~~

~~~text
>> ref_den = [3.31713919e-7 1.30988182e-4 1.24889257e-2 0.1185]

ref_den =

            3.31713919e-07            0.000130988182              0.0124889257                    0.1185
~~~

~~~text
>> dif_den = den0-ref_den

dif_den =

      8.75066561434865e-17       4.9866333935375e-13     -1.83033328077231e-11                         0
~~~

~~~text
>> dif_polos = polos_abertos-[-250;-134.238;-10.645]

dif_polos =

      4.54747350886464e-13
     -0.000156430831992793
      0.000171541348088056
~~~

~~~text
>> dif_zero = z_kc-(-2.02584)

dif_zero =

     -2.03234090179194e-06
~~~

~~~text
>> Kteste = 0.1;
~~~

~~~text
>> Hd = minreal(KT*G2*feedback(Lcorr,Kteste));
~~~

~~~text
>> Ha = KT*Kin/(D0+Kteste*Kin*(Bm+s*J));
~~~

~~~text
>> wteste = [0 1 10 100 1000];
~~~

~~~text
>> err_freq = max(abs(freqresp(Hd,wteste)-freqresp(Ha,wteste)),[],'all')

err_freq =

        7.105427357601e-13
~~~

~~~text
>> erro_rel_lgr = max(abs(freqresp(Lcorr,wteste)./freqresp(Pkc,wteste)-1),[],'all')

erro_rel_lgr =

     0
~~~

~~~text
>> qual_simbolico = which('syms')

qual_simbolico =

  0x0 empty char array
~~~

## a) Realimentação de corrente

A equação do LGR é

$$
1+K_c P_c(s)=0,\qquad
P_c(s)=\frac{K_{in}(B_m+sJ)}{D_0(s)}.
$$

Para manter bem amortecidos os polos elétricos, especificamos $\zeta_e=0{,}9$ nesse par. Normalizamos o denominador da malha interna para $s^3+A_2s^2+(B_0+B_cK_c)s+C_0+C_cK_c$. Se o par for $-\sigma_e\pm j\sigma_e\sqrt{1-\zeta_e^2}/\zeta_e$ e o polo mecânico for $-r_e$, a comparação de coeficientes dá

$$
\begin{gathered}
r_e=A_2-2\sigma_e,\\
B_0+B_cK_c=\sigma_e^2/\zeta_e^2+2\sigma_e r_e,\\
C_0+C_cK_c=\sigma_e^2 r_e/\zeta_e^2 .
\end{gathered}
$$

Eliminamos $K_c$ na terceira equação e obtemos $\sigma_e=193{,}31\ \mathrm{s^{-1}}$. A fase no ponto é $-180^\circ$, e o ganho encontrado é $K_c=0{,}030184$. Com ele, o par elétrico está em $-193{,}31\pm j93{,}626\ \mathrm{s^{-1}}$ e o polo mecânico está em $-8{,}2559\ \mathrm{s^{-1}}$. A taxa do par é cerca de 23 vezes a do polo mecânico. Em comparação, o polo elétrico mais lento com $K_c=0$ está em $-134{,}24\ \mathrm{s^{-1}}$.

$$
G_{\mathrm{int}}(s)\simeq
\frac{24{,}57}{3{,}3171\times10^{-7}s^3+1{,}3099\times10^{-4}s^2+
0{,}016363s+0{,}12635}.
$$

~~~text
>> format short g
~~~

~~~text
>> zeta_e = 0.9

zeta_e =

          0.9
~~~

~~~text
>> [~,d] = tfdata(P0,'v')

d =

   3.3171e-07   0.00013099     0.012489       0.1185
~~~

~~~text
>> A2 = d(2)/d(1)

A2 =

       394.88
~~~

~~~text
>> B0 = d(3)/d(1)

B0 =

        37650
~~~

~~~text
>> C0 = d(4)/d(1)

C0 =

   3.5724e+05
~~~

~~~text
>> Bc = Kin*J/d(1)

Bc =

    3.869e+05
~~~

~~~text
>> Cc = Kin*Bm/d(1)

Cc =

   7.8381e+05
~~~

~~~text
>> r_e = @(sig) A2-2*sig;
~~~

~~~text
>> ganho_e = @(sig) ((sig/zeta_e)^2 + 2*sig*r_e(sig) - B0)/Bc;
~~~

~~~text
>> cond_e = @(sig) (sig/zeta_e)^2*r_e(sig)-C0-Cc*ganho_e(sig);
~~~

~~~text
>> sig_e = fzero(cond_e,[0.35*A2 0.5*A2])

sig_e =

       193.31
~~~

~~~text
>> pd_e = sig_e*(-1+1i*sqrt(1-zeta_e^2)/zeta_e)

pd_e =

      -193.31 +     93.626i
~~~

~~~text
>> fase_e = rad2deg(angle(evalfr(Pkc,pd_e)))

fase_e =

  -180
~~~

~~~text
>> [Kc,polos_e] = rlocfind(Pkc,pd_e)

Kc =

     0.030184


polos_e =

      -193.31 +     93.626i
      -193.31 -     93.626i
      -8.2559 +          0i
~~~

~~~text
>> min(abs(polos_e-pd_e))

ans =

   4.5319e-13
~~~

~~~text
>> Gint = KT*Kin/(D0+Kc*Kin*(Bm+s*J));
~~~

~~~text
>> [num_int,den_int] = tfdata(Gint,'v')

num_int =

            0            0            0        24.57


den_int =

   3.3171e-07   0.00013099     0.016363      0.12635
~~~

## b) PI de velocidade

A planta interna tem ganho DC finito e não nulo. A ação integral eleva o tipo da malha de velocidade para um e fornece erro estacionário zero ao degrau se a malha for estável. A equação do LGR para a forma do PI é

$$
C_1(s)=K_p\frac{s+z}{s},\quad K_i=K_pz,\qquad
1+K_p\left[\frac{s+z}{s}G_{\mathrm{int}}(s)\right]=0.
$$

Escolhemos $\omega_n=35\ \mathrm{rad/s}$. Com $\zeta=0{,}707$, isso dá uma escala de acomodação de cerca de $4/(\zeta\omega_n)=0{,}16\ \mathrm{s}$ e mantém o par desejado mais lento que a dinâmica elétrica. No ponto $s_d=-24{,}745+j24{,}752\ \mathrm{s^{-1}}$, definimos $Q=-s_d/G_{\mathrm{int}}(s_d)$. Da igualdade $K_p s_d+K_i=Q$ seguem

$$
K_p=\frac{\operatorname{Im}Q}{\operatorname{Im}s_d},\qquad
K_i=\operatorname{Re}Q-K_p\operatorname{Re}s_d,\qquad z=\frac{K_i}{K_p}.
$$

O ganho selecionado pelo lugar das raízes é $K_p=0{,}021289$, com $z=24{,}09\ \mathrm{s^{-1}}$ e $K_i=0{,}51285$. Os polos adicionais estão em $-172{,}70\pm j34{,}43\ \mathrm{s^{-1}}$, quase sete vezes mais rápidos que o par dominante.

~~~text
>> zeta = 0.707

zeta =

        0.707
~~~

~~~text
>> wn = 35

wn =

    35
~~~

~~~text
>> pd = wn*(-zeta+1i*sqrt(1-zeta^2))

pd =

      -24.745 +     24.752i
~~~

~~~text
>> q = -pd/evalfr(Gint,pd)

q =

    -0.013947 +    0.52695i
~~~

~~~text
>> Kp_alvo = imag(q)/imag(pd)

Kp_alvo =

     0.021289
~~~

~~~text
>> Ki_alvo = real(q)-Kp_alvo*real(pd)

Ki_alvo =

      0.51285
~~~

~~~text
>> z = Ki_alvo/Kp_alvo

z =

        24.09
~~~

~~~text
>> Ppi = ((s+z)/s)*Gint;
~~~

~~~text
>> fase_pi = rad2deg(angle(evalfr(Ppi,pd)))

fase_pi =

  -180
~~~

~~~text
>> [Kp,polos_PI] = rlocfind(Ppi,pd)

Kp =

     0.021289


polos_PI =

       -172.7 +     34.429i
       -172.7 -     34.429i
      -24.745 +     24.752i
      -24.745 -     24.752i
~~~

~~~text
>> min(abs(polos_PI-pd))

ans =

   6.7408e-14
~~~

~~~text
>> Ki = Kp*z

Ki =

      0.51285
~~~

~~~text
>> C1 = Kp*(s+z)/s;
~~~

~~~text
>> T = feedback(C1*Gint,1);
~~~

~~~text
>> erro_analitico = abs(1-dcgain(T))

erro_analitico =

     0
~~~

![LGRs da realimentação de corrente e do PI de velocidade, sobrepostos com os pontos selecionados.](figs/q1_lgr.png){width=92%}

## c) Pré-filtro de referência

O PI introduz um zero de malha fechada em $-z$. Inserimos $F(s)=z/(s+z)$ antes do somador de referência. Na transferência de referência para velocidade, o polo de $F$ cancela o zero de $T(s)=C_1G_{\mathrm{int}}/(1+C_1G_{\mathrm{int}})$. O pré-filtro tem ganho DC unitário e preserva os polos do controlador em malha fechada. A resposta analítica ao degrau apresenta $21{,}02\%$ de sobressinal sem o pré-filtro e $4{,}14\%$ com ele.

~~~text
>> F = z/(s+z);
~~~

~~~text
>> TF = minreal(F*T);
~~~

~~~text
>> zero(T)

ans =

       -24.09
~~~

~~~text
>> zero(TF)

ans =

  0x1 empty double column vector
~~~

~~~text
>> med_sem = stepinfo(T,'SettlingTimeThreshold',0.02)

med_sem = 

  struct with fields:

         RiseTime: 0.028265
    TransientTime: 0.15161
     SettlingTime: 0.15161
      SettlingMin: 0.90054
      SettlingMax: 1.2102
        Overshoot: 21.023
       Undershoot: 0
             Peak: 1.2102
         PeakTime: 0.075199
~~~

~~~text
>> med_com = stepinfo(TF,'SettlingTimeThreshold',0.02)

med_com = 

  struct with fields:

         RiseTime: 0.063902
    TransientTime: 0.18174
     SettlingTime: 0.18174
      SettlingMin: 0.90046
      SettlingMax: 1.0414
        Overshoot: 4.1427
       Undershoot: 0
             Peak: 1.0414
         PeakTime: 0.13973
~~~

## d) Avaliação no Simulink

Aplicamos um degrau de $1\ \mathrm{rad/s}$. Os ensaios usam o mesmo PI e variam apenas a seleção do pré-filtro ou o ganho de realimentação de corrente. O Scope de controle registra $I_{qs,r}$. Os registros adicionais medem a corrente $I_{qs}$ e a tensão $V_q$.

![Diagrama FOC do Simulink com malhas de corrente e velocidade.](figs/q1_simulink.png){width=100%}

![Scope com referência em amarelo e velocidade em azul, em rad/s. Tempo em segundos.](figs/q1_scope_real_ry.png){width=85%}

![Scope de corrente de referência, em ampères. Tempo em segundos.](figs/q1_scope_real_u.png){width=85%}

![Velocidade do motor com e sem pré-filtro e realimentação de corrente.](figs/q1_comparacao.png){width=85%}

~~~text
>> sim_com = stepinfo(com.y.Data,com.y.Time,1,'SettlingTimeThreshold',0.02)

sim_com = 

  struct with fields:

         RiseTime: 0.063903
    TransientTime: 0.18174
     SettlingTime: 0.18174
      SettlingMin: 0.90188
      SettlingMax: 1.0414
        Overshoot: 4.1427
       Undershoot: 1.565e-60
             Peak: 1.0414
         PeakTime: 0.1397
~~~

~~~text
>> sim_sem = stepinfo(sem.y.Data,sem.y.Time,1,'SettlingTimeThreshold',0.02)

sim_sem = 

  struct with fields:

         RiseTime: 0.028267
    TransientTime: 0.15161
     SettlingTime: 0.15161
      SettlingMin: 0.9066
      SettlingMax: 1.2102
        Overshoot: 21.023
       Undershoot: 0
             Peak: 1.2102
         PeakTime: 0.075164
~~~

~~~text
>> sim_sem_kc = stepinfo(sem_kc.y.Data,sem_kc.y.Time,1,'SettlingTimeThreshold',0.02)

sim_sem_kc = 

  struct with fields:

         RiseTime: 0.057634
    TransientTime: 0.10381
     SettlingTime: 0.10381
      SettlingMin: 0.90228
      SettlingMax: 1
        Overshoot: 0
       Undershoot: 1.5707e-60
             Peak: 1
         PeakTime: 0.55
~~~

~~~text
>> pico_u = [max(abs(com.u.Data)) max(abs(sem.u.Data)) max(abs(sem_kc.u.Data))]

pico_u =

       0.0119     0.023933     0.010746
~~~

~~~text
>> pico_iq = [max(abs(com.iq.Data)) max(abs(sem.iq.Data)) max(abs(sem_kc.iq.Data))]

pico_iq =

     0.084099      0.17404     0.097234
~~~

~~~text
>> pico_vq = [max(abs(com.vq.Data)) max(abs(sem.vq.Data)) max(abs(sem_kc.vq.Data))]

pico_vq =

      0.12124      0.25274      0.13817
~~~

~~~text
>> erro_ao_fim = abs(1-[com.y.Data(end) sem.y.Data(end) sem_kc.y.Data(end)])

erro_ao_fim =

   2.2767e-06   6.2085e-08   3.7492e-09
~~~

| Indicador | Especificação | $K_c$ e pré-filtro | $K_c$ sem pré-filtro | Pré-filtro e $K_c=0$ |
|---|---:|---:|---:|---:|
| $\zeta$ do par | $0{,}707$ | $0{,}707$ | $0{,}707$ | — |
| Erro estacionário analítico | $0$ | $0$ | $0$ | $0$ |
| Sobressinal | Reduzir com pré-filtro | $4{,}14\%$ | $21{,}02\%$ | $0\%$ |
| Acomodação a 2% (s) | — | $0{,}1817$ | $0{,}1516$ | $0{,}1038$ |
| Subida de 10% a 90% (s) | — | $0{,}0639$ | $0{,}0283$ | $0{,}0576$ |
| Pico de $\lvert I_{qs,r}\rvert$ (A) | — | $0{,}01190$ | $0{,}02393$ | $0{,}01075$ |
| Pico de $\lvert I_{qs}\rvert$ (A) | — | $0{,}08410$ | $0{,}17404$ | $0{,}09723$ |
| Pico de $\lvert V_q\rvert$ (V) | — | $0{,}12124$ | $0{,}25274$ | $0{,}13817$ |

A filtragem aumenta o tempo de subida e reduz o pico de corrente de referência em cerca de 50%. Remover $K_c$ muda a planta vista pelo PI e acelera a acomodação nesse ensaio específico. Com o mesmo pré-filtro, o pico de corrente do motor sobe de $0{,}08410$ para $0{,}09723\ \mathrm{A}$. A escolha de $K_c$ atende ao critério de amortecimento e separação da dinâmica elétrica.

# Questão 2 — Controle hidráulico dos reservatórios

Usamos tempo em segundos, vazões em $\mathrm{m^3/s}$ e cargas hidráulicas em metros de coluna d'água (mca). Com $\rho=1000\ \mathrm{kg/m^3}$ e $g=9{,}81\ \mathrm{m/s^2}$, a pressão SI em pascal é $p=\rho gH$. Cada valor de resistência em $\mathrm{mca/(m^3/min)}$ é multiplicado por 60 para uso com vazão em $\mathrm{m^3/s}$. A base da caixa 2 e os pontos de consumo estão no nível de referência. A saída da caixa 1 está em $h_1=3{,}8\ \mathrm m$ e o cano 1 descarrega no topo da caixa 2 em $H_2=4{,}048\ \mathrm m$.

| Grandeza | Caixa 1 ou cano 1 | Caixa 2 ou cano 2 |
|---|---:|---:|
| Raio do reservatório (m) | $0{,}4525$ | $0{,}0905$ |
| Área transversal ($\mathrm{m^2}$) | $0{,}643261$ | $0{,}025730$ |
| Altura útil (m) | $1{,}55458$ | $4{,}048$ |
| Bitola do cano | $1\,\tfrac14$ pol. | $\tfrac34$ pol. |
| Comprimento (m) | $25{,}55$ | $5{,}7333$ |
| Conexões $0{,}85R$ e $1{,}2R$ | $39+39=78$ | $12+13=25$ |
| Resistência total ($\mathrm{s/m^2}$) | $474750$ | $94600$ |

As áreas valem $\pi R_i^2$. A caixa 1 armazena $1\,\mathrm{m^3}$, logo sua altura útil é $1\,\mathrm{m^3}/A_1$. A bomba de poço fornece $Q_b=43\ \mathrm{L/min}=7{,}1667\times10^{-4}\ \mathrm{m^3/s}$. As resistências dos pontos de consumo são $R_t=16500\ \mathrm{s/m^2}$ e $R_c=10800\ \mathrm{s/m^2}$.

## a) Caixas abertas e alimentação por gravidade

A conservação de volume dá

$$
A_1\dot x_1=Q_b u_b-q_{12},\qquad
A_2\dot x_2=q_{12}-q_t-q_c .
$$

A carga disponível na descarga do cano 1 é $h_1+x_1-H_2$. Assim,

$$
q_{12}=\frac{\max(0,h_1+x_1-H_2)}{R_{1h}}
$$

enquanto $x_2<H_2$. No limite superior da caixa 2, a entrada cessa. A caixa 1 por gravidade começa a abastecer a caixa 2 quando $x_1>0{,}248\ \mathrm m$. Os integradores dos níveis têm limites inferiores iguais a zero. A boia liga abaixo de $0{,}25H_1$ e desliga acima de $0{,}90H_1$.

O cano 2 alimenta o nó de consumo. A queda sobre o cano 2 é $R_{2h}(q_t+q_c)$ e a carga na base da caixa 2 aberta vale $H=x_2$. Escrevemos

$$
H-P=R_{2h}(q_t+q_c),\qquad
q_t=u_t\frac{P}{R_t},\qquad q_c=u_{c,\mathrm{ef}}\frac{P}{R_c}.
$$

Substituindo, obtemos

$$
P=\frac{H}{1+R_{2h}\left(u_t/R_t+u_{c,\mathrm{ef}}/R_c\right)} .
$$

Quando há comando para o chuveiro, calculamos primeiro a pressão de teste $P_{\mathrm{teste}}$ com o chuveiro aberto. Se ela for inferior a 3,5 mca, fixamos $u_{c,\mathrm{ef}}=0$ e recalculamos o nó. Assim se evita aplicar o limiar sobre uma pressão correspondente ao próprio chuveiro fechado.

A simulação usa 24 h. A torneira abre por 10 min a cada 2 h. O chuveiro tem a mesma duração e período, com primeiro acionamento em 1 h. As condições iniciais são $x_1(0)=0{,}2H_1$ e $x_2(0)=H_2$. Conferimos primeiro a referência de 24 h com o chuveiro sem comando.

~~~text
>> format short g
~~~

~~~text
>> A1

A1 =

      0.64326
~~~

~~~text
>> A2

A2 =

      0.02573
~~~

~~~text
>> H1

H1 =

       1.5546
~~~

~~~text
>> H2

H2 =

        4.048
~~~

~~~text
>> R1h

R1h =

      474750
~~~

~~~text
>> R2h

R2h =

       94600
~~~

~~~text
>> Qb

Qb =

   0.00071667
~~~

~~~text
>> p_torneira = Pn(H2,1,0)

p_torneira =

      0.60119
~~~

~~~text
>> p_chuveiro = Pn(H2,0,1)

p_chuveiro =

      0.41479
~~~

~~~text
>> p_ambos = Pn(H2,1,1)

p_ambos =

      0.26129
~~~

~~~text
>> qt_max = 60000*p_torneira/Rt

qt_max =

       2.1861
~~~

~~~text
>> q12_lim = 60000*max(0,h1+[0.25 0.9]*H1-H2)/R1h

q12_lim =

     0.017775      0.14548
~~~

~~~text
>> tempo_reposicao_min = (0.9-0.25)*H1*A1/Qb/60

tempo_reposicao_min =

       15.116
~~~

~~~text
>> x1_final_ref = ref.y.Data(end)

x1_final_ref =

       1.1182
~~~

~~~text
>> x2_min_ref = min(ref.x2.Data)

x2_min_ref =

       2.5513
~~~

~~~text
>> dif_24h = [x1_final_ref-1.115 x2_min_ref-2.54]

dif_24h =

    0.0032473     0.011304
~~~

~~~text
>> exato_24h = [1.11824729156581 2.55131331616487]

exato_24h =

       1.1182       2.5513
~~~

~~~text
>> dif_com_cheque = [x1_final_ref x2_min_ref]-exato_24h

dif_com_cheque =

   4.9214e-11  -9.5374e-06
~~~

~~~text
>> x1_faixa = [min(out.y.Data) max(out.y.Data)]

x1_faixa =

      0.31092       1.3991
~~~

~~~text
>> x2_faixa = [min(out.x2.Data) max(out.x2.Data)]

x2_faixa =

       2.5513        4.048
~~~

~~~text
>> pressao_ch_max = max(out.p_ch_teste.Data)

pressao_ch_max =

      0.40037
~~~

~~~text
>> vazoes_max_Lmin = 60000*[max(out.q12.Data) max(out.qt.Data) max(out.qc.Data) max(out.u.Data)]

vazoes_max_Lmin =

      0.14548       2.1861            0           43
~~~

![Modelo Simulink das caixas abertas com boia e trens de pulsos.](figs/q2a_simulink.png){width=100%}

![Níveis, vazões e pressão de teste do chuveiro para as caixas abertas.](figs/q2a_niveis_vazoes.png){width=95%}

![Scope do nível da caixa 1 e limiar superior da boia, em metros. Tempo em segundos.](figs/q2a_scope_real_ry.png){width=85%}

![Scope da vazão injetada pela bomba do poço, em m³/s. Tempo em segundos.](figs/q2a_scope_real_u.png){width=85%}

### Conferência independente de 24 h

Durante o ensaio de referência, a descarga do cano 1 é positiva e o nível da caixa 2 fica abaixo de $H_2$ após a abertura inicial da torneira. Entre duas transições de comando, escrevemos o balanço como uma equação linear para $[x_1,\ x_2,\ 1]^\mathsf{T}$. Propagamos esse vetor pela exponencial da matriz em cada intervalo, com comutação da boia calculada em $978{,}49\ \mathrm{s}$. A próxima religação calculada da boia ocorre fora da janela de 24 h.

| Indicador | Referência aproximada | Simulink | Solução por intervalos |
|---|---:|---:|---:|
| Nível final da caixa 1 (m) | $1{,}115$ | $1{,}118247$ | $1{,}118247$ |
| Nível mínimo da caixa 2 (m) | $2{,}54$ | $2{,}551304$ | $2{,}551313$ |

A diferença entre a simulação e a solução por intervalos é inferior a $10^{-5}\ \mathrm m$ nos dois indicadores. Mantivemos os parâmetros e as equações da rede original e usamos esses níveis conferidos na avaliação. Mesmo com a caixa 2 cheia, o chuveiro aberto só receberia $0{,}4148\ \mathrm{mca}$, abaixo dos $3{,}5\ \mathrm{mca}$ necessários.

~~~text
>> format long g
~~~

~~~text
>> lambda = 1/(A1*R1h)

lambda =

      3.27452255957742e-06
~~~

~~~text
>> x1i = 0.2*H1;
~~~

~~~text
>> hzero = H2-h1;
~~~

~~~text
>> h_eq = hzero+R1h*Qb;
~~~

~~~text
>> t_desliga = -log((h_eq-0.9*H1)/(h_eq-x1i))/lambda

t_desliga =

          978.490750028026
~~~

~~~text
>> t_liga_seguinte = t_desliga-log((0.25*H1-hzero)/(0.9*H1-hzero))/lambda

t_liga_seguinte =

          642981.649263412
~~~

~~~text
>> t0 = 0:7200:79200;
~~~

~~~text
>> bordas = sort([t0 t0+600 t_desliga 86400]);
~~~

~~~text
>> estado = [x1i;H2;1];
~~~

~~~text
>> extremos = estado;
~~~

~~~text
>> M = @(ub,ut) [-1/(A1*R1h) 0 (Qb*ub+hzero/R1h)/A1; 1/(A2*R1h) -ut/(A2*(R2h+Rt)) -hzero/(A2*R1h); 0 0 0];
~~~

~~~text
>> for i = 1:numel(bordas)-1, tmid=mean(bordas(i:i+1)); estado=expm(M(tmid<t_desliga,mod(tmid,7200)<600)*diff(bordas(i:i+1)))*estado; extremos(:,end+1)=estado; end
~~~

~~~text
>> x1_final_exato = estado(1)

x1_final_exato =

          1.11824729156581
~~~

~~~text
>> x2_min_exato = min(extremos(2,:))

x2_min_exato =

          2.55131331616487
~~~

~~~text
>> x1_min_exato = min(extremos(1,:))

x1_min_exato =

         0.310915917031876
~~~

## b) Caixa 2 hermética

O volume de ar é $V_a=A_2(H_2-x_2)$. A caixa 2 começa vazia com $p_a=p_{\mathrm{atm}}$. Pela lei politrópica,

$$
p_{a,\mathrm{abs}}\,[A_2(H_2-x_2)]^{1{,}2}
 =p_{\mathrm{atm}}\,(A_2H_2)^{1{,}2}.
$$

Dividindo por $\rho g$ e subtraindo a pressão atmosférica, escrevemos a carga manométrica do ar

$$
P_g(x_2)=\frac{p_{\mathrm{atm}}}{\rho g}
 \left[\left(\frac{H_2}{H_2-x_2}\right)^{1{,}2}-1\right].
$$

A pressão do ar atua contra a descarga do cano 1 e soma-se à coluna na caixa 2. As equações de balanço das duas caixas são as do item a), com

$$
q_{12}=\frac{\max(0,h_1+x_1-H_2-P_g)}{R_{1h}},\qquad H=x_2+P_g .
$$

Sem consumo, a primeira condição de equilíbrio positivo da caixa 2 é $P_g=h_1+x_1-H_2$. Inverter a expressão politrópica dá $x_2=H_2[1-(1+P_g/(p_{\mathrm{atm}}/\rho g))^{-1/1{,}2}]$. Os níveis obtidos com essa expressão coincidem com os obtidos com o zero da equação de pressão no MATLAB.

~~~text
>> format short g
~~~

~~~text
>> pa

pa =

       10.329
~~~

~~~text
>> npol

npol =

          1.2
~~~

~~~text
>> x1eq = [0.25 0.90]*H1

x1eq =

      0.38864       1.3991
~~~

~~~text
>> pg_eq = h1+x1eq-H2

pg_eq =

      0.14064       1.1511
~~~

~~~text
>> x2eq = arrayfun(@(p) fzero(@(h) Pg(h)-p,[0 0.99*H2]),pg_eq)

x2eq =

     0.045368       0.3412
~~~

~~~text
>> xe_explicito = H2*(1-(1+pg_eq/pa).^(-1/npol))

xe_explicito =

     0.045368       0.3412
~~~

~~~text
>> delta = x2eq-xe_explicito

delta =

  -1.5959e-16   5.5511e-17
~~~

~~~text
>> volumes_L = 1000*A2*x2eq

volumes_L =

       1.1673       8.7792
~~~

~~~text
>> p_este = Pn(x2eq+pg_eq,0,1)

p_este =

      0.01906      0.15291
~~~

~~~text
>> x1_faixa = [min(out.y.Data) max(out.y.Data)]

x1_faixa =

      0.31092       1.3991
~~~

~~~text
>> x2_faixa = [min(out.x2.Data) max(out.x2.Data)]

x2_faixa =

            0      0.30836
~~~

~~~text
>> pressao_ch_max = max(out.p_ch_teste.Data)

pressao_ch_max =

      0.13715
~~~

~~~text
>> pg_max = Pg(max(out.x2.Data))

pg_max =

       1.0303
~~~

~~~text
>> vazoes_max_Lmin = 60000*[max(out.q12.Data) max(out.qt.Data) max(out.qc.Data) max(out.u.Data)]

vazoes_max_Lmin =

      0.12959      0.72294            0           43
~~~

![Modelo de caixas por gravidade com a pressão do ar na caixa 2.](figs/q2b_simulink.png){width=100%}

![Níveis, vazões e pressão de teste para a caixa 2 hermética sob a mesma carga.](figs/q2b_niveis_vazoes.png){width=95%}

![Scope do nível da caixa 1 e limiar superior da boia, em metros. Tempo em segundos.](figs/q2b_scope_real_ry.png){width=85%}

![Scope da vazão injetada pela bomba do poço, em m³/s. Tempo em segundos.](figs/q2b_scope_real_u.png){width=85%}

Com os mesmos pulsos da Q2a, a caixa 2 partiu vazia e atingiu $0{,}3084\ \mathrm m$. A pressão máxima de teste foi $0{,}1372\ \mathrm{mca}$. A compressão do ar limita o enchimento por gravidade, de modo que a vazão de pico na torneira caiu de $2{,}186$ para $0{,}723\ \mathrm{L/min}$. O chuveiro permaneceu sem vazão nos dois casos.

## c) Bomba pressurizadora e PIs em cascata

A bomba pressurizadora atua no cano 1. A entrada $i$ é a corrente equivalente fornecida pelo inversor ideal. A vazão $q=q_{12}$ e a velocidade $\omega$ passam a ser estados, além dos níveis. A pressão da bomba em mca vale $H_b=a_0\omega^2-a_2q^2$ e a potência hidráulica é $\rho g H_b q$. Dividimos essa potência por $\eta\omega$ para obter o torque resistivo. O modelo é

$$
\begin{gathered}
\dot x_1=(Q_bu_b-q)/A_1,\\
\dot x_2=(q-q_t-q_c)/A_2,\\
L_t\dot q=h_1+x_1-H_2+H_b-P_g-R_{1h}q,\\
J\dot\omega=K_t i-B\omega-T_h,\qquad
T_h=\frac{\rho g H_b q}{\eta\max(\omega,\omega_{\min})}.
\end{gathered}
$$

A inertância total em unidades de carga é $L_t=2{,}0\times10^6\ell_1/(\rho g)=5208{,}97\ \mathrm{s^2/m^2}$. Usamos $\omega_{\min}=0{,}1\ \mathrm{rad/s}$ como proteção numérica na divisão. O limite inferior de $q$ representa a válvula de retenção.

### Ponto de operação e linearização

Com o chuveiro aberto, a torneira fechada e $P^*=12\ \mathrm{mca}$, a vazão necessária é $q^*=P^*/R_c=66{,}67\ \mathrm{L/min}$. A carga na base é $H^*=P^*(1+R_{2h}/R_c)=117{,}111\ \mathrm{mca}$. Calculamos $x_2^*$ da equação $x_2^*+P_g(x_2^*)=H^*$. Com $x_1^*=0{,}5H_1$, a equação do cano fornece $H_b^*$. A curva da bomba fornece $\omega^*$ e o balanço de torque fornece $i^*$.

| Grandeza | Ponto de operação |
|---|---:|
| Nível da caixa 2 (m) | $3{,}53744$ |
| Carga manométrica do ar (mca) | $113{,}57367$ |
| Carga da bomba (mca) | $640{,}54438$ |
| Velocidade (rad/s) | $48{,}41374$ |
| Torque hidráulico (N·m) | $200{,}297$ |
| Corrente (A) | $801{,}421$ |

O ponto é de equilíbrio da dinâmica rápida $(x_2,q,\omega)$ com $x_1$ congelado. Como $q^*>Q_b$, a caixa 1 descarrega sob demanda contínua, mesmo com a bomba de poço ligada. Por isso, o ensaio não linear mantém $x_1$ como estado e usa uma janela finita para o degrau e consumo intermitente no ensaio de 24 h.

Na condição de projeto, $q_c=(x_2+P_g)/(R_{2h}+R_c)$. Com $D_g=P_g'(x_2^*)=1{,}2(p_{\mathrm{atm}}/\rho g+P_g^*)/(H_2-x_2^*)$, $T_q=\partial T_h/\partial q$ e $T_\omega=\partial T_h/\partial\omega$, a linearização em torno do ponto é

$$
\begin{gathered}
\delta \dot x_2 = \frac{1}{A_2}\delta q-
     \frac{1+D_g}{A_2(R_{2h}+R_c)}\delta x_2,\\
L_t\delta\dot q = \delta x_1-D_g\delta x_2-
     (R_{1h}+2a_2q^*)\delta q+2a_0\omega^*\delta\omega,\\
J\delta\dot\omega = K_t\delta i-T_q\delta q-(B+T_\omega)\delta\omega,\\
\delta P = \frac{1+D_g}{1+R_{2h}/R_c}\delta x_2 .
\end{gathered}
$$

Os termos de torque são

$$
T_q=\frac{\rho g}{\eta\omega^*}(H_b^*-2a_2q^{*2}),\qquad
T_\omega=\frac{\rho gq^*}{\eta}\left(2a_0-\frac{H_b^*}{\omega^{*2}}\right).
$$

Com $\delta x_1=0$ para a sintonia, essas equações dão a realização $A,B,C_\omega,C_P$. O Jacobiano por diferenças centradas da dinâmica não linear confirmou a realização analítica com erro relativo inferior a $3\times10^{-10}$.

~~~text
>> format long g
~~~

~~~text
>> x1s = 0.5*H1

x1s =

         0.777289792579691
~~~

~~~text
>> pref = 12

pref =

    12
~~~

~~~text
>> Mq = 1 + R2h/Rc

Mq =

          9.75925925925926
~~~

~~~text
>> qs = pref/Rc

qs =

       0.00111111111111111
~~~

~~~text
>> Hts = pref*Mq

Hts =

          117.111111111111
~~~

~~~text
>> x2s = fzero(@(x) x+Pg(x)-Hts,[0 0.99*H2])

x2s =

          3.53743972073745
~~~

~~~text
>> pgs = Pg(x2s)

pgs =

          113.573671390374
~~~

~~~text
>> Hbs = pgs - (h1+x1s-H2) + R1h*qs

Hbs =

          640.544381597794
~~~

~~~text
>> ws = sqrt((Hbs+a2*qs^2)/a0)

ws =

          48.4137413710245
~~~

~~~text
>> Ts = rho*g*Hbs*qs/(eta*ws)

Ts =

          200.297063329519
~~~

~~~text
>> is = (Ts+Bb*ws)/Kt

is =

          801.420639276657
~~~

~~~text
>> Lh

Lh =

          5208.97043832824
~~~

~~~text
>> q_poco_relativo = qs/Qb

q_poco_relativo =

          1.55038759689922
~~~

~~~text
>> dif_ref = obtido-ref

dif_ref =

  Columns 1 through 6

      1.11111111110451e-08      0.000111111111110063       3.9720737448512e-05     -0.000328609626365051       0.00438159779400848       0.00374137102453176

  Columns 7 through 9

      -0.00293667048111956         0.420639276656516      0.000438328236668895
~~~

~~~text
>> pgp = npol*(pa+pgs)/(H2-x2s)

pgp =

          291.215175015276
~~~

~~~text
>> Tq = rho*g*(Hbs-2*a2*qs^2)/(eta*ws)

Tq =

         -514617.490898634
~~~

~~~text
>> Tw = rho*g*qs*(2*a0-Hbs/ws^2)/eta

Tw =

          20.0850277469075
~~~

~~~text
>> A = [-(1+pgp)/(A2*(R2h+Rc)) 1/A2 0; -pgp/Lh -(R1h+2*a2*qs)/Lh 2*a0*ws/Lh; 0 -Tq/Jb -(Bb+Tw)/Jb]

A =

        -0.107749465263882          38.8644896289846                         0
       -0.0559064748904083         -517.755332681018        0.0148708822810098
                         0          64327186.3623292         -2510.77846836344
~~~

~~~text
>> B = [0;0;Kt/Jb]

B =

                         0
                         0
                     31.25
~~~

~~~text
>> Cw = [0 0 1]

Cw =

     0     0     1
~~~

~~~text
>> Cp = [(1+pgp)/Mq 0 0]

Cp =

          29.9423518990985                         0                         0
~~~

~~~text
>> polos_planta = eig(A)

polos_planta =

         -0.12365387381594
         -117.956964668444
         -2910.56093196746
~~~

~~~text
>> s = tf('s');
~~~

~~~text
>> H = @(x) a0*x(3)^2-a2*x(2)^2;
~~~

~~~text
>> f = @(x,i) [(x(2)-(x(1)+Pg(x(1)))/(R2h+Rc))/A2; (h1+x1s-H2+H(x)-Pg(x(1))-R1h*x(2))/Lh; (Kt*i-Bb*x(3)-rho*g*H(x)*x(2)/(eta*x(3)))/Jb];
~~~

~~~text
>> xs = [x2s;qs;ws];
~~~

~~~text
>> residuo_operacao = f(xs,is)

residuo_operacao =

      8.42739281765708e-18
     -4.36504061858729e-17
       1.4210854715202e-11
~~~

~~~text
>> passos = [1e-6 1e-9 1e-5];
~~~

~~~text
>> E = diag(passos);
~~~

~~~text
>> Afd = [(f(xs+E(:,1),is)-f(xs-E(:,1),is))/(2*passos(1)), (f(xs+E(:,2),is)-f(xs-E(:,2),is))/(2*passos(2)), (f(xs+E(:,3),is)-f(xs-E(:,3),is))/(2*passos(3))];
~~~

~~~text
>> Bfd = (f(xs,is+1e-4)-f(xs,is-1e-4))/(2e-4);
~~~

~~~text
>> erro_lin = [norm(A-Afd,inf)/norm(A,inf) norm(B-Bfd,inf)/norm(B,inf)]

erro_lin =

      1.49050799107529e-10      2.51020537689328e-10
~~~

### Projeto sequencial das malhas

As duas funções de transferência da planta linearizada são $G_{\omega i}=C_\omega(sI-A)^{-1}B$ e $G_{Pi}=C_P(sI-A)^{-1}B$. Para a malha interna, o LGR do PI de rotação é

$$
C_W(s)=K_{p,\omega}\frac{s+100}{s},\qquad
1+K_{p,\omega}\left[\frac{s+100}{s}G_{\omega i}(s)\right]=0 .
$$

Selecionamos $s_{d,\omega}=-15\ \mathrm{s^{-1}}$ no eixo real. Essa taxa é muito mais rápida que a escala escolhida para a pressão. O modo hidráulico mais lento permanece acoplado e é incluído também no projeto da malha externa.

Fechada a malha de velocidade, substituímos $\delta i=C_W(\delta\omega_r-G_{\omega i}\delta i)$ na expressão $\delta P=G_{Pi}\delta i$. A planta externa e a equação de seu LGR são

$$
G_{P\omega_r}(s)=\frac{C_W(s)G_{Pi}(s)}{1+C_W(s)G_{\omega i}(s)},\qquad
1+K_{p,P}\left[\frac{s+z_P}{s}G_{P\omega_r}(s)\right]=0.
$$

Para o par de pressão, escolhemos $\zeta_P=0{,}85$ e $\omega_{n,P}=0{,}22\ \mathrm{rad/s}$. No ponto $s_{d,P}$, calculamos $Q=-s_{d,P}/G_{P\omega_r}(s_{d,P})$. Igualando $K_{p,P}s_{d,P}+K_{i,P}=Q$, obtemos $K_{p,P}=\operatorname{Im}(Q)/\operatorname{Im}(s_{d,P})$ e $z_P=[\operatorname{Re}(Q)-K_{p,P}\operatorname{Re}(s_{d,P})]/K_{p,P}$. Confirmamos a fase, o ganho e os polos com o lugar das raízes. O integrador da malha externa garante ganho DC unitário no modelo local estável.

![LGRs de velocidade e pressão sobrepostos e detalhe da seleção do polo de pressão.](figs/q2c_lgr.png){width=100%}

### Realização não linear

Na cascata, a velocidade de referência e a corrente incluem as polarizações do ponto de operação. Limitamos esses dois comandos a valores não negativos. Em cada PI, realimentamos a diferença entre a saída limitada e a saída calculada para evitar o acúmulo do integrador durante a saturação. A malha externa usa a carga da caixa 2 dividida por $1+R_{2h}/R_c$. Essa grandeza coincide com a pressão efetiva quando só o chuveiro está aberto. Fora desse período, ela indica a pressão disponível para a próxima abertura. A pressão real do nó e as vazões usam a configuração instantânea das válvulas.

Primeiro aplicamos um degrau de $11{,}5$ para $12\ \mathrm{mca}$ com o chuveiro aberto. Depois aplicamos os mesmos trens de pulsos da Q2a por 24 h com a caixa pressurizada no início.

~~~text
>> format short g
~~~

~~~text
>> Gwi = ss(A,B,Cw,0);
~~~

~~~text
>> Gpi = ss(A,B,Cp,0);
~~~

~~~text
>> zw = 100

zw =

   100
~~~

~~~text
>> sdw = -15

sdw =

   -15
~~~

~~~text
>> Pw = Gwi*(s+zw)/s;
~~~

~~~text
>> fase_w = rad2deg(angle(evalfr(Pw,sdw)))

fase_w =

   180
~~~

~~~text
>> [Kpw,polos_w] = rlocfind(Pw,sdw)

Kpw =

       3.3459


polos_w =

      -2997.6
      -120.49
          -15
     -0.11186
~~~

~~~text
>> Kiw = Kpw*zw

Kiw =

       334.59
~~~

~~~text
>> C_W = Kpw*(s+zw)/s;
~~~

~~~text
>> Tw = feedback(C_W*Gwi,1);
~~~

~~~text
>> dominantes_w = pole(Tw)

dominantes_w =

      -2997.6
      -120.49
          -15
     -0.11186
~~~

~~~text
>> Canais = ss(A,B,[Cw;Cp],[0;0]); Tduas = feedback(series(C_W,Canais),1,1,1);
~~~

~~~text
>> Gpw = minreal(Tduas(2,1));
~~~

~~~text
>> wteste = [0.01 0.1 1 10];
~~~

~~~text
>> rw = freqresp(C_W,wteste);
~~~

~~~text
>> resp_ind = rw.*freqresp(Gpi,wteste)./(1+rw.*freqresp(Gwi,wteste));
~~~

~~~text
>> erro_FT = max([max(abs(resp_ind-freqresp(Gpw,wteste)),[],'all') abs(dcgain(Gpw)-dcgain(Gpi)/dcgain(Gwi))])

erro_FT =

   6.5033e-16
~~~

~~~text
>> zeta_p = 0.85

zeta_p =

         0.85
~~~

~~~text
>> wnp = 0.22

wnp =

         0.22
~~~

~~~text
>> sdp = wnp*(-zeta_p+1i*sqrt(1-zeta_p^2))

sdp =

       -0.187 +    0.11589i
~~~

~~~text
>> alvo = -sdp/evalfr(Gpw,sdp)

alvo =

    -0.025211 +    0.89835i
~~~

~~~text
>> kpalvo = imag(alvo)/imag(sdp)

kpalvo =

       7.7516
~~~

~~~text
>> kialvo = real(alvo)-kpalvo*real(sdp)

kialvo =

       1.4243
~~~

~~~text
>> zp = kialvo/kpalvo

zp =

      0.18375
~~~

~~~text
>> Pp = Gpw*(s+zp)/s;
~~~

~~~text
>> fase_p = rad2deg(angle(evalfr(Pp,sdp)))

fase_p =

   180
~~~

~~~text
>> [Kpp,polos_p] = rlocfind(Pp,sdp)

Kpp =

       7.7516


polos_p =

      -2997.6 +          0i
      -120.48 +          0i
      -14.744 +          0i
       -0.187 +    0.11589i
       -0.187 -    0.11589i
~~~

~~~text
>> Kip = Kpp*zp

Kip =

       1.4243
~~~

~~~text
>> C_P = Kpp*(s+zp)/s;
~~~

~~~text
>> Tp = feedback(C_P*Gpw,1);
~~~

~~~text
>> ess_linear = abs(1-dcgain(Tp))

ess_linear =

   1.1102e-16
~~~

~~~text
>> info_linear = stepinfo(Tp,'SettlingTimeThreshold',0.02)

info_linear = 

  struct with fields:

         RiseTime: 5.8078
    TransientTime: 21.951
     SettlingTime: 21.951
      SettlingMin: 0.90808
      SettlingMax: 1.0523
        Overshoot: 5.2335
       Undershoot: 0
             Peak: 1.0523
         PeakTime: 13.298
~~~

~~~text
>> p_inicial_local = local.y.Data(1)

p_inicial_local =

         11.5
~~~

~~~text
>> info_local = stepinfo(local.y.Data-11.5,local.y.Time,0.5,'SettlingTimeThreshold',0.02)

info_local = 

  struct with fields:

         RiseTime: 5.8172
    TransientTime: 22.365
     SettlingTime: 22.365
      SettlingMin: 0.45253
      SettlingMax: 0.52903
        Overshoot: 5.8059
       Undershoot: 3.5527e-13
             Peak: 0.52903
         PeakTime: 13.218
~~~

~~~text
>> p_fim_local = local.y.Data(end)

p_fim_local =

           12
~~~

~~~text
>> erro_fim_local = abs(12-p_fim_local)

erro_fim_local =

   1.5654e-05
~~~

~~~text
>> corrente_pico_local = max(local.u.Data)

corrente_pico_local =

       843.86
~~~

~~~text
>> q_final_local_Lmin = 60000*local.qc.Data(end)

q_final_local_Lmin =

       66.667
~~~

~~~text
>> nivel_min_local = min(local.x1.Data)

nivel_min_local =

      0.51767
~~~

~~~text
>> p_min_pulso = min(out.p_no.Data(pulsos))

p_min_pulso =

       9.1498
~~~

~~~text
>> p_estavel_faixa = [min(out.p_no.Data(trecho_estavel)) max(out.p_no.Data(trecho_estavel))]

p_estavel_faixa =

           12           12
~~~

~~~text
>> lim_x1_pulsos = [min(out.x1.Data) max(out.x1.Data)]

lim_x1_pulsos =

     0.034089       1.3991
~~~

~~~text
>> lim_x2_pulsos = [min(out.x2.Data) max(out.x2.Data)]

lim_x2_pulsos =

       3.4176       3.6213
~~~

~~~text
>> corrente_pico_pulsos = max(out.u.Data)

corrente_pico_pulsos =

       889.83
~~~

~~~text
>> pico_omega = max(out.omega.Data)

pico_omega =

        53.07
~~~

![Dois controladores PI em cascata e a planta hidropneumática no Simulink.](figs/q2c_simulink.png){width=100%}

![Detalhe da planta com quatro estados e lógica hidráulica.](figs/q2c_planta.png){width=100%}

![Scope do degrau de pressão do chuveiro, em mca. Tempo em segundos.](figs/q2c_scope_real_ry.png){width=85%}

![Scope da corrente da bomba pressurizadora, em ampères. Tempo em segundos.](figs/q2c_scope_real_u.png){width=85%}

![Níveis, pressão, vazões e corrente na simulação de 24 h com pressurização.](figs/q2c_pulsos.png){width=93%}

No modelo local, os ganhos e os polos selecionados são

| Malha | Ganho proporcional | Ganho integral | Polo selecionado ($\mathrm{s^{-1}}$) |
|---|---:|---:|---:|
| Velocidade | $3{,}3459$ | $334{,}59$ | $-15$ |
| Pressão | $7{,}7516$ | $1{,}4243$ | $-0{,}187\pm j0{,}11589$ |

A malha não linear do degrau atingiu 12 mca com erro absoluto de $1{,}57\times 10^{-5}\ \mathrm{mca}$ em 150 s. A vazão final foi de $66{,}67\ \mathrm{L/min}$. Medimos o sobressinal e a acomodação em relação à variação de 0,5 mca.

| Métrica do degrau de pressão | Especificação | Modelo linear | Simulink não linear |
|---|---:|---:|---:|
| Pressão final (mca) | $12$ | $12$ | $12{,}0000$ |
| Amortecimento do par dominante | — | $0{,}85$ | — |
| Erro estacionário analítico (mca) | — | $0$ | — |
| Erro absoluto em 150 s (mca) | — | — | $1{,}57\times10^{-5}$ |
| Acomodação a 2% (s) | — | $21{,}95$ | $22{,}37$ |
| Subida de 10% a 90% (s) | — | $5{,}81$ | $5{,}82$ |
| Sobressinal na variação de 0,5 mca | — | $5{,}23\%$ | $5{,}81\%$ |
| Pico de corrente (A) | — | — | $843{,}86$ |

Com as saídas fechadas, a bomba reduz a vazão e a pressão fica retida no reservatório. Sem consumo, o sistema modelado não tem um caminho de descarga para reduzir a carga até a referência. Na abertura seguinte, há um transitório de pressão e vazão. Na simulação de 24 h, o nível mínimo da caixa 1 foi $0{,}0341\ \mathrm m$ e o pico de corrente foi $889{,}83\ \mathrm A$.

## d) Comparação de desempenho

| Indicador de 24 h | Caixas abertas | Caixa 2 hermética | Pressurização |
|---|---:|---:|---:|
| Pressão máxima de teste no trecho central dos pulsos do chuveiro (mca) | $0{,}372$ | $0{,}118$ | $12{,}953$ |
| Vazão máxima do chuveiro (L/min) | $0$ | $0$ | $82{,}70$ |
| Vazão máxima da torneira (L/min) | $2{,}186$ | $0{,}723$ | $79{,}37$ |
| Volume entregue ao chuveiro (L) | $0$ | $0$ | $7886$ |

A faixa central desconsidera o primeiro e o último segundo de cada pulso. Durante a abertura pressurizada, a menor pressão medida foi $9{,}15\ \mathrm{mca}$. Nos últimos cinco minutos de cada pulso, a pressão fica em $12{,}00\ \mathrm{mca}$ e a vazão em $66{,}67\ \mathrm{L/min}$, na precisão apresentada. A vazão máxima inclui o instante de abertura, quando o reservatório ainda está pré-carregado. Nos dois casos por gravidade, a pressão disponível não atinge o limiar funcional de 3,5 mca.

~~~text
>> format short g
~~~

~~~text
>> p_ch_max = [max(a.p_ch_teste.Data(teste_a)) max(b.p_ch_teste.Data(teste_b)) max(c.y.Data(teste_c))]

p_ch_max =

      0.37185       0.1181       12.953
~~~

~~~text
>> p_ch_min_c = min(c.y.Data(teste_c))

p_ch_min_c =

       9.1498
~~~

~~~text
>> p_ch_faixa_regime = [min(c.y.Data(estavel_c)) max(c.y.Data(estavel_c))]

p_ch_faixa_regime =

           12           12
~~~

~~~text
>> q_ch_pico = 60000*[max(a.qc.Data) max(b.qc.Data) max(c.qc.Data)]

q_ch_pico =

            0            0       82.695
~~~

~~~text
>> q_t_pico = 60000*[max(a.qt.Data) max(b.qt.Data) max(c.qt.Data)]

q_t_pico =

       2.1861      0.72294       79.369
~~~

~~~text
>> vol_ch_L = 1000*[trapz(tA,a.qc.Data) trapz(tB,b.qc.Data) trapz(tC,c.qc.Data)]

vol_ch_L =

            0            0       7885.8
~~~

~~~text
>> q_ch_faixa_regime = 60000*[min(c.qc.Data(estavel_c)) max(c.qc.Data(estavel_c))]

q_ch_faixa_regime =

       66.667       66.667
~~~

![Comparação da pressão disponível e da vazão no primeiro pulso do chuveiro.](figs/q2d_comparacao.png){width=98%}

A vazão de $66{,}67\ \mathrm{L/min}$ excede os 43 L/min da bomba de poço. O reservatório mantém a diferença durante os pulsos, e a boia repõe água nos períodos de menor consumo. O funcionamento contínuo a 12 mca exigiria mais abastecimento. Ademais, as resistências fornecidas exigem cerca de 640,5 mca na bomba pressurizadora e mais de 800 A mesmo em regime. A pressão foi atingida no modelo ideal. O esforço e a carga calculados são incompatíveis com uma instalação residencial típica.

# Questão 3 — Compensação e realimentação de estados

A planta fornecida tem realimentação unitária. Com $a=(p_1+p_3)/p_2$ e $b=p_4/8$, a expansão do denominador fornece

$$
G(s)=\frac{50s+50p_1}
 {s^3+(a+b)s^2+(p_1+ab)s+bp_1}.
$$

Os polos de malha aberta são $-2{,}014941$, $-0{,}074342$ e $-0{,}012891\ \mathrm{s^{-1}}$. O zero é $-0{,}149795\ \mathrm{s^{-1}}$ e $G(0)=3878{,}5515$. A conversão para espaço de estados e a reconstrução da função de transferência reproduziram os coeficientes originais com diferenças inferiores a $3\times10^{-15}$.

~~~text
>> s = tf('s');
~~~

~~~text
>> G = 50*(s+p1)/((s+p4/8)*(s^2+((p1+p3)/p2)*s+p1))

G =
 
               50 s + 7.49
  -------------------------------------
  s^3 + 2.102 s^2 + 0.1767 s + 0.001931
 
Continuous-time transfer function.
Model Properties
~~~

~~~text
>> [num,den] = tfdata(G,'v')

num =

                         0                         0                        50          7.48975227232222


den =

                         1          2.10217430920055          0.17672884897375       0.00193106942384636
~~~

~~~text
>> pG = sort(pole(G))

pG =

         -2.01494073937657
       -0.0743421593097528
       -0.0128914105142201
~~~

~~~text
>> zG = zero(G)

zG =

        -0.149795045446444
~~~

~~~text
>> g0 = dcgain(G)

g0 =

          3878.55153203343
~~~

~~~text
>> refs = [-2.01494; -0.074342; -0.012891; -0.149795; 3878.55]

refs =

                  -2.01494
                 -0.074342
                 -0.012891
                 -0.149795
                   3878.55
~~~

~~~text
>> delta = [pG; zG; g0] - refs

delta =

     -7.39376572855832e-07
      -1.5930975276468e-07
      -4.1051422005299e-07
     -4.54464444687996e-08
       0.00153203342597408
~~~

~~~text
>> [A,B,Cm,Dm] = tf2ss(num,den)

A =

         -2.10217430920055         -0.17672884897375      -0.00193106942384636
                         1                         0                         0
                         0                         1                         0


B =

     1
     0
     0


Cm =

                         0                        50          7.48975227232222


Dm =

     0
~~~

~~~text
>> [num2,den2] = ss2tf(A,B,Cm,Dm)

num2 =

                         0                         0                        50          7.48975227232223


den2 =

                         1          2.10217430920055         0.176728848973749       0.00193106942384636
~~~

~~~text
>> max(abs(num2 - [zeros(1,numel(den)-numel(num)) num]))

ans =

      1.77635683940025e-15
~~~

~~~text
>> max(abs(den2 - den))

ans =

      2.22044604925031e-15
~~~

## a) Compensador por cancelamento

O LGR com ganho puro obedece a $1+K G(s)=0$. Para verificar se o par com $\zeta=0{,}5$ é dominante, sejam os polos $-\sigma\pm j\sqrt3\,\sigma$ e $-r$. Denotando os três coeficientes do denominador de $G$ por $d_2,d_1,d_0$, a equação característica é

$$
\begin{gathered}
(s+r)(s^2+2\sigma s+4\sigma^2)
 = s^3+d_2s^2+(d_1+50K)s+d_0+50p_1K,\\
r = d_2-2\sigma,\qquad K=\frac{2d_2\sigma-d_1}{50},\\
0 = 8\sigma^3-4d_2\sigma^2+2p_1d_2\sigma+d_0-p_1d_1.
\end{gathered}
$$

A solução real positiva dá $K=0{,}07832$ e $\sigma=0{,}97345\ \mathrm{s^{-1}}$. O polo real em $-0{,}15527\ \mathrm{s^{-1}}$ decai mais lentamente que o par. O erro calculado com o ganho puro é de $0{,}328\%$.

![LGR da planta com a interseção em $\zeta=0{,}5$.](figs/q3a_lgr_planta.png){width=80%}

O zero do compensador cancela o polo lento da planta em $-b$. O polo do compensador cancela o zero da planta em $-p_1$. Isso deixa um par de segunda ordem no caminho de referência, para a planta nominal e condições iniciais nulas.

$$
C(s)=K\frac{s+b}{s+p_1},\qquad
P(s)=\frac{50}{s^2+as+p_1},\qquad
1+K P(s)=0.
$$

Igualando o termo em $s$ da equação característica a $2\zeta\omega_n$, resulta $\omega_n=a$ para $\zeta=0{,}5$. Em $s_d=-a/2+j\sqrt3\,a/2$, o denominador de $P(s_d)$ é $p_1-a^2<0$, logo a fase do LGR é $180^\circ$. A condição de módulo fornece $K=(a^2-p_1)/50$. O **`rlocfind`** retorna $K=0{,}084306$ e o par $-1{,}0446\pm j1{,}8094\ \mathrm{s^{-1}}$.

$$
K_p=\lim_{s\to0}K P(s)=28{,}141,\qquad
e_{ss}=\frac{1}{1+K_p}=0{,}034316.
$$

Os modos cancelados continuam estáveis na realização completa. Erros paramétricos e condições iniciais não nulas podem fazer aparecer a dinâmica lenta.

~~~text
>> format short g
~~~

~~~text
>> polo = pole(G)

polo =

      -2.0149
    -0.074342
    -0.012891
~~~

~~~text
>> sigma_todos = roots([8 -4*den(2) 2*p1*den(2) den(4)-p1*den(3)])

sigma_todos =

      0.97345 +          0i
     0.038817 +   0.040555i
     0.038817 -   0.040555i
~~~

~~~text
>> sigma = sort(real(sigma_todos(abs(imag(sigma_todos)) < 1e-9 & real(sigma_todos)>0)))

sigma =

      0.97345
~~~

~~~text
>> ganho_puro = (2*den(2)*sigma - den(3))/50

ganho_puro =

      0.07832
~~~

~~~text
>> terceiro_polo = -den(2)+2*sigma

terceiro_polo =

     -0.15527
~~~

~~~text
>> erro_percentual_ganho_puro = 100./(1+ganho_puro*dcgain(G))

erro_percentual_ganho_puro =

      0.32812
~~~

~~~text
>> Cforma = (s+p4/8)/(s+p1);
~~~

~~~text
>> P = minreal(Cforma*G);
~~~

~~~text
>> [num_P,den_P] = tfdata(P,'v')

num_P =

     0     0    50


den_P =

            1       2.0893       0.1498
~~~

~~~text
>> zeta = 0.5

zeta =

          0.5
~~~

~~~text
>> wn = a/(2*zeta)

wn =

       2.0893
~~~

~~~text
>> pd = wn*(-zeta + 1i*sqrt(1-zeta^2))

pd =

      -1.0446 +     1.8094i
~~~

~~~text
>> fase = rad2deg(angle(evalfr(P,pd)))

fase =

   180
~~~

~~~text
>> [K,polos] = rlocfind(P,pd)

K =

     0.084306


polos =

      -1.0446 +     1.8094i
      -1.0446 -     1.8094i
~~~

~~~text
>> min(abs(polos-pd))

ans =

   4.9651e-16
~~~

~~~text
>> zeta_obtido = -real(pd)/abs(pd)

zeta_obtido =

          0.5
~~~

~~~text
>> C3 = K*Cforma;
~~~

~~~text
>> polos_sem_cancelar = pole(feedback(C3*G,1))

polos_sem_cancelar =

      -1.0446 +     1.8094i
      -1.0446 -     1.8094i
      -0.1498 +          0i
    -0.012891 +          0i
~~~

~~~text
>> Kp = dcgain(C3*G)

Kp =

       28.141
~~~

~~~text
>> ess_percentual = 100/(1+Kp)

ess_percentual =

       3.4316
~~~

~~~text
>> T3 = feedback(K*P,1);
~~~

~~~text
>> stepinfo(T3,'SettlingTimeThreshold',0.02)

ans = 

  struct with fields:

         RiseTime: 0.78449
    TransientTime: 3.8654
     SettlingTime: 3.8654
      SettlingMin: 0.89956
      SettlingMax: 1.123
        Overshoot: 16.293
       Undershoot: 0
             Peak: 1.123
         PeakTime: 1.7193
~~~

~~~text
>> stepinfo(yy,ts,dcgain(T3),'SettlingTimeThreshold',0.02)

ans = 

  struct with fields:

         RiseTime: 0.78399
    TransientTime: 3.8655
     SettlingTime: 3.8655
      SettlingMin: 0.87967
      SettlingMax: 1.1231
        Overshoot: 16.302
       Undershoot: 0
             Peak: 1.1231
         PeakTime: 1.7312
~~~

~~~text
>> max(abs(uu))

ans =

     0.084306
~~~

~~~text
>> erro_sim_percentual = 100*abs(rr(end)-yy(end))

erro_sim_percentual =

       3.4317
~~~

![LGR compensado e polos escolhidos.](figs/q3a_lgr.png){width=80%}

![Modelo da Q3a com compensador e planta implementados separadamente.](figs/q3a_simulink.png){width=90%}

![Scope da Q3a com referência em amarelo e saída em azul. Tempo em segundos.](figs/q3a_scope_real_ry.png){width=85%}

![Scope do esforço de controle, em unidades arbitrárias. Tempo em segundos.](figs/q3a_scope_real_u.png){width=85%}

| Indicador | Especificação | Simulink |
|---|---:|---:|
| Amortecimento do par $\zeta$ | $0{,}5$ | $0{,}5$ |
| Erro estacionário | $\leq 4\%$ | $3{,}432\%$ |
| Sobressinal sobre o valor final | — | $16{,}30\%$ |
| Acomodação a 2% | — | $3{,}866\ \mathrm{s}$ |
| Subida de 10% a 90% | — | $0{,}784\ \mathrm{s}$ |
| Pico de $\lvert u\rvert$ | — | $0{,}08431$ u.a. |

## b) Realimentação de estados e observador

Para $D=0$, definimos o estado auxiliar $X_3(s)=U(s)/(s^3+d_2s^2+d_1s+d_0)$. Com $X_2=sX_3$ e $X_1=sX_2$, segue a forma canônica controlável

$$
A=\begin{bmatrix}
-d_2&-d_1&-d_0\\
1&0&0\\
0&1&0
\end{bmatrix},\quad
B=\begin{bmatrix}1\\0\\0\end{bmatrix},\quad
C=\begin{bmatrix}0&50&50p_1\end{bmatrix}.
$$

A planta é controlável e observável. As matrizes $\mathcal C=[B,AB,A^2B]$ e $\mathcal O=[C^\mathsf{T},(CA)^\mathsf{T},(CA^2)^\mathsf{T}]^\mathsf{T}$ têm posto três. Para rastrear degraus, introduzimos $\dot\xi=r-y$:

$$
\frac{d}{dt}\begin{bmatrix}x\\\xi\end{bmatrix}
 =\underbrace{\begin{bmatrix}A&0\\-C&0\end{bmatrix}}_{A_a}
 \begin{bmatrix}x\\\xi\end{bmatrix}
 +\underbrace{\begin{bmatrix}B\\0\end{bmatrix}}_{B_a}u
 +\begin{bmatrix}0\\0\\0\\1\end{bmatrix}r,\qquad
 u=-K_x x+K_i\xi.
$$

O sistema aumentado tem posto de controlabilidade quatro. Adotamos $\omega_n=0{,}15\ \mathrm{rad/s}$, da ordem da frequência do zero da planta, para limitar a amplificação transitória associada ao zero. O par dominante é $-0{,}10605\pm j0{,}10608\ \mathrm{s^{-1}}$. Os polos em $-0{,}33$ e $-0{,}42\ \mathrm{s^{-1}}$ decaem mais de três vezes mais rápido que o par. A alocação dá

$$
K_x=\begin{bmatrix}-1{,}1401&0{,}14345&0{,}023523\end{bmatrix},\qquad K_i=4{,}1637\times10^{-4}.
$$

O observador de ordem completa usa o mesmo $u$ aplicado à planta e a inovação $y-C\hat x$:

$$
\dot{\hat x}=A\hat x+Bu+L(y-C\hat x),\qquad
\frac{d}{dt}(x-\hat x)=(A-LC)(x-\hat x).
$$

Os polos do observador foram alocados em $-0{,}45$, $-0{,}49$ e $-0{,}52\ \mathrm{s^{-1}}$, entre 4,2 e 4,9 vezes mais rápidos que a taxa de decaimento dominante do controlador. O ganho é $L=[0{,}039143,\ -0{,}0099601,\ -0{,}019249]^\mathsf{T}$. Na realimentação estimada, a lei de controle usa $\hat x$ no lugar de $x$. A dinâmica em $(x,\xi,x-\hat x)$ é triangular em blocos. Seus polos são os quatro polos do controlador e os três polos do observador. Em equilíbrio, $\dot\xi=0$ implica $r=y$.

~~~text
>> format short g
~~~

~~~text
>> [A,B,Cm,Dm] = tf2ss(num,den)

A =

      -2.1022     -0.17673   -0.0019311
            1            0            0
            0            1            0


B =

     1
     0
     0


Cm =

            0           50       7.4898


Dm =

     0
~~~

~~~text
>> nctr = rank(ctrb(A,B))

nctr =

     3
~~~

~~~text
>> nobs = rank(obsv(A,Cm))

nobs =

     3
~~~

~~~text
>> Aa = [A zeros(3,1); -Cm 0]

Aa =

      -2.1022     -0.17673   -0.0019311            0
            1            0            0            0
            0            1            0            0
            0          -50      -7.4898            0
~~~

~~~text
>> Ba = [B;0]

Ba =

     1
     0
     0
     0
~~~

~~~text
>> nctr_a = rank(ctrb(Aa,Ba))

nctr_a =

     4
~~~

~~~text
>> zeta = 0.707

zeta =

        0.707
~~~

~~~text
>> wn = 0.15

wn =

         0.15
~~~

~~~text
>> pd = wn*(-zeta+1i*sqrt(1-zeta^2))

pd =

     -0.10605 +    0.10608i
~~~

~~~text
>> p_desejados = [pd conj(pd) -0.33 -0.42]

p_desejados =

     -0.10605 +    0.10608i     -0.10605 -    0.10608i        -0.33 +          0i        -0.42 +          0i
~~~

~~~text
>> K = place(Aa,Ba,p_desejados)

K =

      -1.1401      0.14345     0.023523  -0.00041637
~~~

~~~text
>> Kx = K(1:3)

Kx =

      -1.1401      0.14345     0.023523
~~~

~~~text
>> Ki = -K(4)

Ki =

   0.00041637
~~~

~~~text
>> Acl = Aa-Ba*K;
~~~

~~~text
>> polos_controlador = eig(Acl)

polos_controlador =

        -0.42 +          0i
        -0.33 +          0i
     -0.10605 +    0.10608i
     -0.10605 -    0.10608i
~~~

~~~text
>> T = ss(Acl,[0;0;0;1],[Cm 0],0);
~~~

~~~text
>> ess = abs(1-dcgain(T))

ess =

     0
~~~

~~~text
>> p_obs = [-0.45 -0.49 -0.52]

p_obs =

        -0.45        -0.49        -0.52
~~~

~~~text
>> L = place(A',Cm',p_obs)'

L =

     0.039143
   -0.0099601
    -0.019249
~~~

~~~text
>> polos_observador = eig(A-L*Cm)

polos_observador =

        -0.52
        -0.49
        -0.45
~~~

~~~text
>> x0_real = zeros(3,1)

x0_real =

     0
     0
     0
~~~

~~~text
>> x0_planta = [0.001;0;0]

x0_planta =

        0.001
            0
            0
~~~

~~~text
>> x0_observador = zeros(3,1)

x0_observador =

     0
     0
     0
~~~

~~~text
>> medidas_real = stepinfo(y_real,t,1,'SettlingTimeThreshold',0.02)

medidas_real = 

  struct with fields:

         RiseTime: 11.408
    TransientTime: 39.906
     SettlingTime: 39.906
      SettlingMin: 0.9006
      SettlingMax: 1.0848
        Overshoot: 8.4777
       Undershoot: 0
             Peak: 1.0848
         PeakTime: 25.681
~~~

~~~text
>> medidas_obs = stepinfo(y_obs,t,1,'SettlingTimeThreshold',0.02)

medidas_obs = 

  struct with fields:

         RiseTime: 13.794
    TransientTime: 40.809
     SettlingTime: 40.809
      SettlingMin: 0.90152
      SettlingMax: 1.0777
        Overshoot: 7.7655
       Undershoot: 0
             Peak: 1.0777
         PeakTime: 27.131
~~~

~~~text
>> pico_u = [max(abs(u_real)) max(abs(u_obs))]

pico_u =

    0.0027573    0.0024715
~~~

~~~text
>> erro_final = abs([1-y_real(end) 1-y_obs(end)])

erro_final =

    5.315e-06   5.4733e-06
~~~

~~~text
>> norma_inicio_e_fim = norma_e([1 end])

norma_inicio_e_fim =

        0.001
   2.7853e-17
~~~

![Modelo com os dois ensaios em paralelo.](figs/q3b_simulink.png){width=78%}

![Ramo de realimentação de estados medidos.](figs/q3b_ramo_real.png){width=100%}

![Ramo com observador e realimentação de estados estimados.](figs/q3b_ramo_estimado.png){width=100%}

![Referência e resposta do ramo com estados medidos.](figs/q3b_estados_reais_scope_ry.png){width=80%}

![Esforço de controle com estados medidos.](figs/q3b_estados_reais_scope_u.png){width=80%}

![Scope do ramo estimado. A referência está em amarelo e a saída em azul. Tempo em segundos.](figs/q3b_scope_real_ry.png){width=85%}

![Scope do esforço de controle no ramo estimado, em unidades arbitrárias. Tempo em segundos.](figs/q3b_scope_real_u.png){width=85%}

![Norma do erro do observador.](figs/q3b_erro_estimacao.png){width=80%}

No primeiro ensaio, a planta começa com estado nulo. No segundo, $x(0)=[0{,}001,\ 0,\ 0]^\mathsf{T}$ e $\hat x(0)=0$. A norma do erro cai de $10^{-3}$ para $2{,}8\times10^{-17}$ ao fim de $120\ \mathrm{s}$. A diferença nas condições iniciais afeta o transitório. Ambos os ensaios convergem ao mesmo valor final.

| Indicador | Especificação | Estado medido | Estado estimado |
|---|---:|---:|---:|
| Amortecimento do par $\zeta$ | $0{,}707$ | $0{,}707$ | $0{,}707$ |
| Erro estacionário analítico | $0$ | $0$ | $0$ |
| Erro absoluto em $120\ \mathrm{s}$ | — | $5{,}32\times10^{-6}$ | $5{,}47\times10^{-6}$ |
| Sobressinal | — | $8{,}48\%$ | $7{,}77\%$ |
| Acomodação a 2% | — | $39{,}91\ \mathrm{s}$ | $40{,}81\ \mathrm{s}$ |
| Subida de 10% a 90% | — | $11{,}41\ \mathrm{s}$ | $13{,}79\ \mathrm{s}$ |
| Pico de $\lvert u\rvert$ (u.a.) | — | $0{,}00276$ | $0{,}00247$ |

# Questão 4 — Portão pivotante robô

## a) Modelo do portão e do motor

A opção é $1+\operatorname{mod}(181,5)=2$. O portão gira em torno de um eixo vertical e o conjunto motor e redutor fica na ponta do portão, a $a=3\ \mathrm{m}$ do eixo. O pneu tem raio adotado de $r_w=0{,}075\ \mathrm{m}$ e a redução é $N=40$. Com rolamento sem deslizamento,

$$
\omega_c=\omega_m/N,\qquad v=r_w\omega_c,\qquad
\dot\theta=\frac{v}{a}=\frac{r_w}{aN}\omega_m=k\omega_m,\qquad
x_{\mathrm{ponta}}=a\theta.
$$

A massa calculada pelas matrículas é $M_p=40{,}1008\ \mathrm{kg}$. Para uma placa uniforme girando em torno da borda, $J_p=\int_0^a \ell^2(M_p/a)\,d\ell=M_pa^2/3$. Da energia cinética do portão, $\tfrac12J_p\dot\theta^2=\tfrac12J_{\mathrm{ref}}\omega_m^2$, obtemos $J_{\mathrm{ref}}=J_p k^2$. Resulta $J_{\mathrm{eq}}=J_m+J_{\mathrm{ref}}=0{,}02504699\ \mathrm{kg\,m^2}$. Desprezamos o atrito do pivô, o atrito de rolamento e a massa do conjunto sobre o portão. Como o eixo é vertical, a gravidade não produz torque de abertura.

Com $R_a=2\ \Omega$, $L_a=0{,}25\ \mathrm{mH}$, $K_b=0{,}25\ \mathrm{V\,s/rad}$, $K_i=9\ \mathrm{N\,m/A}$ e $B_m=1{,}2\ \mathrm{N\,m\,s/rad}$, as equações do motor são

$$
L_a\dot i=V_a-R_ai-K_b\omega_m,\qquad
J_{\mathrm{eq}}\dot\omega_m=K_i i-B_m\omega_m.
$$

Em Laplace, $I=(J_{\mathrm{eq}}s+B_m)W_m/K_i$. Substituindo na equação elétrica,

$$
G_m(s)=\frac{W_m}{V_a}
=\frac{K_i}{(R_a+L_as)(B_m+J_{\mathrm{eq}}s)+K_iK_b},\qquad
\frac{\Theta}{V_a}=\frac{k}{s}G_m(s).
$$

O ganho $K_i=9\ \mathrm{N\,m/A}$ desta equação é a constante de torque do motor. A função obtida pelas equações em espaço de estados coincide com $G_m$ no teste em frequência. Os polos são $-7954{,}55$ e $-93{,}356\ \mathrm{s^{-1}}$ e o ganho DC é $1{,}93548\ \mathrm{rad/(s\,V)}$.

~~~text
>> format long g
~~~

~~~text
>> opcao = 1+mod(181,5)

opcao =

     2
~~~

~~~text
>> Mp

Mp =

                   40.1008
~~~

~~~text
>> k

k =

                  0.000625
~~~

~~~text
>> Jporta

Jporta =

                  120.3024
~~~

~~~text
>> Jref

Jref =

             4.6993125e-05
~~~

~~~text
>> Jeq

Jeq =

            0.025046993125
~~~

~~~text
>> pp = sort(pole(Gm))

pp =

         -7954.55409886695
         -93.3558436164186
~~~

~~~text
>> g0 = dcgain(Gm)

g0 =

          1.93548387096774
~~~

~~~text
>> dif_inercias = [Jref-4.6993e-5 Jeq-0.02504699]

dif_inercias =

      1.24999999995192e-10      3.12499999835514e-09
~~~

~~~text
>> dif_polos = pp-[-7954.55;-93.356]

dif_polos =

      -0.00409886694706074
      0.000156383581355612
~~~

~~~text
>> dif_ganho = g0-1.93548

dif_ganho =

       3.8709677416815e-06
~~~

~~~text
>> [num_g,den_g] = tfdata(Gm,'v')

num_g =

     0     0     9


den_g =

         6.26174828125e-06             0.05039398625                      4.65
~~~

~~~text
>> Gp_ss = tf(ss(Am,Bm_in,Cm,0));
~~~

~~~text
>> delta_f = max(abs(freqresp(Gp_ss,[0 1 10 1000])./freqresp(Gm,[0 1 10 1000])-1),[],'all')

delta_f =

      2.22044604925031e-16
~~~

~~~text
>> wref

wref =

           104.71975511966
~~~

~~~text
>> Vreg

Vreg =

          54.1052068118242
~~~

~~~text
>> v_ponta = a*k*wref

v_ponta =

         0.196349540849362
~~~

~~~text
>> tempo_90 = (pi/2)/(k*wref)

tempo_90 =

    24
~~~

~~~text
>> arco = a*pi/2

arco =

          4.71238898038469
~~~

## b) PI de velocidade

A referência de $25\ \mathrm{rpm}$ na coroa equivale a $1000\ \mathrm{rpm}=104{,}7198\ \mathrm{rad/s}$ no motor. Em regime, a ponta percorre $0{,}19635\ \mathrm{m/s}$ e a inclinação nominal de $\theta(t)$ é $0{,}06545\ \mathrm{rad/s}$. Um quarto de volta corresponde a um arco de $4{,}7124\ \mathrm{m}$ e leva cerca de 24 s.

$$
C(s)=K_p\frac{s+10}{s},\qquad
1+K_p\left[\frac{s+10}{s}G_m(s)\right]=0 .
$$

Escolhemos o polo dominante em $-4\ \mathrm{s^{-1}}$, que dá uma escala de acomodação de aproximadamente 1 s. O zero em $-10\ \mathrm{s^{-1}}$ coloca esse ponto no trecho real entre o zero e a origem. A fase é $180^\circ$ e o módulo fornece $K_p=0{,}32952$ e ganho integral $3{,}2952$. Os demais polos são $-149{,}99$ e $-7893{,}9\ \mathrm{s^{-1}}$.

~~~text
>> format short g
~~~

~~~text
>> rpm_coroa = 25

rpm_coroa =

    25
~~~

~~~text
>> wref

wref =

       104.72
~~~

~~~text
>> z = 10

z =

    10
~~~

~~~text
>> pd = -4

pd =

    -4
~~~

~~~text
>> P = Gm*(s+z)/s;
~~~

~~~text
>> fase = rad2deg(angle(evalfr(P,pd)))

fase =

   180
~~~

~~~text
>> [Kp,polos] = rlocfind(P,pd)

Kp =

      0.32952


polos =

      -7893.9
      -149.99
           -4
~~~

~~~text
>> min(abs(polos-pd))

ans =

   8.8818e-16
~~~

~~~text
>> Ki = Kp*z

Ki =

       3.2952
~~~

~~~text
>> PI = Kp*(s+z)/s;
~~~

~~~text
>> T = feedback(PI*Gm,1);
~~~

~~~text
>> ess = abs(1-dcgain(T))

ess =

     0
~~~

~~~text
>> stepinfo(wref*T,'SettlingTimeThreshold',0.02)

ans = 

  struct with fields:

         RiseTime: 0.45279
    TransientTime: 0.85718
     SettlingTime: 0.85718
      SettlingMin: 94.255
      SettlingMax: 104.63
        Overshoot: 0
       Undershoot: 0
             Peak: 104.63
         PeakTime: 1.6327
~~~

~~~text
>> info_b = stepinfo(out.y.Data,out.y.Time,wref,'SettlingTimeThreshold',0.02)

info_b = 

  struct with fields:

         RiseTime: 0.4528
    TransientTime: 0.85719
     SettlingTime: 0.85719
      SettlingMin: 94.279
      SettlingMax: 104.72
        Overshoot: 0
       Undershoot: 0
             Peak: 104.72
         PeakTime: 4
~~~

~~~text
>> rpm_coroa_final = out.y.Data(end)*60/(2*pi*N)

rpm_coroa_final =

           25
~~~

~~~text
>> Va_max = max(abs(out.u.Data))

Va_max =

       54.105
~~~

![Detalhe do LGR de velocidade com o polo dominante selecionado.](figs/q4b_lgr.png){width=76%}

![Diagrama do PI de velocidade do motor.](figs/q4b_simulink.png){width=94%}

![Scope de velocidade do eixo do motor, em rad/s. A referência está em amarelo e a resposta em azul.](figs/q4b_scope_real_ry.png){width=85%}

![Scope da tensão de armadura, em volts. Tempo em segundos.](figs/q4b_scope_real_u.png){width=85%}

| Indicador | Especificação | Simulink |
|---|---:|---:|
| Velocidade na coroa (rpm) | $25$ | $25$ |
| Erro estacionário analítico | $0$ | $0$ |
| Acomodação a 2% (s) | $\leq 4$ | $0{,}8572$ |
| Subida de 10% a 90% (s) | — | $0{,}4528$ |
| Sobressinal | — | $0\%$ |
| Pico de $\lvert V_a\rvert$ (V) | — | $54{,}11$ |

Os três polos são reais. A resposta é aperiódica na simulação, então não há um par oscilatório para medir $\zeta$.

## c) Controle on/off e ciclo do portão

O comando solicita abertura em $t=0$ e fechamento em $t=30\ \mathrm{s}$. Para abrir, o atuador recebe $+54{,}105\ \mathrm{V}$ até que o relé do sensor de abertura comute. Para fechar, recebe $-54{,}105\ \mathrm{V}$ até a comutação do outro relé. Em cada parada a tensão comandada vai a zero. O integrador de $k\omega_m$ fornece a posição angular e o ganho $a$ fornece a distância percorrida em arco.

~~~text
>> theta_c = no_batente.y.Data;
~~~

~~~text
>> t_c = no_batente.y.Time;
~~~

~~~text
>> extremos_nominais_graus = rad2deg([min(theta_c) max(theta_c)])

extremos_nominais_graus =

     -0.04064       90.041
~~~

~~~text
>> arco_nominal = [min(no_batente.arco_ponta.Data) max(no_batente.arco_ponta.Data)]

arco_nominal =

   -0.0021279       4.7145
~~~

~~~text
>> off = find(abs(diff(no_batente.u.Data)) > Vreg/2)+1;
~~~

~~~text
>> instantes_comutacao_nominal = t_c(off)

instantes_comutacao_nominal =

       24.011
           30
       54.022
~~~

![Modelo do ciclo com os dois relés e registros de posição e tensão.](figs/q4c_simulink.png){width=100%}

![Posições angular e translacional e tensão ao longo do ciclo.](figs/q4c_ciclo.png){width=84%}

![Scope de referência e posição em radianos. Tempo em segundos.](figs/q4c_scope_real_ry.png){width=85%}

![Scope de tensão de armadura durante o ciclo, em volts.](figs/q4c_scope_real_u.png){width=85%}

## d) Ajuste dos sensores de fim de curso

Após $V_a=0$, o estado eletromecânico $x_m=[i,\omega_m]^\mathsf{T}$ decai por $\dot x_m=A_m x_m$. Tomamos a condição anterior ao desligamento em regime. O movimento residual é

$$
\Delta\theta=k\int_0^\infty \omega_m(t)\,dt
=-k[\,0\ \ 1\,]A_m^{-1}x_m(0).
$$

A integração numérica e a expressão analítica dão $\Delta\theta=0{,}00070931\ \mathrm{rad}=0{,}04064^\circ$, ou $2{,}128\ \mathrm{mm}$ no arco da ponta. O sensor de abertura comuta a $89{,}95936^\circ$ e o de fechamento a $0{,}04064^\circ$. A transmissão por sem fim evita que um torque no portão retroacione o motor depois da parada. No mecanismo robô, o elemento móvel é o pneu. O ajuste protege o fim do percurso e os batentes.

~~~text
>> x_reg = -(Am\(Bm_in*Vreg))

x_reg =

       13.963
       104.72
~~~

~~~text
>> tempo_freio = (0:1e-5:0.3)';
~~~

~~~text
>> motor_freio = ss(Am,[0;0],Cm,0);
~~~

~~~text
>> wf = initial(motor_freio,x_reg,tempo_freio);
~~~

~~~text
>> delta_theta = -k*Cm*(Am\x_reg)

delta_theta =

   0.00070931
~~~

~~~text
>> delta_sim = k*trapz(tempo_freio,wf)

delta_sim =

   0.00070931
~~~

~~~text
>> delta_m = a*delta_theta

delta_m =

    0.0021279
~~~

~~~text
>> theta_abre = pi/2-delta_theta

theta_abre =

       1.5701
~~~

~~~text
>> theta_fecha = delta_theta

theta_fecha =

   0.00070931
~~~

~~~text
>> sensores_graus = rad2deg([theta_abre theta_fecha])

sensores_graus =

       89.959      0.04064
~~~

~~~text
>> theta_d = ajustado.y.Data;
~~~

~~~text
>> t_d = ajustado.y.Time;
~~~

~~~text
>> theta_pos_abertura = theta_d(find(t_d<30,1,'last'))

theta_pos_abertura =

       1.5708
~~~

~~~text
>> theta_pos_fechamento = theta_d(end)

theta_pos_fechamento =

  -1.0129e-12
~~~

~~~text
>> erros_terminais_graus = rad2deg([theta_pos_abertura-pi/2 theta_pos_fechamento])

erros_terminais_graus =

  -1.6552e-11  -5.8034e-11
~~~

~~~text
>> arco_ajustado = [min(ajustado.arco_ponta.Data) max(ajustado.arco_ponta.Data)]

arco_ajustado =

  -3.0387e-12       4.7124
~~~

~~~text
>> pico_tensao = max(abs(ajustado.u.Data))

pico_tensao =

       54.105
~~~

![Ampliação do movimento após a comutação nos dois batentes.](figs/q4d_batentes.png){width=84%}

| Configuração | Posição após abrir | Posição após fechar | Arco máximo |
|---|---:|---:|---:|
| Sensores alinhados nos batentes | $90{,}04064^\circ$ | $-0{,}04064^\circ$ | $4{,}7145\ \mathrm{m}$ |
| Sensores antecipados | $90{,}00000^\circ$ | $0{,}00000^\circ$ | $4{,}7124\ \mathrm{m}$ |

O desvio terminal no modelo ajustado é inferior a $6\times10^{-11}$ grau em ambos os sentidos. Esse valor é a precisão numérica da simulação nominal. Como não foram fornecidas tolerâncias dos sensores, variações de aderência ou folgas da transmissão, o deslocamento de 2,128 mm é o ajuste nominal.

# Apêndice — Command Window do MATLAB

As capturas mostram trechos da execução no MATLAB R2024a. As transcrições completas dos comandos e resultados estão nas questões correspondentes.

## Questão 1 — Controle de velocidade do PMSM

![Ganho e polos obtidos com `rlocfind`, ganho integral e erro estacionário ao degrau.](figs/q1_command_window.png){width=16.2cm}

## Questão 2 — Reservatórios abertos com boia

![Faixas de nível em metros e carga máxima no ponto do chuveiro em mca.](figs/q2_command_window.png){width=16.2cm}

# Apêndice — Command Window do MATLAB (continuação)

## Questão 3 — Compensador por LGR

![Ganho e polos do compensador, amortecimento e erro estacionário percentual.](figs/q3_command_window.png){width=16.2cm}

## Questão 4 — Controle de velocidade do portão

![Velocidade final na coroa em rpm, tempo de acomodação em segundos e tensão máxima em volts.](figs/q4_command_window.png){width=16.2cm}
