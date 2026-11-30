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

# Introdução

Este trabalho examina como as escolhas de projeto alteram o comportamento transitório e o erro em regime de quatro sistemas de controle. A primeira questão trata da velocidade de um motor síncrono de ímãs permanentes e do esforço necessário para acelerar a carga. A segunda acompanha o abastecimento de dois reservatórios e investiga em que condições se consegue manter a pressão de serviço no chuveiro. A terceira compara duas formas de controlar a mesma planta de terceira ordem. A quarta relaciona a velocidade do motor de um portão ao deslocamento que ainda ocorre após o acionamento do fim de curso.

Em cada questão, as hipóteses de modelagem estabelecem quais fenômenos entram nas equações e em que condições os resultados podem ser interpretados. O lugar geométrico das raízes orienta a escolha dos polos e dos ganhos. Na realimentação de estados, a posição dos polos também determina a rapidez com que o observador recupera a condição inicial da planta. As simulações no MATLAB e no Simulink confrontam essas previsões com grandezas mensuráveis, como corrente, pressão, tempo de acomodação e posição de parada. Os comandos e suas respostas acompanham as deduções para permitir a reprodução dos ensaios e a verificação das escolhas de projeto.

# Premissas e convenções

Este trabalho apresenta o modelo, o projeto e a avaliação dos controladores do PMSM, dos reservatórios hidráulicos, da planta de terceira ordem e do portão pivotante robô. As grandezas de simulação são expressas em SI. A rede hidráulica também emprega mca para indicar carga de pressão e L/min para facilitar a comparação das vazões.

- A ordem dos quatro integrantes segue a lista da capa. Na expressão das matrículas, a descrição da dezena após o símbolo é lida como identificação de $D_j$. Assim, o denominador é $\sum_{j=i}^n D_j$, e em $J_L$ a soma abrange toda a equipe. Com essa convenção, a parcela da massa do portão é 5,0532 kg e a carga do motor equivale a 14,51 vezes a inércia do rotor. Esses resultados são coerentes com os fatores 80 e 8 usados pelo enunciado e com o par oscilatório da Q3. Na leitura alternativa com produto, a parcela da massa teria mediana de 0,095 kg em 20 000 equipes e, nesta equipe, os parâmetros seriam 0,149795, 0,307890, 0,493474 e 0,103131, com carga de 0,0018724 kg·m² e massa de 40,1008 kg. O bloco elétrico é identificado como $G_1$ pelo diagrama, com $L_q$ no eixo em quadratura.
- Na Q2, interpreta-se $\min(D_1)$ como $\min(D_i)$, o que dá 43 L/min para a bomba de poço. Adota-se o raio da caixa 1 em decímetros e o da caixa 2 em metros. Esses valores dão alturas e capacidades da ordem das dimensões descritas.
- Adota-se $N_1=\ell_1/n+3\min(D_i)$ e arredondam-se $N_1,N_2$ para 78 e 25. A regra de bitola para o cano 2 usa $D_i$ conforme escrito e fornece 3/4 pol.
- As conexões são divididas entre os acréscimos $\text{0,85}R$ e $\text{1,2}R$. Nas 25 conexões do cano 2, a conexão excedente recebe $\text{1,2}R$. As perdas são lineares na vazão. Adota-se $L_h=\text{2,0}\times10^6\ \mathrm{Pa\,s^2/m^3}$ por metro no cano 1 com a bomba.
- O eixo vertical da rede hidráulica tem origem na base da caixa 2, na altura dos pontos de consumo. O cano 1 descarrega no topo da caixa 2. A bomba pressurizadora fica nesse cano e alimenta a caixa 2 hermética. A curva $P_b$ é em mca, com $\omega$ em rad/s e vazão em $\mathrm{m^3/s}$.
- O índice politrópico vale 1,2. Para a caixa hermética alimentada por gravidade, o estado inicial é caixa 2 vazia com ar à pressão atmosférica. O limiar do chuveiro é avaliado com a pressão que resulta da sua abertura.
- Na Q4, os 25 rpm são medidos na coroa. O raio do pneu é 0,075 m. O modelo considera redução ideal e irreversível, rolamento sem deslizamento e pivô vertical. O modelo despreza a inércia do conjunto montado na ponta, o atrito do pivô e o atrito de rolamento.

- **Q1.** O controle orientado a campo mantém $i_d=0$. No modelo do enunciado, o torque é proporcional a $i_q$ e a dinâmica elétrica usa a indutância de eixo em quadratura $L_q$.
- **Unidades.** A unidade de $J_m$ é $\mathrm{kg\,m^2}$ e a de $B_m$ é $\mathrm{N\,m\,s/rad}$ na Q1 e na Q4. Na Q2, a grafia “2,0x⁶” indica o valor $\text{2,0}\times10^6$ da inertância por metro de cano.
- **Pontos de consumo.** A rede da Q2 representa uma torneira e um chuveiro. Cada ponto tem pulsos de 10 min a cada 2 h, com defasagem de 1 h e aberturas em instantes distintos.
- **Q4.** A abertura total adotada é de $90^\circ$. O ensaio parte do portão fechado, com comando de abertura em $t=0$ e fechamento em $t=30\ \mathrm{s}$. Essa sequência permite medir os dois acionamentos dos fins de curso e verificar o retorno à posição inicial.

## Verificação dos parâmetros de matrícula

~~~text
>> format long g
~~~

~~~text
>> mat = [22250362 22251336 22252624 22250359];
~~~

~~~text
>> D = mod(mat,100)

D =

    62    36    24    59
~~~

~~~text
>> C = mod(mat,1000)

C =

   362   336   624   359
~~~

~~~text
>> p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)),1:numel(mat))

p =

          9.28729281767956          11.0840336134454          11.8433734939759          6.08474576271186
~~~

~~~text
>> p1 = p(1); p2 = p(2); p3 = p(3); p4 = p(4);
~~~

~~~text
>> JL = sum(C)/(80*sum(D))

JL =

         0.116091160220994
~~~

~~~text
>> J = 0.008 + JL

J =

         0.124091160220994
~~~

~~~text
>> obtido = [p JL J]

obtido =

          9.28729281767956          11.0840336134454          11.8433734939759          6.08474576271186         0.116091160220994         0.124091160220994
~~~

# Questão 1 — Controle em cascata do motor síncrono de ímãs permanentes

## Enunciado e requisitos da questão

A questão apresenta o diagrama FOC do motor síncrono de ímãs permanentes e os parâmetros do inversor, do motor e da carga.

a) Determinar o ganho de realimentação de corrente $K_c$ para acelerar a malha interna.

b) Projetar $C(s)$ para erro estacionário de velocidade zero ao degrau e amortecimento $\zeta=0{,}707$.

c) Avaliar a compensação na entrada para reduzir o sobressinal causado pelo zero da função de transferência em malha fechada.

d) Avaliar o desempenho do controlador.

Os dados, as figuras e a formulação integral do professor estão no Anexo A (página 2 do original).

## Desenvolvimento

Para acelerar o motor síncrono de ímãs permanentes até 100 rad/s, é preciso produzir torque enquanto o rotor e a carga ganham velocidade. Como a carga está acoplada diretamente ao eixo, ambos giram à mesma velocidade e suas inércias se somam. A inércia total adotada foi de 0,12409 kg·m². No controle orientado a campo, admite-se que a corrente de eixo direto seja mantida em zero. Com essa hipótese, o torque é proporcional à corrente de eixo em quadratura. Primeiro ajusta-se a malha interna de corrente, responsável pela produção de torque. Em seguida, projeta-se o controlador proporcional-integral (PI) de velocidade para obter amortecimento de 0,707 e erro estacionário nulo. O ensaio final avalia quanto a velocidade ultrapassa a referência e quais picos de corrente e tensão acompanham a aceleração.

Os parâmetros do enunciado são $R_s=\text{1,2}\ \Omega$, $L_q=\text{8,4}\ \mathrm{mH}$, $K_b=\text{0,05}\ \mathrm{V\,s/rad}$, $K_T=\text{1,89}\ \mathrm{N\,m/A}$, $B_m=\text{0,02}\ \mathrm{N\,m\,s/rad}$, $J_m=\text{0,008}\ \mathrm{kg\,m^2}$, $K_{in}=13$ e $T_{in}=\text{0,004}\ \mathrm s$. O eixo acopla diretamente o rotor à carga. Assim, $J=J_m+J_L=\text{0,1240911602}\ \mathrm{kg\,m^2}$. Na equação elétrica, a força contraeletromotriz se opõe à tensão aplicada e cresce com a velocidade. Na equação mecânica, a diferença entre o torque eletromagnético e o atrito acelera o conjunto. A inércia total corresponde a cerca de 15,5 vezes a inércia do rotor, o que reduz a aceleração para o mesmo torque. As relações de tensão, corrente e velocidade do diagrama FOC são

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

Multiplicando pelos denominadores e aplicando $W/I_{qs}=K_T/(B_m+sJ)$, obtém-se

$$
\begin{gathered}
D_0(s)=(R_s+sL_q)(B_m+sJ)(1+sT_{in})+K_bK_T(1+sT_{in}),\\
G_{\mathrm{int}}(s)=\frac{W(s)}{I_{qs,r}(s)}
=\frac{K_TK_{in}}{D_0(s)+K_cK_{in}(B_m+sJ)}.
\end{gathered}
$$

Outra construção usa $G_3\operatorname{feedback}(G_1,K_bK_TG_2)$ como o caminho da corrente. Em seguida, fecha-se a realimentação $K_c$ e multiplica-se o resultado por $K_TG_2$. Os dois caminhos deram os mesmos polos e coeficientes de referência e respostas em frequência com diferença máxima inferior a $8\times10^{-13}$ no teste.

~~~text
>> addpath('simulink');
~~~

~~~text
>> Rs = 1.2;
~~~

~~~text
>> Lq = 8.4e-3;
~~~

~~~text
>> Kb = 0.05;
~~~

~~~text
>> KT = 1.89;
~~~

~~~text
>> Bm = 0.02;
~~~

~~~text
>> mat = [22250362 22251336 22252624 22250359];
~~~

~~~text
>> D = mod(mat,100);
~~~

~~~text
>> C = mod(mat,1000);
~~~

~~~text
>> p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)),1:numel(mat));
~~~

~~~text
>> JL = sum(C)/(80*sum(D));
~~~

~~~text
>> J = 0.008 + JL;
~~~

~~~text
>> Kin = 13;
~~~

~~~text
>> Tin = 0.004;
~~~

~~~text
>> s = tf('s');
~~~

~~~text
>> D0 = (Rs+s*Lq)*(Bm+s*J)*(1+s*Tin) + Kb*KT*(1+s*Tin);
~~~

~~~text
>> P0 = KT*Kin / D0;
~~~

~~~text
>> Pkc = Kin*(Bm+s*J)/D0;
~~~

~~~text
>> G1 = 1/(Rs+s*Lq);
~~~

~~~text
>> G2 = 1/(Bm+s*J);
~~~

~~~text
>> G3 = Kin/(1+s*Tin);
~~~

~~~text
>> Lcorr = G3*feedback(G1,Kb*KT*G2);
~~~

~~~text
>> format long g
~~~

~~~text
>> [~,den0] = tfdata(P0,'v')

den0 =

      4.16946298342541e-06       0.00163867531491713         0.149551392265193                    0.1185
~~~

~~~text
>> polos_abertos = sort(pole(P0))

polos_abertos =

                      -250
           -142.2189577934
        -0.799356898742294
~~~

~~~text
>> z_kc = zero(Pkc)

z_kc =

        -0.161171834999221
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

      5.54951617168815e-14
~~~

~~~text
>> erro_rel_lgr = max(abs(freqresp(Lcorr,wteste)./freqresp(Pkc,wteste)-1),[],'all')

erro_rel_lgr =

     0
~~~

## a) Sintonia da malha interna de corrente pelo lugar das raízes

Seleciona-se o ganho que acelera a resposta elétrica sem introduzir oscilação excessiva na corrente.

A equação do LGR é

$$
1+K_c P_c(s)=0,\qquad
P_c(s)=\frac{K_{in}(B_m+sJ)}{D_0(s)}.
$$

Para manter bem amortecidos os polos elétricos, adota-se $\zeta_e=\text{0,9}$ nesse par. Normaliza-se o denominador da malha interna para $s^3+A_2s^2+(B_0+B_cK_c)s+C_0+C_cK_c$. Se o par for $-\sigma_e\pm j\sigma_e\sqrt{1-\zeta_e^2}/\zeta_e$ e o polo mecânico for $-r_e$, a comparação de coeficientes dá

$$
\begin{gathered}
r_e=A_2-2\sigma_e,\\
B_0+B_cK_c=\sigma_e^2/\zeta_e^2+2\sigma_e r_e,\\
C_0+C_cK_c=\sigma_e^2 r_e/\zeta_e^2 .
\end{gathered}
$$

O ponto escolhido no LGR é $-\text{196,19}+j\text{95,019}$, com $K_c=\text{0,030760}$. O polo mecânico fica em $-\text{0,63846}$ e o par elétrico tem taxa de decaimento de $\text{196,19}\ \mathrm{s^{-1}}$. Com o ganho nulo, o polo elétrico mais lento estava em $-\text{142,219}$.
$$
G_{\mathrm{int}}(s)\simeq\frac{\text{24,57}}{\text{4,1695}\times10^{-6}s^3+\text{0,0016387}s^2+\text{0,19917}s+\text{0,12650}}.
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

   4.1695e-06    0.0016387      0.14955       0.1185
~~~

~~~text
>> A2 = d(2)/d(1)

A2 =

       393.02
~~~

~~~text
>> B0 = d(3)/d(1)

B0 =

        35868
~~~

~~~text
>> C0 = d(4)/d(1)

C0 =

        28421
~~~

~~~text
>> Bc = Kin*J/d(1)

Bc =

    3.869e+05
~~~

~~~text
>> Cc = Kin*Bm/d(1)

Cc =

        62358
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

       196.19
~~~

~~~text
>> pd_e = sig_e*(-1+1i*sqrt(1-zeta_e^2)/zeta_e)

pd_e =

      -196.19 +     95.019i
~~~

~~~text
>> fase_e = rad2deg(angle(evalfr(Pkc,pd_e)))

fase_e =

   180
~~~

~~~text
>> [Kc,polos_e] = rlocfind(Pkc,pd_e)

Kc =

      0.03076


polos_e =

      -196.19 +     95.019i
      -196.19 -     95.019i
     -0.63846 +          0i
~~~

~~~text
>> min(abs(polos_e-pd_e))

ans =

   8.6441e-14
~~~

~~~text
>> Gint = KT*Kin/(D0+Kc*Kin*(Bm+s*J));
~~~

~~~text
>> [num_int,den_int] = tfdata(Gint,'v')

num_int =

            0            0            0        24.57


den_int =

   4.1695e-06    0.0016387      0.19917       0.1265
~~~

![Figura 1. Command Window do MATLAB. Ganho de realimentação da corrente e polos da malha interna.](figs/cw_etapa_q1a.png){width=88%}

Na Figura 1, o MATLAB retorna o ganho de 0,03076 e mostra o par elétrico e o polo mecânico.

## b) Sintonia do PI de velocidade

Busca-se rastrear um degrau de velocidade com erro estacionário nulo e amortecimento de 0,707 no par dominante.

A planta interna tem ganho DC finito e não nulo. A ação integral eleva o tipo da malha de velocidade para um e fornece erro estacionário zero ao degrau se a malha for estável. A equação do LGR para a forma do PI é

$$
C_1(s)=K_p\frac{s+z}{s},\quad K_i=K_pz,\qquad
1+K_p\left[\frac{s+z}{s}G_{\mathrm{int}}(s)\right]=0.
$$

Adotou-se $\omega_n=15\ \mathrm{rad/s}$ para a nova inércia. Com $\zeta=\text{0,707}$, a estimativa $4/(\zeta\omega_n)$ é de 0,38 s e a taxa desejada de decaimento é inferior à do par elétrico por um fator de 18. Para $s_d=-\text{10,605}+j\text{10,608}$, define-se $Q=-s_d/G_{\mathrm{int}}(s_d)$. Seguem

$$
K_p=\frac{\operatorname{Im}Q}{\operatorname{Im}s_d},\qquad
K_i=\operatorname{Re}Q-K_p\operatorname{Re}s_d,\qquad z=\frac{K_i}{K_p}.
$$

O LGR fornece $K_p=\text{0,15179}$, $z=\text{9,9759}$ e $K_i=\text{1,5142}$. Os outros polos estão em $-\text{185,90}\pm j\text{71,402}$.

~~~text
>> zeta = 0.707

zeta =

        0.707
~~~

~~~text
>> wn = 15

wn =

    15
~~~

~~~text
>> pd = wn*(-zeta+1i*sqrt(1-zeta^2))

pd =

      -10.605 +     10.608i
~~~

~~~text
>> q = -pd/evalfr(Gint,pd)

q =

    -0.095496 +     1.6102i
~~~

~~~text
>> Kp_alvo = imag(q)/imag(pd)

Kp_alvo =

      0.15179
~~~

~~~text
>> Ki_alvo = real(q)-Kp_alvo*real(pd)

Ki_alvo =

       1.5142
~~~

~~~text
>> z = Ki_alvo/Kp_alvo

z =

       9.9759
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

      0.15179


polos_PI =

       -185.9 +     71.402i
       -185.9 -     71.402i
      -10.605 +     10.608i
      -10.605 -     10.608i
~~~

~~~text
>> min(abs(polos_PI-pd))

ans =

   7.5364e-15
~~~

~~~text
>> Ki = Kp*z

Ki =

       1.5142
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

![Figura 2. Command Window do MATLAB. Ganhos do PI de velocidade e erro estacionário.](figs/cw_etapa_q1b.png){width=88%}

Na Figura 2, os ganhos proporcional e integral são 0,15179 e 1,5142. O erro analítico ao degrau é zero.

~~~text
>> fig=figure('Visible','off','Color','w');
~~~

~~~text
>> rlocus(Pkc)
~~~

~~~text
>> hold on
~~~

~~~text
>> rlocus(Ppi)
~~~

~~~text
>> sgrid([0.9 0.707],[])
~~~

~~~text
>> [rkc,~]=rlocus(Pkc);
~~~

~~~text
>> hkc=plot(real(rkc.'),imag(rkc.'),'b-');
~~~

~~~text
>> [rpi,~]=rlocus(Ppi);
~~~

~~~text
>> hpi=plot(real(rpi.'),imag(rpi.'),'r-');
~~~

~~~text
>> legend([hkc(1) hpi(1)],{'Corrente','Velocidade'},'Location','southwest','AutoUpdate','off')
~~~

~~~text
>> plot(real(pd_e),[imag(pd_e) -imag(pd_e)],'bx','MarkerSize',12,'LineWidth',2)
~~~

~~~text
>> plot(real(pd),[imag(pd) -imag(pd)],'rx','MarkerSize',12,'LineWidth',2)
~~~

~~~text
>> text(real(pd_e)+8,imag(pd_e)+8,sprintf('K_c = %.5g',Kc))
~~~

~~~text
>> text(real(pd)+8,imag(pd)+8,sprintf('K_p = %.5g',Kp))
~~~

~~~text
>> title('Q1 - LGR da corrente e da velocidade')
~~~

~~~text
>> xlabel('Parte real (s^{-1})')
~~~

~~~text
>> ylabel('Parte imaginária (s^{-1})')
~~~

~~~text
>> xlim([-270 40])
~~~

~~~text
>> ylim([-145 145])
~~~

![Figura 3. LGRs da realimentação de corrente e do PI de velocidade, sobrepostos com os pontos selecionados.](figs/q1_lgr.png){width=92%}

Na Figura 3, os pontos marcados correspondem aos ganhos de corrente e de velocidade. A parte real do par elétrico chega a −196,19 s⁻¹, bem à esquerda do par de velocidade em −10,605 ± j10,608 s⁻¹.

## c) Redução do sobressinal com pré-filtro de referência

O objetivo é reduzir o pico da velocidade mantendo a sintonia do PI.

O PI introduz um zero de malha fechada em $-z$. Insere-se $F(s)=z/(s+z)$ antes do somador de referência. Na transferência de referência para velocidade, o polo de $F$ cancela o zero de $T(s)=C_1G_{\mathrm{int}}/(1+C_1G_{\mathrm{int}})$. O pré-filtro tem ganho DC unitário e preserva os polos do controlador em malha fechada. A resposta analítica ao degrau apresenta $\text{23,40}\%$ de sobressinal sem o pré-filtro e $\text{4,30}\%$ com ele.

~~~text
>> F = z/(s+z);
~~~

~~~text
>> TF = minreal(F*T);
~~~

~~~text
>> zero(T)

ans =

      -9.9759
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

         RiseTime: 0.054005
    TransientTime: 0.334
     SettlingTime: 0.334
      SettlingMin: 0.90181
      SettlingMax: 1.234
        Overshoot: 23.403
       Undershoot: 0
             Peak: 1.234
         PeakTime: 0.1521
~~~

~~~text
>> med_com = stepinfo(TF,'SettlingTimeThreshold',0.02)

med_com = 

  struct with fields:

         RiseTime: 0.14384
    TransientTime: 0.40699
     SettlingTime: 0.40699
      SettlingMin: 0.90065
      SettlingMax: 1.043
        Overshoot: 4.3046
       Undershoot: 0
             Peak: 1.043
         PeakTime: 0.30397
~~~

![Figura 4. Command Window do MATLAB. Sobressinal e acomodação analíticos antes e depois do pré-filtro.](figs/cw_etapa_q1c.png){width=88%}

Na Figura 4, o pré-filtro reduz o sobressinal de 23,40% para 4,30% na análise do modelo linear.

## d) Resposta a 100 rad/s e esforço do acionamento

Comparam-se três configurações para distinguir o efeito do pré-filtro do efeito da realimentação de corrente.

Aplica-se um degrau de $100\ \mathrm{rad/s}$. Os ensaios usam o mesmo PI e variam apenas a seleção do pré-filtro ou o ganho de realimentação de corrente. O Scope de controle registra $I_{qs,r}$. Os registros adicionais medem a corrente $I_{qs}$ e a tensão $V_q$.

![Figura 5. Diagrama FOC do Simulink com malhas de corrente e velocidade.](figs/q1_simulink.png){width=100%}

Na Figura 5, a corrente fecha a malha interna e a velocidade fecha a externa. A chave de pré-filtro permite comparar os dois ensaios de 100 rad/s com os mesmos ganhos.

![Figura 6. Scope com referência em amarelo e velocidade em azul, em rad/s. Tempo em segundos.](figs/q1_scope_real_ry.png){width=85%}

A velocidade ultrapassa a referência até 104,31 rad/s (Figura 6). A partir de 0,407 s, permanece dentro da faixa de 2% em torno de 100 rad/s.

![Figura 7. Scope de corrente de referência, em ampères. Tempo em segundos.](figs/q1_scope_real_u.png){width=85%}

Na Figura 7, o comando de corrente atinge 5,696 A na aceleração e diminui à medida que o erro de velocidade se reduz. O pico de corrente efetiva no motor é outra medição, obtida após a dinâmica do inversor e dos enrolamentos.

![Figura 8. Velocidade do motor com e sem pré-filtro e realimentação de corrente.](figs/q1_comparacao.png){width=85%}

Na Figura 8, o maior pico ocorre com o PI sem pré-filtro, quando a velocidade chega a 123,40 rad/s. Com o pré-filtro e a realimentação de corrente, o pico cai para 104,31 rad/s ao custo de uma subida mais lenta.

~~~text
>> mdl = 'q1_pmsm'; load_system(mdl);
~~~

~~~text
>> com = sim(mdl);
~~~

~~~text
>> in = Simulink.SimulationInput(mdl);
~~~

~~~text
>> sem = sim(in.setBlockParameter([mdl '/Ativar prefiltro'],'Value','0'));
~~~

~~~text
>> sem_kc = sim(in.setBlockParameter([mdl '/Realimentacao Kc'],'Gain','0'));
~~~

~~~text
>> sim_com = stepinfo(com.y.Data,com.y.Time,100,'SettlingTimeThreshold',0.02)

sim_com = 

  struct with fields:

         RiseTime: 0.14381
    TransientTime: 0.40699
     SettlingTime: 0.40699
      SettlingMin: 90.086
      SettlingMax: 104.31
        Overshoot: 4.3065
       Undershoot: 3.543e-67
             Peak: 104.31
         PeakTime: 0.30579
~~~

~~~text
>> sim_sem = stepinfo(sem.y.Data,sem.y.Time,100,'SettlingTimeThreshold',0.02)

sim_sem = 

  struct with fields:

         RiseTime: 0.054005
    TransientTime: 0.334
     SettlingTime: 0.334
      SettlingMin: 90.081
      SettlingMax: 123.4
        Overshoot: 23.403
       Undershoot: 0
             Peak: 123.4
         PeakTime: 0.15228
~~~

~~~text
>> sim_sem_kc = stepinfo(sem_kc.y.Data,sem_kc.y.Time,100,'SettlingTimeThreshold',0.02)

sim_sem_kc = 

  struct with fields:

         RiseTime: 0.14208
    TransientTime: 0.23674
     SettlingTime: 0.23674
      SettlingMin: 90.104
      SettlingMax: 100.49
        Overshoot: 0.48899
       Undershoot: 3.5432e-67
             Peak: 100.49
         PeakTime: 0.33346
~~~

~~~text
>> pico_u = [max(abs(com.u.Data)) max(abs(sem.u.Data)) max(abs(sem_kc.u.Data))]

pico_u =

       5.6961       15.823       4.8349
~~~

~~~text
>> pico_iq = [max(abs(com.iq.Data)) max(abs(sem.iq.Data)) max(abs(sem_kc.iq.Data))]

pico_iq =

       45.091          121        50.57
~~~

~~~text
>> pico_vq = [max(abs(com.vq.Data)) max(abs(sem.vq.Data)) max(abs(sem_kc.vq.Data))]

pico_vq =

        56.04       166.83       62.672
~~~

~~~text
>> erro_ao_fim = abs(100-[com.y.Data(end) sem.y.Data(end) sem_kc.y.Data(end)])

erro_ao_fim =

   1.4933e-05   1.2022e-05   1.1581e-09
~~~

![Figura 9. Command Window do MATLAB. Picos de corrente e tensão para as três configurações do PMSM.](figs/cw_etapa_q1d.png){width=88%}

Na Figura 9, as colunas seguem a ordem da Tabela 1. A coluna com realimentação e pré-filtro indica 45,091 A e 56,04 V.

O efeito do pré-filtro pode ser isolado pelas duas primeiras colunas de resultados da Tabela 1, nas quais o ganho de corrente é o mesmo.

A terceira coluna, sem realimentação de corrente, apresenta sobressinal menor (0,49%) e acomodação mais rápida (0,2367 s). Esse resultado não contradiz o projeto. Com $K_c=0$, a planta interna muda: o polo mecânico passa de $-\text{0,638}$ para $-\text{0,799}$ e o ganho estático de $W/I_{qs,r}$ passa de 194,2 para 207,3. Com o mesmo PI, o par dominante vai para $-\text{16,78}\pm j\text{9,98}$, com amortecimento de 0,86, e não de 0,707 como especificado. Além disso, a realimentação de corrente reduz o pico de corrente no motor de 50,57 A para 45,09 A e mantém a dinâmica elétrica bem amortecida ($\zeta_e=\text{0,9}$).

Tabela 1. Desempenho do PMSM no degrau de 100 rad/s.

| Indicador | Especificação | $K_c$ e pré-filtro | $K_c$ sem pré-filtro | Pré-filtro e $K_c=0$ |
|---|---:|---:|---:|---:|
| $\zeta$ do par | $\text{0,707}$ | $\text{0,707}$ | $\text{0,707}$ | — |
| Erro estacionário analítico | $0$ | $0$ | $0$ | $0$ |
| Sobressinal | Reduzir com pré-filtro | $\text{4,31}\%$ | $\text{23,40}\%$ | $\text{0,49}\%$ |
| Acomodação a 2% (s) | — | $\text{0,4070}$ | $\text{0,3340}$ | $\text{0,2367}$ |
| Subida de 10% a 90% (s) | — | $\text{0,1438}$ | $\text{0,0540}$ | $\text{0,1421}$ |
| Pico de $\lvert I_{qs,r}\rvert$ (A) | — | $\text{5,696}$ | $\text{15,823}$ | $\text{4,835}$ |
| Pico de $\lvert I_{qs}\rvert$ (A) | — | $\text{45,091}$ | $\text{121,000}$ | $\text{50,570}$ |
| Pico de $\lvert V_q\rvert$ (V) | — | $\text{56,040}$ | $\text{166,830}$ | $\text{62,672}$ |

O pré-filtro reduz o sobressinal e o pico de corrente do motor de 121,00 para 45,09 A. A acomodação permanece abaixo de meio segundo no ensaio com o pré-filtro e a realimentação de corrente.

## Conclusão da questão 1

O controlador de velocidade atingiu o amortecimento de 0,707 especificado para o par de polos dominante e apresentou erro estacionário nulo no modelo analítico. Ainda assim, com o PI sozinho na malha de velocidade, o motor atingiu 123,40 rad/s para uma referência de 100 rad/s. Esse resultado motivou o uso do pré-filtro. O PI introduz um zero na função de transferência entre a referência e a velocidade. Ao compensar esse zero na entrada, pôde-se suavizar a aceleração mantendo os ganhos já projetados para as duas malhas.

No Simulink, o pré-filtro reduziu o pico de velocidade para 104,31 rad/s e o sobressinal de 23,40% para 4,31%. O pico de corrente caiu de 121,00 para 45,09 A, e o de tensão, de 166,83 para 56,04 V. O tempo para a velocidade entrar e permanecer na faixa de 2% passou de 0,334 para 0,407 s. Para avaliar a aplicação em bancada, seria preciso comparar os picos de 45,09 A e 56,04 V com os limites do motor e do inversor e repetir o ensaio incluindo a saturação do acionamento.

# Questão 2 — Abastecimento, pressão de serviço e proteção da bomba

## Enunciado e requisitos da questão

A questão fornece a geometria de dois reservatórios, os dados da bomba, das tubulações, das conexões e dos pontos de consumo.

a) Modelar em espaço de estados não linear as duas caixas abertas. Simular o desligamento da boia acima de 90% e a religação abaixo de 25%. Limitar os níveis para evitar extravasamento e proteger a bomba contra falta d’água. Aplicar trens de pulsos à torneira e ao chuveiro e apresentar níveis e vazões. O chuveiro exige pressão mínima de 3,5 mca.

b) Repetir a modelagem e a simulação de consumo com a caixa 2 hermética, considerando a compressão e a expansão politrópicas do ar, com índice 1,2.

c) Acrescentar uma bomba pressurizadora com inversor e projetar um PI de pressão e outro de velocidade para uma referência de 12 mca no chuveiro. Considerar as dinâmicas mecânica e hidráulica da bomba.

d) Avaliar e comparar o desempenho das três configurações.

Os dados, as figuras e a formulação integral do professor estão no Anexo A (páginas 3 e 4 do original).

## Desenvolvimento

O projeto deve abastecer dois reservatórios e atender à demanda de um chuveiro, respeitando os limiares da boia e a disponibilidade de água na entrada da bomba. Para identificar qual restrição determina o desempenho, compara-se a mesma sequência de consumo em três configurações. A primeira usa gravidade com caixas abertas. A segunda isola o efeito da compressão do ar na caixa de jusante. A terceira acrescenta pressão por meio de uma bomba e permite avaliar a diferença entre atingir 12 mca em um ensaio local e sustentar o fornecimento ao longo de um dia.

O modelo usa tempo em segundos, vazões em $\mathrm{m^3/s}$ e cargas hidráulicas em metros de coluna d'água (mca). Com $\rho=1000\ \mathrm{kg/m^3}$ e $g=\text{9,81}\ \mathrm{m/s^2}$, a pressão SI em pascal é $p=\rho gH$. Cada valor de resistência em $\mathrm{mca/(m^3/min)}$ é multiplicado por 60 para uso com vazão em $\mathrm{m^3/s}$. A base da caixa 2 e os pontos de consumo estão no nível de referência. A saída da caixa 1 está em $h_1=\text{3,8}\ \mathrm m$ e o cano 1 descarrega no topo da caixa 2 em $H_2=\text{4,048}\ \mathrm m$.

As dimensões da Tabela 2 determinam a conversão entre volume acumulado e altura, e as resistências determinam a vazão para uma dada diferença de carga.

Tabela 2. Geometria dos reservatórios e resistência dos canos.

| Grandeza | Caixa 1 ou cano 1 | Caixa 2 ou cano 2 |
|---|---:|---:|
| Raio do reservatório (m) | $\text{0,4525}$ | $\text{0,0905}$ |
| Área transversal ($\mathrm{m^2}$) | $\text{0,643261}$ | $\text{0,025730}$ |
| Altura útil (m) | $\text{1,55458}$ | $\text{4,048}$ |
| Bitola do cano | $1\,\tfrac14$ pol. | $\tfrac34$ pol. |
| Comprimento (m) | $\text{25,55}$ | $\text{5,7333}$ |
| Conexões $\text{0,85}R$ e $\text{1,2}R$ | $39+39=78$ | $12+13=25$ |
| Resistência total ($\mathrm{s/m^2}$) | $474750$ | $94600$ |

As áreas valem $\pi R_i^2$. A caixa 1 armazena $1\,\mathrm{m^3}$, logo sua altura útil é $1\,\mathrm{m^3}/A_1$. A bomba de poço fornece $Q_b=43\ \mathrm{L/min}=\text{7,1667}\times10^{-4}\ \mathrm{m^3/s}$. As resistências dos pontos de consumo são $R_t=16500\ \mathrm{s/m^2}$ e $R_c=10800\ \mathrm{s/m^2}$.

## a) Alimentação por gravidade com caixas abertas e controle por boia

Verifica-se se a alimentação por gravidade fornece carga suficiente para acionar o chuveiro e se a boia respeita os dois limiares.

A conservação de volume dá

$$
A_1\dot x_1=Q_b u_b-q_{12},\qquad
A_2\dot x_2=q_{12}-q_t-q_c .
$$

A carga disponível na descarga do cano 1 é $h_1+x_1-H_2$. Assim,

$$
q_{12}=\frac{\max(0,h_1+x_1-H_2)}{R_{1h}}
$$

enquanto $x_2<H_2$. No limite superior da caixa 2, a entrada cessa. A caixa 1 por gravidade começa a abastecer a caixa 2 quando $x_1>\text{0,248}\ \mathrm m$. Os integradores dos níveis têm limites inferiores iguais a zero. A boia liga abaixo de $\text{0,25}H_1$ e desliga acima de $\text{0,90}H_1$.

O cano 2 alimenta o nó de consumo. A queda sobre o cano 2 é $R_{2h}(q_t+q_c)$ e a carga na base da caixa 2 aberta vale $H=x_2$. O balanço resulta em

$$
H-P=R_{2h}(q_t+q_c),\qquad
q_t=u_t\frac{P}{R_t},\qquad q_c=u_{c,\mathrm{ef}}\frac{P}{R_c}.
$$

Substituindo, obtém-se

$$
P=\frac{H}{1+R_{2h}\left(u_t/R_t+u_{c,\mathrm{ef}}/R_c\right)} .
$$

Quando há comando para o chuveiro, calcula-se primeiro a pressão de teste $P_{\mathrm{teste}}$ com o chuveiro aberto. Se ela for inferior a 3,5 mca, adota-se $u_{c,\mathrm{ef}}=0$ e recalcula-se o nó. Assim se evita aplicar o limiar sobre uma pressão correspondente ao próprio chuveiro fechado.

A simulação usa 24 h. A torneira abre por 10 min a cada 2 h. O chuveiro tem a mesma duração e período, com primeiro acionamento em 1 h. As condições iniciais são $x_1(0)=\text{0,2}H_1$ e $x_2(0)=H_2$. Primeiro verifica-se a referência de 24 h com o chuveiro sem comando.

~~~text
>> addpath('simulink');
~~~

~~~text
>> rho = 1000;
~~~

~~~text
>> g = 9.81;
~~~

~~~text
>> pa = 101325/(rho*g);
~~~

~~~text
>> npol = 1.2;
~~~

~~~text
>> A1 = pi*(0.4525)^2;
~~~

~~~text
>> A2 = pi*(0.0905)^2;
~~~

~~~text
>> H1 = 1/A1;
~~~

~~~text
>> H2 = 4.048;
~~~

~~~text
>> h1 = 3.8;
~~~

~~~text
>> Qb = 43/60000;
~~~

~~~text
>> R1h = 474750;
~~~

~~~text
>> R2h = 94600;
~~~

~~~text
>> Rt = 16500;
~~~

~~~text
>> Rc = 10800;
~~~

~~~text
>> Pg = @(x2) pa*((H2./(H2-x2)).^npol-1);
~~~

~~~text
>> Pn = @(H,ut,uc) H./(1+R2h*(ut/Rt+uc/Rc));
~~~

~~~text
>> Lh = 2e6*25.55/(rho*g);
~~~

~~~text
>> Jb = 0.008;
~~~

~~~text
>> Bb = 0.0012;
~~~

~~~text
>> Kt = 0.25;
~~~

~~~text
>> eta = 0.72;
~~~

~~~text
>> a0 = 0.8;
~~~

~~~text
>> a2 = 1e9;
~~~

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
>> mdl = 'q2a_boia'; load_system(mdl);
~~~

~~~text
>> in = Simulink.SimulationInput(mdl);
~~~

~~~text
>> ref = sim(in.setBlockParameter([mdl '/Comando chuveiro'],'Amplitude','0'));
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
>> saida_aberta = sim(mdl); out = saida_aberta;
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

![Figura 10. Command Window do MATLAB. Níveis e pressão de teste para os reservatórios abertos.](figs/cw_etapa_q2a.png){width=88%}

Na Figura 10, a pressão de teste máxima de 0,40037 mca fica abaixo dos 3,5 mca exigidos pelo chuveiro.

![Figura 11. Modelo Simulink das caixas abertas com boia e trens de pulsos.](figs/q2a_simulink.png){width=100%}

A boia mede o nível do primeiro reservatório e comanda a bomba de poço (Figura 11). A torneira e o chuveiro retiram água do segundo reservatório em horários alternados.

![Figura 12. Balanço de vazões e nível da caixa 1 (Q2A).](figs/q2a_caixa_1.png){width=98%}

Na Figura 12, o bloco integrador acumula a diferença entre o abastecimento do poço e a descarga no cano 1. A área de 0,643261 m² converte essa diferença em taxa de variação do nível.

![Figura 13. Balanço de vazões e nível da caixa 2 (Q2A).](figs/q2a_caixa_2.png){width=98%}

Na Figura 13, a caixa 2 recebe a vazão do cano 1 e perde as vazões dos pontos em uso. Sua área de 0,025730 m² faz o mesmo volume retirado produzir uma queda de nível maior que na caixa 1.

![Figura 14. Cálculo da pressão no nó e repartição da vazão entre torneira e chuveiro (Q2A).](figs/q2a_rede_hidraulica.png){width=98%}

A abertura da torneira altera a resistência equivalente da rede (Figura 14). O chuveiro só contribui para a vazão total quando a pressão calculada sob demanda alcança 3,5 mca.

![Figura 15. Carga disponível, retenção e vazão do cano 1 (Q2A).](figs/q2a_rede_hidraulica_cano_1.png){width=98%}

Na Figura 15, a retenção impede fluxo reverso quando a carga disponível se anula. O segundo bloqueio impede o enchimento da caixa aberta quando o nível já chegou ao topo.

![Figura 16. Níveis, vazões e pressão de teste do chuveiro para as caixas abertas.](figs/q2a_niveis_vazoes.png){width=95%}

Na Figura 16, a retirada pela torneira aparece como quedas sucessivas no nível da caixa 2. A pressão disponível permanece abaixo de 3,5 mca e a vazão efetiva do chuveiro fica em zero.

![Figura 17. Scope do nível da caixa 1 e limiar superior da boia, em metros. Janela de 2.000 s.](figs/q2a_scope_real_ry.png){width=85%}

A curva de nível parte de 20% da altura útil e alcança o limiar de 90% aos 978,491 s (Figura 17). A seguir, a drenagem por gravidade é lenta na escala de 2.000 s.

![Figura 18. Scope da vazão injetada pela bomba do poço, em m³/s. Janela de 2.000 s.](figs/q2a_scope_real_u.png){width=85%}

Na Figura 18, a vazão do poço forma um patamar de 43 L/min enquanto a boia solicita abastecimento. A queda para zero identifica o instante de desligamento.

### Conferência independente de 24 h

Durante o ensaio de referência, a descarga do cano 1 é positiva e o nível da caixa 2 fica abaixo de $H_2$ após a abertura inicial da torneira. Entre duas transições de comando, expressa-se o balanço como uma equação linear para $[x_1,\ x_2,\ 1]^\mathsf{T}$. Propaga-se esse vetor pela exponencial da matriz em cada intervalo, com comutação da boia calculada em $\text{978,49}\ \mathrm{s}$. A próxima religação calculada da boia ocorre fora da janela de 24 h.

A solução por intervalos da Tabela 3 permite verificar o integrador numérico por um caminho independente.

Tabela 3. Conferência dos níveis ao fim do primeiro dia.

| Indicador | Simulink | Solução por intervalos |
|---|---:|---:|
| Nível final da caixa 1 (m) | $\text{1,118247}$ | $\text{1,118247}$ |
| Nível mínimo da caixa 2 (m) | $\text{2,551304}$ | $\text{2,551313}$ |

A diferença entre a simulação e a solução por intervalos é inferior a $10^{-5}\ \mathrm m$ nos dois indicadores. A avaliação utiliza esses níveis, calculados com os parâmetros e as equações da rede original. Mesmo com a caixa 2 cheia, o chuveiro aberto só receberia $\text{0,4148}\ \mathrm{mca}$, abaixo dos $\text{3,5}\ \mathrm{mca}$ necessários.

A solução por intervalos e seus comandos completos estão no Apêndice B, em Verificações numéricas.

## b) Efeito da compressão do ar na caixa hermética

Avalia-se como a compressão do ar altera o enchimento e a pressão disponível, mantendo os mesmos pulsos de consumo.

O volume de ar é $V_a=A_2(H_2-x_2)$. A caixa 2 começa vazia com $p_a=p_{\mathrm{atm}}$. Pela lei politrópica,

$$
p_{a,\mathrm{abs}}\,[A_2(H_2-x_2)]^{\text{1,2}}
 =p_{\mathrm{atm}}\,(A_2H_2)^{\text{1,2}}.
$$

Dividindo por $\rho g$ e subtraindo a pressão atmosférica, expressa-se a carga manométrica do ar

$$
P_g(x_2)=\frac{p_{\mathrm{atm}}}{\rho g}
 \left[\left(\frac{H_2}{H_2-x_2}\right)^{\text{1,2}}-1\right].
$$

A pressão do ar atua contra a descarga do cano 1 e soma-se à coluna na caixa 2. As equações de balanço das duas caixas são as do item a), com

$$
q_{12}=\frac{\max(0,h_1+x_1-H_2-P_g)}{R_{1h}},\qquad H=x_2+P_g .
$$

Sem consumo, a primeira condição de equilíbrio positivo da caixa 2 é $P_g=h_1+x_1-H_2$. Inverter a expressão politrópica dá $x_2=H_2[1-(1+P_g/(p_{\mathrm{atm}}/\rho g))^{-1/\text{1,2}}]$. Os níveis obtidos com essa expressão coincidem com os obtidos com o zero da equação de pressão no MATLAB.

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
>> mdl = 'q2b_fechada'; saida_fechada = sim(mdl); out = saida_fechada;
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

      0.13709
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

![Figura 19. Command Window do MATLAB. Nível e pressão na caixa hermética durante o ensaio diário.](figs/cw_etapa_q2b.png){width=88%}

Na Figura 19, a faixa de nível e a pressão de ar permitem verificar o efeito da vedação.

![Figura 20. Modelo de caixas por gravidade com a pressão do ar na caixa 2.](figs/q2b_simulink.png){width=100%}

Na Figura 20, o fechamento da caixa 2 acrescenta a compressão do ar à rede hidráulica. O comando da boia continua dependente do nível da caixa 1, o que permite comparar o efeito da vedação.

![Figura 21. Balanço de vazões e nível da caixa 1 (Q2B).](figs/q2b_caixa_1.png){width=98%}

O balanço da caixa 1 conserva as duas vazões do caso aberto (Figura 21). A pressão do ar afeta esse nível indiretamente ao restringir a descarga no cano 1.

![Figura 22. Balanço de vazões e nível da caixa 2 (Q2B).](figs/q2b_caixa_2.png){width=98%}

Na Figura 22, a caixa hermética inicia vazia, com ar à pressão atmosférica. Conforme a água entra, o volume de ar diminui e sua pressão aumenta.

![Figura 23. Cálculo da pressão no nó e repartição da vazão entre torneira e chuveiro (Q2B).](figs/q2b_rede_hidraulica.png){width=98%}

Na Figura 23, a carga na base combina a coluna de água com a sobrepressão do ar. Mesmo assim, a pressão máxima de teste no chuveiro chega a apenas 0,13709 mca.

![Figura 24. Carga disponível, retenção e vazão do cano 1 (Q2B).](figs/q2b_rede_hidraulica_cano_1.png){width=98%}

A sobrepressão do ar é subtraída da carga que move a água pelo cano 1 (Figura 24). A vazão se anula quando a pressão a jusante equilibra a carga disponível.

![Figura 25. Níveis, vazões e pressão de teste para a caixa 2 hermética sob a mesma carga.](figs/q2b_niveis_vazoes.png){width=95%}

Na Figura 25, a caixa 2 chega a 0,3084 m durante o primeiro dia. O nível oscila a cada consumo da torneira, enquanto o ar comprimido limita a reposição.

![Figura 26. Scope do nível da caixa 1 e limiar superior da boia, em metros. Janela de 2.000 s.](figs/q2b_scope_real_ry.png){width=85%}

Na Figura 26, o primeiro desligamento ocorre em 978,370 s. A proximidade com os 978,491 s do caso aberto decorre do predomínio da vazão do poço no enchimento inicial.

![Figura 27. Scope da vazão injetada pela bomba do poço, em m³/s. Janela de 2.000 s.](figs/q2b_scope_real_u.png){width=85%}

O patamar inicial corresponde aos mesmos 43 L/min da configuração aberta (Figura 27). A descida para zero confirma que o relé interrompe o abastecimento quando a caixa 1 chega a 90%.

Com os mesmos pulsos da Q2a, a caixa 2 partiu vazia e atingiu $\text{0,3084}\ \mathrm m$. A pressão máxima de teste foi $\text{0,13709}\ \mathrm{mca}$. A compressão do ar limita o enchimento por gravidade, de modo que a vazão de pico na torneira caiu de $\text{2,186}$ para $\text{0,723}\ \mathrm{L/min}$. O chuveiro permaneceu sem vazão nos dois casos.

### Ciclos de desligamento e religação da boia

No início dos ensaios, a bomba de poço enche a caixa 1 até o limiar de 90% (1,39912 m). Na caixa aberta, a vazão no cano 1 varia de 0,0178 a 0,1455 L/min entre os limiares de 25% e 90%. A esta vazão, a diferença de volume de 650 L leva dias para ser drenada. Na caixa hermética, o ar comprimido opõe-se à entrada de água e prolonga o intervalo de drenagem.

A Tabela 4 usa como origem de tempo o início do ensaio, inclusive para a religação após vários dias.

Tabela 4. Tempos de comutação da boia.

| Configuração | Desligamento a 90% (s) | Religação prevista (s) | Religação simulada (s) | Religação simulada (dias) |
|---|---:|---:|---:|---:|
| Caixas abertas | 978,491 | 642.981,649 | 642.981,650 | 7,442 |
| Caixa 2 hermética | 978,370 | 2.243.756,213 | 2.243.737,953 | 25,969 |

Na configuração aberta, a religação simulada ocorreu a 0,388645 m e ficou a 0,001 s da solução analítica. Na configuração hermética, integrou-se o balanço em cada trecho do comando da torneira para prever a passagem pelo limiar de 25%. O Simulink obteve a religação 18,26 s antes dessa estimativa.

~~~text
>> format long g
~~~

~~~text
>> limiares = [0.25 0.90]*H1

limiares =

         0.388644896289845          1.39912162664344
~~~

~~~text
>> mdl = 'q2a_boia';
~~~

~~~text
>> zoom = sim(mdl,'StopTime','2000');
~~~

~~~text
>> t_zoom = zoom.u.Time;
~~~

~~~text
>> boia_zoom = zoom.u.Data>0;
~~~

~~~text
>> desliga_zoom_s = t_zoom(find(diff(boia_zoom)<0,1)+1)

desliga_zoom_s =

          978.490752388456
~~~

~~~text
>> ciclo = sim(mdl,'StopTime','691200');
~~~

~~~text
>> t_boia = ciclo.u.Time;
~~~

~~~text
>> boia = ciclo.u.Data>0;
~~~

~~~text
>> t_desliga_s = t_boia(find(diff(boia)<0,1)+1)

t_desliga_s =

          978.490752388456
~~~

~~~text
>> t_religa_s = t_boia(find(diff(boia)>0,1)+1)

t_religa_s =

          642981.650057312
~~~

~~~text
>> lambda = 1/(A1*R1h); hzero = H2-h1;
~~~

~~~text
>> t_abastecimento_s = -log((Qb*R1h-0.90*H1+hzero)/(Qb*R1h-0.20*H1+hzero))/lambda;
~~~

~~~text
>> t_liga_seguinte = t_abastecimento_s-log((0.25*H1-hzero)/(0.9*H1-hzero))/lambda

t_liga_seguinte =

          642981.649263412
~~~

~~~text
>> diferenca_percentual = 100*(t_religa_s-t_liga_seguinte)/t_liga_seguinte

diferenca_percentual =

      1.23471658775075e-07
~~~

~~~text
>> nivel_nas_comutacoes = ciclo.y.Data([find(diff(boia)<0,1) find(diff(boia)>0,1)]+1)

nivel_nas_comutacoes =

          1.39912162664344
         0.388644896289844
~~~

![Figura 28. Command Window do MATLAB. Tempos de desligamento e religação nas caixas abertas.](figs/cw_etapa_q2a_boia.png){width=88%}

Na Figura 28, o instante de religação simulado é comparado com a previsão analítica no mesmo painel.

![Figura 29. Níveis e comando da boia nos primeiros 2.000 s com caixas abertas.](figs/q2a_boia_zoom.png){width=94%}

Na Figura 29, o corte na vazão coincide com a chegada da caixa 1 ao limiar superior. Nesse intervalo, a primeira abertura da torneira também produz uma queda visível no nível da caixa 2.

![Figura 30. Oito dias com caixas abertas, do primeiro desligamento à religação em 7,442 dias.](figs/q2a_boia_ciclo.png){width=94%}

Na Figura 30, a inclinação do nível da caixa 1 diminui à medida que cai a carga disponível para drenar o reservatório. A passagem por 25% no dia 7,442 aciona o poço e inicia novo enchimento.

Os comandos de previsão da religação da caixa hermética estão no Apêndice B. O resultado calculado foi 25,969 dias.

![Figura 31. Command Window do MATLAB. Previsão e simulação da religação com caixa hermética.](figs/cw_etapa_q2b_boia.png){width=88%}

Na Figura 31, o ensaio simulado confirma a religação em aproximadamente 25,97 dias.

![Figura 32. Níveis e comando da boia nos primeiros 2.000 s com a caixa 2 hermética.](figs/q2b_boia_zoom.png){width=94%}

A caixa 2 começa a acumular água enquanto a boia ainda está ligada (Figura 32). A curva de comando muda uma única vez no zoom, aos 978,370 s.

![Figura 33. Ciclo da boia com caixa 2 hermética, incluindo a religação em 25,969 dias.](figs/q2b_boia_ciclo.png){width=94%}

Na Figura 33, a menor descarga pelo cano 1 prolonga a drenagem até o dia 25,969. O pulso final da boia coincide com a recuperação do nível na caixa 1.

## c) Pressurização com PIs em cascata e proteção por nível

Projeta-se a cascata de pressão e velocidade para 12 mca e verifica-se a disponibilidade de água na entrada da bomba.

A bomba pressurizadora atua no cano 1. A entrada $i$ é a corrente equivalente fornecida pelo inversor ideal. A vazão $q=q_{12}$ e a velocidade $\omega$ passam a ser estados, além dos níveis. A pressão da bomba em mca vale $H_b=a_0\omega^2-a_2q^2$ e a potência hidráulica é $\rho g H_b q$. Divide-se essa potência por $\eta\omega$ para obter o torque resistivo. O modelo é

$$
\begin{gathered}
\dot x_1=(Q_bu_b-q)/A_1,\\
\dot x_2=(q-q_t-q_c)/A_2,\\
L_t\dot q=h_1+x_1-H_2+H_b-P_g-R_{1h}q,\\
J\dot\omega=K_t i-B\omega-T_h,\qquad
T_h=\frac{\rho g H_b q}{\eta\max(\omega,\omega_{\min})}.
\end{gathered}
$$

A inertância total em unidades de carga é $L_t=\text{2,0}\times10^6\ell_1/(\rho g)=\text{5208,97}\ \mathrm{s^2/m^2}$. Adota-se $\omega_{\min}=\text{0,1}\ \mathrm{rad/s}$ como proteção numérica na divisão. O limite inferior de $q$ representa a válvula de retenção.

### Ponto de operação e linearização

Com o chuveiro aberto, a torneira fechada e $P^*=12\ \mathrm{mca}$, a vazão necessária é $q^*=P^*/R_c=\text{66,67}\ \mathrm{L/min}$. A carga na base é $H^*=P^*(1+R_{2h}/R_c)=\text{117,111}\ \mathrm{mca}$. Determina-se $x_2^*$ da equação $x_2^*+P_g(x_2^*)=H^*$. Com $x_1^*=\text{0,5}H_1$, a equação do cano fornece $H_b^*$. A curva da bomba fornece $\omega^*$ e o balanço de torque fornece $i^*$.

Na Tabela 5, a pressão requerida no ponto de consumo corresponde a um esforço muito maior no eixo da bomba devido às perdas no trajeto.

Tabela 5. Ponto de operação da bomba com o chuveiro aberto.

| Grandeza | Ponto de operação |
|---|---:|
| Nível da caixa 2 (m) | $\text{3,53744}$ |
| Carga manométrica do ar (mca) | $\text{113,57367}$ |
| Carga da bomba (mca) | $\text{640,54438}$ |
| Velocidade (rad/s) | $\text{48,41374}$ |
| Torque hidráulico (N·m) | $\text{200,297}$ |
| Corrente (A) | $\text{801,421}$ |

O ponto é de equilíbrio da dinâmica rápida $(x_2,q,\omega)$ com $x_1$ congelado. Como $q^*>Q_b$, a caixa 1 descarrega sob demanda contínua, mesmo com a bomba de poço ligada. Por isso, o ensaio não linear mantém $x_1$ como estado e usa uma janela finita para o degrau e consumo intermitente no ensaio de 24 h.

Na condição de projeto, $q_c=(x_2+P_g)/(R_{2h}+R_c)$. Com $D_g=P_g'(x_2^*)=\text{1,2}(p_{\mathrm{atm}}/\rho g+P_g^*)/(H_2-x_2^*)$, $T_q=\partial T_h/\partial q$ e $T_\omega=\partial T_h/\partial\omega$, a linearização em torno do ponto é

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

Seleciona-se $s_{d,\omega}=-15\ \mathrm{s^{-1}}$ no eixo real. Essa taxa é muito mais rápida que a escala escolhida para a pressão. O modo hidráulico mais lento permanece acoplado e é incluído também no projeto da malha externa.

Fechada a malha de velocidade, substitui-se $\delta i=C_W(\delta\omega_r-G_{\omega i}\delta i)$ na expressão $\delta P=G_{Pi}\delta i$. A planta externa e a equação de seu LGR são

$$
G_{P\omega_r}(s)=\frac{C_W(s)G_{Pi}(s)}{1+C_W(s)G_{\omega i}(s)},\qquad
1+K_{p,P}\left[\frac{s+z_P}{s}G_{P\omega_r}(s)\right]=0.
$$

Para o par de pressão, adotam-se $\zeta_P=\text{0,85}$ e $\omega_{n,P}=\text{0,22}\ \mathrm{rad/s}$. No ponto $s_{d,P}$, calcula-se $Q=-s_{d,P}/G_{P\omega_r}(s_{d,P})$. Igualando $K_{p,P}s_{d,P}+K_{i,P}=Q$, obtém-se $K_{p,P}=\operatorname{Im}(Q)/\operatorname{Im}(s_{d,P})$ e $z_P=[\operatorname{Re}(Q)-K_{p,P}\operatorname{Re}(s_{d,P})]/K_{p,P}$. O LGR confirma a fase, o ganho e os polos selecionados. O integrador da malha externa garante ganho DC unitário no modelo local estável.

~~~text
>> fig=figure('Visible','off','Color','w','Position',[50 50 980 430]);
~~~

~~~text
>> subplot(1,2,1)
~~~

~~~text
>> rlocus(Pw)
~~~

~~~text
>> hold on
~~~

~~~text
>> rlocus(Pp)
~~~

~~~text
>> sgrid([0.85 0.9],[])
~~~

~~~text
>> [rw,~]=rlocus(Pw);
~~~

~~~text
>> hw=plot(real(rw.'),imag(rw.'),'b-');
~~~

~~~text
>> [rp,~]=rlocus(Pp);
~~~

~~~text
>> hp=plot(real(rp.'),imag(rp.'),'r-');
~~~

~~~text
>> legend([hw(1) hp(1)],{'Velocidade','Pressão'},'Location','southwest','AutoUpdate','off')
~~~

~~~text
>> plot(sdw,0,'bx','MarkerSize',12,'LineWidth',2)
~~~

~~~text
>> text(sdw-10,4,sprintf('K_{p,w} = %.4g',Kpw))
~~~

~~~text
>> title('LGRs sobrepostos')
~~~

~~~text
>> xlabel('Parte real (s^{-1})')
~~~

~~~text
>> ylabel('Parte imaginária (s^{-1})')
~~~

~~~text
>> xlim([-40 4])
~~~

~~~text
>> ylim([-13 13])
~~~

~~~text
>> subplot(1,2,2)
~~~

~~~text
>> rlocus(Pw)
~~~

~~~text
>> hold on
~~~

~~~text
>> rlocus(Pp)
~~~

~~~text
>> sgrid(0.85,[])
~~~

~~~text
>> plot(real(rw.'),imag(rw.'),'b-')
~~~

~~~text
>> plot(real(rp.'),imag(rp.'),'r-')
~~~

~~~text
>> plot(real(sdp),[imag(sdp) -imag(sdp)],'rx','MarkerSize',11,'LineWidth',2)
~~~

~~~text
>> text(real(sdp)-0.30,imag(sdp)+0.06,sprintf('K_{p,p} = %.4g',Kpp))
~~~

~~~text
>> title('Detalhe do polo de pressão')
~~~

~~~text
>> xlabel('Parte real (s^{-1})')
~~~

~~~text
>> ylabel('Parte imaginária (s^{-1})')
~~~

~~~text
>> xlim([-0.62 0.06])
~~~

~~~text
>> ylim([-0.33 0.33])
~~~

![Figura 34. LGRs de velocidade e pressão sobrepostos e detalhe da seleção do polo de pressão.](figs/q2c_lgr.png){width=100%}

Na Figura 34, o polo da malha de velocidade foi escolhido em −15 s⁻¹. A ampliação à direita permite distinguir o par da pressão em −0,187 ± j0,11589 s⁻¹ e verificar a separação entre as escalas de tempo.

### Realização não linear

Na cascata, a velocidade de referência e a corrente incluem as polarizações do ponto de operação. O modelo limita a referência de rotação a $0\le\omega_r\le\text{58,096}\ \mathrm{rad/s}$ e a corrente a $0\le i\le\text{961,7}\ \mathrm A$, equivalentes a 120% dos valores do ponto de operação. Em cada PI, realimenta-se a diferença entre a saída limitada e a saída calculada para evitar o acúmulo do integrador durante a saturação. A malha externa usa a carga da caixa 2 dividida por $1+R_{2h}/R_c$. Essa grandeza coincide com a pressão efetiva quando só o chuveiro está aberto. Fora desse período, ela indica a pressão disponível para a próxima abertura. A pressão real do nó e as vazões usam a configuração instantânea das válvulas.

A proteção monitora o nível da caixa 1. Abaixo de 10% da altura útil (0,15546 m), o relé zera a referência de rotação, a corrente e as derivadas dos dois integradores. Os estados integrais ficam retidos até o nível ultrapassar 25% (0,38865 m). A separação entre os limiares permite que a bomba de poço reponha o volume antes da partida seguinte.

Primeiro aplica-se um degrau de $\text{11,5}$ para $12\ \mathrm{mca}$ com o chuveiro aberto. Depois aplicam-se os mesmos trens de pulsos da Q2a por 24 h com a caixa pressurizada no início.

O log a seguir conserva a linha de base sem os limites superiores para comparação. O ensaio local de 11,5 a 12 mca foi mantido; a revisão F1 altera o ciclo de 24 h e aparece no log posterior.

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
>> mdl = 'q2c_bomba'; load_system(mdl);
~~~

~~~text
>> in = Simulink.SimulationInput(mdl);
~~~

~~~text
>> in = in.setModelParameter('StopTime','150','MaxStep','0.15');
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Comando torneira'],'Amplitude','0');
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Comando chuveiro'],'PhaseDelay','0');
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Comando chuveiro'],'PulseWidth','99');
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Referencia'],'Before','11.5');
~~~

~~~text
>> ql = 11.5/Rc;
~~~

~~~text
>> x2l = fzero(@(x) x+Pg(x)-11.5*(1+R2h/Rc),[0 0.99*H2]);
~~~

~~~text
>> hl = Pg(x2l)-(h1+x1s-H2)+R1h*ql;
~~~

~~~text
>> wl = sqrt((hl+a2*ql^2)/a0);
~~~

~~~text
>> il = (rho*g*hl*ql/(eta*wl)+Bb*wl)/Kt;
~~~

~~~text
>> sub = [mdl '/Planta hidropneumatica'];
~~~

~~~text
>> in = in.setBlockParameter([sub '/Nivel caixa 2'],'InitialCondition',num2str(x2l,17));
~~~

~~~text
>> in = in.setBlockParameter([sub '/Vazao no cano 1'],'InitialCondition',num2str(ql,17));
~~~

~~~text
>> in = in.setBlockParameter([sub '/Rotacao da bomba'],'InitialCondition',num2str(wl,17));
~~~

~~~text
>> in = in.setBlockParameter([mdl '/PI de pressao/Integral'],'InitialCondition',num2str(wl-ws,17));
~~~

~~~text
>> in = in.setBlockParameter([mdl '/PI de velocidade/Integral'],'InitialCondition',num2str(il-is,17));
~~~

~~~text
>> local = sim(in);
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
>> saida_pressurizada = sim(mdl); out = saida_pressurizada;
~~~

~~~text
>> pulsos = mod(out.y.Time,7200)>=3600 & mod(out.y.Time,7200)<4200;
~~~

~~~text
>> trecho_estavel = mod(out.y.Time,7200)>=3900 & mod(out.y.Time,7200)<4200;
~~~

~~~text
>> p_min_pulso = min(out.p_no.Data(pulsos))

p_min_pulso =

          3.5
~~~

~~~text
>> p_estavel_faixa = [min(out.p_no.Data(trecho_estavel)) max(out.p_no.Data(trecho_estavel))]

p_estavel_faixa =

          3.5       34.157
~~~

~~~text
>> lim_x1_pulsos = [min(out.x1.Data) max(out.x1.Data)]

lim_x1_pulsos =

      0.15546       1.3991
~~~

~~~text
>> lim_x2_pulsos = [min(out.x2.Data) max(out.x2.Data)]

lim_x2_pulsos =

       2.7829       3.7022
~~~

~~~text
>> corrente_pico_pulsos = max(out.u.Data)

corrente_pico_pulsos =

       2408.2
~~~

~~~text
>> pico_omega = max(out.omega.Data)

pico_omega =

       128.78
~~~

~~~text
>> tempo = out.habilitada.Time;
~~~

~~~text
>> libera = out.habilitada.Data;
~~~

~~~text
>> bloqueios = find(diff(libera)<0)+1;
~~~

~~~text
>> quantidade_bloqueios = numel(bloqueios)

quantidade_bloqueios =

    11
~~~

~~~text
>> tempo_bloqueado_s = sum(diff(tempo).*(libera(1:end-1)==0))

tempo_bloqueado_s =

       2302.5
~~~

~~~text
>> menor_nivel_m = min(out.x1.Data)

menor_nivel_m =

      0.15546
~~~

~~~text
>> pressao_min_chuveiro_mca = min(out.y.Data(pulsos))

pressao_min_chuveiro_mca =

          3.5
~~~

~~~text
>> volume_chuveiro_L = 1000*out.volume.Data(end)

volume_chuveiro_L =

       5783.5
~~~

~~~text
>> i_max_bloqueada = max(abs(out.u.Data(libera==0)))

i_max_bloqueada =

     0
~~~

~~~text
>> omega_ref_max_bloqueada = max(abs(out.omega_ref.Data(libera==0)))

omega_ref_max_bloqueada =

     0
~~~

![Figura 35. Command Window do MATLAB. Linha de base anterior aos limites superiores.](figs/cw_etapa_q2c.png){width=88%}

Na Figura 35, o registro anterior aos limites superiores mostra 11 bloqueios e 5.783,5 L. O ciclo limitado foi reexecutado e seus resultados atualizados aparecem na Figura 50 e na Tabela 8.

![Figura 36. Dois controladores PI em cascata e a planta hidropneumática no Simulink.](figs/q2c_simulink.png){width=100%}

A saída do PI de pressão fornece a referência ao PI de velocidade (Figura 36). O nível da caixa 1 habilita os dois controladores, permitindo interromper a bomba durante a reposição de água.

![Figura 37. Detalhe da planta com quatro estados e lógica hidráulica.](figs/q2c_planta.png){width=100%}

Na Figura 37, os integradores preservam a continuidade dos níveis, da vazão no cano e da rotação. A pressão no nó varia com o estado das válvulas, inclusive quando a vazão do chuveiro é zero.

![Figura 38. Realimentação de pressão e estado integral do controlador (Q2C).](figs/q2c_pi_de_pressao.png){width=98%}

Na Figura 38, o erro entre pressão disponível e referência altera a rotação solicitada. Durante o bloqueio por nível, o comando é zerado e o estado integral permanece retido.

![Figura 39. Ação proporcional, limites de rotação e realimentação de saturação do PI de pressão (Q2C).](figs/q2c_pi_de_pressao_ganho_e_limitacao.png){width=98%}

A saturação limita a referência de rotação entre zero e 58,096 rad/s (Figura 39). O resíduo da saturação realimenta a ação integral para reduzir seu acúmulo quando o comando alcança o limite.

![Figura 40. Realimentação de velocidade e estado integral do controlador (Q2C).](figs/q2c_pi_de_velocidade.png){width=98%}

Na Figura 40, o controlador de velocidade compara a referência do PI externo com a rotação da bomba. Durante os 11 bloqueios, a proteção impôs corrente nula.

![Figura 41. Ação proporcional, limites de corrente e realimentação de saturação do PI de velocidade (Q2C).](figs/q2c_pi_de_velocidade_ganho_e_limitacao.png){width=98%}

Na Figura 41, o ganho proporcional reage de imediato ao erro de rotação. A ação integral compensa o torque resistente em regime e a realimentação de saturação limita o acúmulo durante a atuação da restrição.

![Figura 42. Balanços hidráulicos e mecânicos que alimentam os quatro integradores (Q2C).](figs/q2c_planta_hidropneumatica_balancos_e_bomba.png){width=98%}

O torque motor acelera a bomba e o torque hidráulico se opõe à aceleração (Figura 42). A rotação resultante determina a carga que impulsiona a água pelo cano 1.

![Figura 43. Carga e torque hidráulico da bomba centrífuga (Q2C).](figs/q2c_planta_hidropneumatica_balancos_e_bomba_bomba.png){width=98%}

Na Figura 43, a carga da bomba cresce com o quadrado da rotação e diminui com o quadrado da vazão. No ponto de projeto, o equilíbrio exige 640,54 mca.

![Figura 44. Balanço de carga e inércia da coluna de água no cano 1 (Q2C).](figs/q2c_planta_hidropneumatica_balancos_e_bomba_cano_1.png){width=98%}

Na Figura 44, a inércia da coluna de água impede variações instantâneas da vazão. A diferença entre carga motriz, contrapressão e perda por atrito determina sua derivada.

![Figura 45. Variação do nível da caixa 1 em função do abastecimento e da descarga (Q2C).](figs/q2c_planta_hidropneumatica_balancos_e_bomba_caixa_1.png){width=98%}

Quando a retirada excede os 43 L/min do poço, o nível da caixa 1 cai (Figura 45). A proteção interrompe o bombeamento próximo de 0,15546 m.

![Figura 46. Variação do nível da caixa 2 em função das vazões de entrada e de consumo (Q2C).](figs/q2c_planta_hidropneumatica_balancos_e_bomba_caixa_2.png){width=98%}

Na Figura 46, o nível da caixa 2 cresce quando a vazão da bomba supera a soma dos consumos. A compressão do ar transforma essa variação de nível em variação de pressão.

![Figura 47. Pressão do ar comprimido, pressão no nó e vazões de consumo (Q2C).](figs/q2c_planta_hidropneumatica_rede_de_consumo.png){width=98%}

Na Figura 47, o cálculo do nó usa a configuração instantânea da torneira e do chuveiro. A carga equivalente com o chuveiro aberto fornece ao controlador uma medida comparável à referência de 12 mca.

![Figura 48. Scope do degrau de pressão do chuveiro, em mca. Tempo em segundos.](figs/q2c_scope_real_ry.png){width=85%}

No degrau de 11,5 para 12 mca, o sobressinal corresponde a 5,81% da variação de 0,5 mca (Figura 48). A acomodação dentro da faixa de 2% ocorre em 22,37 s.

![Figura 49. Scope da corrente da bomba pressurizadora, em ampères. Tempo em segundos.](figs/q2c_scope_real_u.png){width=85%}

Na Figura 49, o esforço alcança 843,86 A no degrau local. A corrente elevada em regime decorre da carga hidráulica de 640,54 mca exigida pela rede.

~~~text
>> format short g
~~~

~~~text
>> lim_omega = 1.2*ws

lim_omega =

       58.096
~~~

~~~text
>> lim_i = 1.2*is

lim_i =

        961.7
~~~

~~~text
>> omega_ref_max = max(out.omega_ref.Data)

omega_ref_max =

       58.096
~~~

~~~text
>> corrente_max = max(out.u.Data)

corrente_max =

        961.7
~~~

~~~text
>> omega_max = max(out.omega.Data)

omega_max =

        58.09
~~~

~~~text
>> nivel_min_1 = min(out.x1.Data)

nivel_min_1 =

      0.15546
~~~

~~~text
>> nivel_max_2 = max(out.x2.Data)

nivel_max_2 =

       3.6384
~~~

~~~text
>> pressao_max_central = max(out.y.Data(trecho_central))

pressao_max_central =

       12.862
~~~

~~~text
>> pressao_faixa_estavel = [min(out.y.Data(trecho_estavel)) max(out.y.Data(trecho_estavel))]

pressao_faixa_estavel =

          3.5           12
~~~

~~~text
>> vazao_ch_max_Lmin = 60000*max(out.qc.Data)

vazao_ch_max_Lmin =

       82.695
~~~

~~~text
>> vazao_t_max_Lmin = 60000*max(out.qt.Data)

vazao_t_max_Lmin =

       83.564
~~~

~~~text
>> volume_ch_L = 1000*out.volume.Data(end)

volume_ch_L =

       5771.5
~~~

~~~text
>> bloqueios = find(diff(libera)<0)+1;
~~~

~~~text
>> quantidade_bloqueios = numel(bloqueios)

quantidade_bloqueios =

    11
~~~

~~~text
>> tempo_bloqueado_s = sum(diff(tempo).*(libera(1:end-1)==0))

tempo_bloqueado_s =

       2302.5
~~~

~~~text
>> corrente_bloqueada_max = max(abs(out.u.Data(libera==0)))

corrente_bloqueada_max =

     0
~~~

~~~text
>> omega_ref_bloqueada_max = max(abs(out.omega_ref.Data(libera==0)))

omega_ref_bloqueada_max =

     0
~~~

![Figura 50. Níveis, pressão, vazões, corrente e bloqueios da bomba com limites superiores ao longo de 24 h.](figs/q2c_pulsos.png){width=93%}

Na Figura 50, os 11 pulsos de bloqueio coincidem com níveis baixos na caixa 1. Durante os bloqueios, corrente e referência de rotação são zero. No ciclo limitado, os máximos foram 961,7 A e 58,096 rad/s, exatamente os limites configurados.

A Tabela 6 identifica os ganhos de cada PI para que a malha interna possa ser reproduzida antes de fechar a externa.

Tabela 6. Sintonia das duas malhas do pressurizador.

| Malha | Ganho proporcional | Ganho integral | Polo selecionado ($\mathrm{s^{-1}}$) |
|---|---:|---:|---:|
| Velocidade | $\text{3,3459}$ | $\text{334,59}$ | $-15$ |
| Pressão | $\text{7,7516}$ | $\text{1,4243}$ | $-\text{0,187}\pm j\text{0,11589}$ |

A malha não linear do degrau atingiu 12 mca com erro absoluto de $\text{1,57}\times 10^{-5}\ \mathrm{mca}$ em 150 s. A vazão final foi de $\text{66,67}\ \mathrm{L/min}$. O sobressinal e a faixa de acomodação foram calculados em relação à variação de 0,5 mca.

A comparação na Tabela 7 usa a amplitude da variação de pressão, 0,5 mca, como base para o sobressinal e a faixa de acomodação.

Tabela 7. Rastreamento do degrau local de pressão.

| Métrica do degrau de pressão | Especificação | Modelo linear | Simulink não linear |
|---|---:|---:|---:|
| Pressão final (mca) | $12$ | $12$ | $\text{12,0000}$ |
| Amortecimento do par dominante | — | $\text{0,85}$ | — |
| Erro estacionário analítico (mca) | — | $0$ | — |
| Erro absoluto em 150 s (mca) | — | — | $\text{1,57}\times10^{-5}$ |
| Acomodação a 2% (s) | — | $\text{21,95}$ | $\text{22,37}$ |
| Subida de 10% a 90% (s) | — | $\text{5,81}$ | $\text{5,82}$ |
| Sobressinal na variação de 0,5 mca | — | $\text{5,23}\%$ | $\text{5,81}\%$ |
| Pico de corrente (A) | — | — | $\text{843,86}$ |

Com as saídas fechadas, a bomba reduz a vazão e a pressão fica retida no reservatório. Sem consumo, o sistema modelado não tem um caminho de descarga para reduzir a carga até a referência. Na abertura seguinte, há um transitório de pressão e vazão. Em 24 h, a proteção bloqueou a bomba 11 vezes, por um total de 2.302,5 s. O nível mínimo foi de 0,15546 m. Durante os bloqueios, a corrente e a referência de rotação ficaram em zero. O pico de corrente no ciclo limitado foi de 961,7 A.

Os dois PIs agora saturam também em 120% do ponto de operação, preservando a realimentação de anti-windup. A referência de rotação chegou a 58,096 rad/s, a corrente a 961,7 A e a rotação efetiva a 58,09 rad/s. O nível máximo da caixa 2 foi 3,6384 m. A limitação reduziu o pico de corrente da linha de base de 2.408,2 A para 961,7 A e a vazão máxima da torneira de 103,21 para 83,56 L/min. Como o modelo não possui caminho de descarga quando as válvulas fecham, ainda há pressão acima da referência entre os pulsos. Nos 11 bloqueios, os comandos foram zero; o fornecimento ao chuveiro caiu a zero quando a pressão atingiu o limiar funcional de 3,5 mca. A limitação reduziu o esforço exigido, mas não elimina a insuficiência de reposição de água nem garante pressão constante durante todo o consumo. Uma partida em rampa após o bloqueio seria uma melhoria adicional a avaliar.

## d) Comparação de pressão, vazão e volume entregue

Comparam-se pressão, vazão e volume entregue sob o mesmo comando de consumo durante 24 h.

A Tabela 8 distingue o desempenho durante o consumo da proteção do nível de sucção.

Tabela 8. Comparação das três redes durante 24 h.

| Indicador de 24 h | Caixas abertas | Caixa 2 hermética | Pressurização |
|---|---:|---:|---:|
| Pressão máxima de teste no trecho central dos pulsos do chuveiro (mca) | $\text{0,372}$ | $\text{0,118}$ | $\text{12,862}$ |
| Vazão máxima do chuveiro (L/min) | $0$ | $0$ | $\text{82,70}$ |
| Vazão máxima da torneira (L/min) | $\text{2,186}$ | $\text{0,723}$ | $\text{83,56}$ |
| Volume entregue ao chuveiro (L) | $0$ | $0$ | $\text{5771,5}$ |
| Nível mínimo da caixa 1 com proteção (m) | — | — | $\text{0,15546}$ |
| Acionamentos da proteção | — | — | $11$ |
| Tempo total bloqueado (s) | — | — | $\text{2302,5}$ |
| Corrente máxima do pressurizador (A) | — | — | $\text{961,7}$ |

A faixa central exclui o primeiro e o último segundo de cada pulso. Com a bomba protegida, a pressão disponível no chuveiro chegou ao limiar de 3,5 mca. Nos últimos cinco minutos dos pulsos, houve tanto interrupção do fornecimento (0 L/min) quanto atendimento à referência (66,67 L/min a 12 mca). No instante em que o chuveiro fecha, a pressão estática do nó pode subir. Por isso se distingue a pressão no nó da pressão disponível sob vazão. Nos dois casos por gravidade, a pressão disponível permaneceu abaixo do limiar funcional.

~~~text
>> format short g
~~~

~~~text
>> p_ch_max = [max(a.p_ch_teste.Data(teste_a)) max(b.p_ch_teste.Data(teste_b)) max(c.y.Data(teste_c))]

p_ch_max =

      0.37185       0.1181       12.862
~~~

~~~text
>> p_ch_min_c = min(c.y.Data(teste_c))

p_ch_min_c =

          3.5
~~~

~~~text
>> p_ch_faixa_regime = [min(c.y.Data(estavel_c)) max(c.y.Data(estavel_c))]

p_ch_faixa_regime =

          3.5           12
~~~

~~~text
>> q_ch_pico = 60000*[max(a.qc.Data) max(b.qc.Data) max(c.qc.Data)]

q_ch_pico =

            0            0       82.695
~~~

~~~text
>> q_t_pico = 60000*[max(a.qt.Data) max(b.qt.Data) max(c.qt.Data)]

q_t_pico =

       2.1861      0.72294       83.564
~~~

~~~text
>> vol_ch_L = 1000*[trapz(tA,a.qc.Data) trapz(tB,b.qc.Data) c.volume.Data(end)]

vol_ch_L =

            0            0       5771.5
~~~

~~~text
>> q_ch_faixa_regime = 60000*[min(c.qc.Data(estavel_c)) max(c.qc.Data(estavel_c))]

q_ch_faixa_regime =

            0       66.667
~~~

![Figura 51. Command Window do MATLAB. Comparação de pressão, vazão e volume nas três configurações.](figs/cw_etapa_q2d.png){width=88%}

Na Figura 51, os vetores seguem a ordem caixas abertas, caixa hermética e pressurização. O volume do chuveiro é zero nos dois casos por gravidade.

![Figura 52. Comparação da pressão disponível e da vazão no primeiro pulso do chuveiro.](figs/q2d_comparacao.png){width=98%}

No primeiro pulso, somente a configuração pressurizada alcança a pressão de serviço (Figura 52). Nas duas configurações por gravidade, o limiar de 3,5 mca impede o fornecimento ao chuveiro.

A vazão de $\text{66,67}\ \mathrm{L/min}$ excede os 43 L/min da bomba de poço. O reservatório mantém a diferença durante os pulsos, e a boia repõe água nos períodos de menor consumo. O funcionamento contínuo a 12 mca exigiria mais abastecimento. Ademais, as resistências fornecidas exigem cerca de 640,5 mca na bomba pressurizadora e mais de 800 A mesmo em regime. A pressão foi atingida no modelo ideal. O esforço e a carga calculados são incompatíveis com uma instalação residencial típica.

### Verificação da realização em blocos

Antes da inclusão da proteção por nível, foram comparados os modelos com as mesmas entradas. Nas configurações por gravidade foram comparados os dois níveis, a vazão entre caixas e a pressão no nó em 86.401 instantes espaçados de 1 s. A maior diferença numérica foi de $\text{2,39}\times10^{-7}$ m na caixa 2 aberta. No degrau pressurizado, o tempo de acomodação foi de 22,365 s nas duas realizações. Os volumes calculados por trapézios nos passos internos do solver dependiam dos instantes registrados nas bordas dos pulsos. A integração contínua da vazão nos dois modelos, com a mesma grade de leitura, produziu 7.964,6432 L e 7.964,6430 L em 24 h. O balanço de volume da simulação usa a saída desse integrador.

Os comandos de comparação das realizações em blocos estão no Apêndice B; os resultados numéricos permanecem resumidos acima.

~~~text
>> format long g
~~~

~~~text
>> nomes = {fullfile(antigo_dir,[mdl '.slx']),fullfile(novo_dir,[mdl '.slx'])};
~~~

~~~text
>> for i=1:2, load_system(nomes{i}); if i==1, add_block('simulink/Continuous/Integrator',[mdl '/Volume do chuveiro']); add_block('simulink/Sinks/To Workspace',[mdl '/Registro_volume'],'VariableName','volume','SaveFormat','Timeseries'); add_line(mdl,'Planta hidropneumatica/7','Volume do chuveiro/1'); add_line(mdl,'Volume do chuveiro/1','Registro_volume/1'); end; in=Simulink.SimulationInput(mdl); registros=find_system(mdl,'SearchDepth',1,'BlockType','ToWorkspace'); for j=1:numel(registros), in=in.setBlockParameter(registros{j},'SampleTime','1'); end; resultados{i}=sim(in); close_system(mdl,0); end
~~~

~~~text
>> a = resultados{1}; b = resultados{2}; pulsos = mod(a.y.Time,7200)>=3600 & mod(a.y.Time,7200)<4200;
~~~

~~~text
>> grade_igual = isequal(a.qc.Time,b.qc.Time)

grade_igual =

  logical

   1
~~~

~~~text
>> amostras = numel(a.qc.Time)

amostras =

       86401
~~~

~~~text
>> max_dif_qc_m3s = max(abs(a.qc.Data-b.qc.Data))

max_dif_qc_m3s =

      1.91591430025694e-09
~~~

~~~text
>> volume_integrado_L = 1000*[a.volume.Data(end) b.volume.Data(end)]

volume_integrado_L =

          7964.64319551818          7964.64302882401
~~~

~~~text
>> volume_trapezios_L = 1000*[trapz(a.qc.Time,a.qc.Data) trapz(b.qc.Time,b.qc.Data)]

volume_trapezios_L =

          7966.45433431324           7966.4543271922
~~~

~~~text
>> met_24h = [min(a.x1.Data) min(a.p_no.Data(pulsos)) max(a.u.Data) volume_integrado_L(1); min(b.x1.Data) min(b.p_no.Data(pulsos)) max(b.u.Data) volume_integrado_L(2)]

met_24h =

         0.034117062262649          9.15915789957796          889.769653903274          7964.64319551818
        0.0341170573308224          9.15916104376797          889.769258081434          7964.64302882401
~~~

~~~text
>> desvios = diff(met_24h)

desvios =

     -4.93182655131319e-09      3.14419000879695e-06     -0.000395821839788368     -0.000166694168910908
~~~

~~~text
>> addpath('simulink');
~~~

## Conclusão da questão 2

A boia cumpriu a função de manter uma reserva de água na caixa 1. A religação demorou 7,442 dias com caixas abertas e 25,969 dias com a segunda caixa hermética. Cobrir esse intervalo foi necessário para demonstrar as duas transições da boia. A vedação também limitou a entrada de água na segunda caixa. A pressão de teste do chuveiro permaneceu abaixo de 3,5 mca nas duas configurações por gravidade, com volume entregue igual a zero.

A pressurização resolveu o problema de carga no ensaio local, que atingiu 12 mca em regime. No ciclo diário, porém, a demanda de 66,67 L/min em regime excedeu os 43 L/min do poço. Para preservar a entrada da bomba, o controle interrompeu seu funcionamento 11 vezes. O nível mínimo ficou em 0,15546 m e o chuveiro recebeu 5.771,5 L no dia. As 78 conexões em 25,55 m ajudam a explicar por que a referência exige 640,54 mca na bomba. Antes de dimensionar um acionamento para esse esforço, caberia comparar o efeito de aumentar a bitola, reduzir o número de conexões e aproximar a pressurização do ponto de consumo.

# Questão 3 — Rastreamento por compensação de fase e realimentação de estados

## Enunciado e requisitos da questão

A questão fornece uma planta de terceira ordem, com parâmetros definidos pelas matrículas, em malha de realimentação unitária.

a) Projetar um compensador por avanço, atraso, cancelamento de polos e zeros ou combinação dessas técnicas. O erro ao degrau deve ser de até 4% e o amortecimento especificado é de 0,5.

b) Projetar um observador e um controlador por realimentação de estados para erro nulo ao degrau e amortecimento de 0,707. Simular a realimentação com estados da planta e com estados estimados, adotando condições iniciais diferentes para a planta e o observador.

Os dados, as figuras e a formulação integral do professor estão no Anexo A (página 5 do original).

## Desenvolvimento

A mesma planta de terceira ordem permite comparar dois projetos de rastreamento. No primeiro, procura-se um compensador que posicione o par de polos com amortecimento de 0,5 e mantenha o erro ao degrau em até 4%. No segundo, acrescenta-se ação integral à realimentação de estados para atingir amortecimento de 0,707 e erro estacionário nulo. A comparação entre estados medidos e estimados usa a mesma condição inicial da planta, de modo que a diferença observada entre as trajetórias possa ser atribuída ao observador.

A planta fornecida tem realimentação unitária. Com $a=(p_1+p_3)/p_2$ e $b=p_4/8$, a expansão do denominador fornece

$$
G(s)=\frac{50s+50p_1}
 {s^3+(a+b)s^2+(p_1+ab)s+bp_1}.
$$

Os polos da planta são $-\text{0,953203}\pm j\text{2,894598}$ e $-\text{0,760593}$. O zero está em $-\text{9,287293}$ e o ganho estático é 65,73816. A reconstrução por espaço de estados reproduziu o numerador e o denominador com erro absoluto máximo de $\text{1,14}\times10^{-13}$.

~~~text
>> addpath('simulink');
~~~

~~~text
>> mat = [22250362 22251336 22252624 22250359];
~~~

~~~text
>> D = mod(mat,100);
~~~

~~~text
>> C = mod(mat,1000);
~~~

~~~text
>> p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)),1:numel(mat));
~~~

~~~text
>> JL = sum(C)/(80*sum(D));
~~~

~~~text
>> p1 = p(1); p2 = p(2); p3 = p(3); p4 = p(4);
~~~

~~~text
>> a = (p1+p3)/p2;
~~~

~~~text
>> s = tf('s');
~~~

~~~text
>> G = 50*(s+p1)/((s+p4/8)*(s^2+a*s+p1));
~~~

~~~text
>> [num,den] = tfdata(G,'v');
~~~

~~~text
>> s = tf('s');
~~~

~~~text
>> G = 50*(s+p1)/((s+p4/8)*(s^2+((p1+p3)/p2)*s+p1))

G =
 
            50 s + 464.4
  ---------------------------------
  s^3 + 2.667 s^2 + 10.74 s + 7.064
 
Continuous-time transfer function.
~~~

~~~text
>> [num,den] = tfdata(G,'v')

num =

                         0                         0                        50          464.364640883978


den =

                         1          2.66699905133747          10.7372921679517             7.06385195243
~~~

~~~text
>> pG = cplxpair(pole(G))

pG =

         -0.953202915499241 -      2.89459790291559i
         -0.953202915499241 +      2.89459790291559i
         -0.760593220338983 +                     0i
~~~

~~~text
>> zG = zero(G)

zG =

         -9.28729281767956
~~~

~~~text
>> g0 = dcgain(G)

g0 =

          65.7381615598886
~~~

~~~text
>> [A,B,Cm,Dm] = tf2ss(num,den)

A =

         -2.66699905133747         -10.7372921679517            -7.06385195243
                         1                         0                         0
                         0                         1                         0


B =

     1
     0
     0


Cm =

                         0                        50          464.364640883978


Dm =

     0
~~~

~~~text
>> [num2,den2] = ss2tf(A,B,Cm,Dm)

num2 =

                         0                         0                        50          464.364640883978


den2 =

                         1          2.66699905133747          10.7372921679517          7.06385195243001
~~~

~~~text
>> max(abs(num2 - [zeros(1,numel(den)-numel(num)) num]))

ans =

      1.13686837721616e-13
~~~

~~~text
>> max(abs(den2 - den))

ans =

      5.32907051820075e-15
~~~

## a) Projeto de dois estágios de avanço e verificação do erro ao degrau

Busca-se um par dominante com amortecimento de 0,5 e erro estacionário de até 4% ao degrau unitário.

O LGR com ganho puro obedece a $1+K G(s)=0$. Para verificar se o par com $\zeta=\text{0,5}$ é dominante, sejam os polos $-\sigma\pm j\sqrt3\,\sigma$ e $-r$. Denotando os três coeficientes do denominador de $G$ por $d_2,d_1,d_0$, a equação característica é

$$
\begin{gathered}
(s+r)(s^2+2\sigma s+4\sigma^2)
 = s^3+d_2s^2+(d_1+50K)s+d_0+50p_1K,\\
r = d_2-2\sigma,\qquad K=\frac{2d_2\sigma-d_1}{50},\\
0 = 8\sigma^3-4d_2\sigma^2+2p_1d_2\sigma+d_0-p_1d_1.
\end{gathered}
$$

A única solução com $\sigma>0$ exige $K=-\text{0,033432}$ e deixa o terceiro polo em $+\text{0,73222}$. O ramo de ganho positivo não fornece o par desejado.

~~~text
>> fig=figure('Visible','off','Color','w');
~~~

~~~text
>> rlocus(G)
~~~

~~~text
>> hold on
~~~

~~~text
>> sgrid(0.5,[])
~~~

~~~text
>> [rg,~]=rlocus(G);
~~~

~~~text
>> plot(real(rg.'),imag(rg.'),'b-')
~~~

~~~text
>> plot([-5 0 -5],sqrt(3)*[5 0 -5],'k:')
~~~

~~~text
>> title('Q3a - LGR da planta e amortecimento 0,5')
~~~

~~~text
>> xlabel('Parte real (s^{-1})')
~~~

~~~text
>> ylabel('Parte imaginária (s^{-1})')
~~~

~~~text
>> xlim([-11 2])
~~~

~~~text
>> ylim([-9 9])
~~~

![Figura 53. LGR da planta v2 e retas de amortecimento de 0,5.](figs/q3a_lgr_planta.png){width=80%}

Na Figura 53, o lugar de ganho positivo da planta não fornece o par estável desejado sobre a reta de amortecimento 0,5. A solução algébrica que toca essa reta exige ganho −0,033432 e deixa um polo no semiplano direito.

Escolheu-se $s_d=-5+j\text{8,6603}$ ($\omega_n=10$, $\zeta=\text{0,5}$). O avanço necessário é $\arg[-1/G(s_d)]=\text{106,79}^\circ$. Dividiu-se essa fase igualmente entre dois estágios com zero em $-\text{10,75}$. A condição $\arg(s_d+\text{10,75})-\arg(s_d+h)=\text{53,395}^\circ$ determina $h=\text{168,91}$. A combinação posiciona os demais polos à esquerda do par escolhido.
$$
C(s)=K\left(\frac{s+\text{10,75}}{s+\text{168,91}}\right)^2,\qquad 1+K\left(\frac{s+\text{10,75}}{s+\text{168,91}}\right)^2 G(s)=0.
$$
O ganho encontrado com `rlocfind` é 429,08. Os demais polos são $-\text{162,71}\pm j\text{139,17}$ e $-\text{5,0668}$. A proximidade do polo real exige avaliar a resposta completa. Com $C(0)G(0)=\text{114,25}$, o erro estacionário é $100/(1+\text{114,25})=\text{0,868}\%$, inferior aos 4% permitidos.

A escolha de $\omega_n=10$ rad/s considera a fase a compensar. Para $\zeta=\text{0,5}$, a fase que falta é de cerca de 155,1° em $\omega_n=4$, 129,6° em 6, 116,7° em 8 e 106,8° em 10 rad/s. Como um estágio de avanço fornece na prática até cerca de 60°, qualquer escolha exige dois estágios, e $\omega_n=10$ reduz o avanço necessário, mantendo cada estágio abaixo de 55°. O zero em $-\text{10,75}$ fica próximo do zero da planta ($-\text{9,29}$) e à esquerda do par desejado: cada zero contribui com 56,4° no ponto $s_d$, o que permite afastar o polo de cada estágio até $-\text{168,91}$. O custo é o esforço inicial elevado, de 429,08 unidades.

~~~text
>> format short g
~~~

~~~text
>> polo = pole(G)

polo =

      -0.9532 +     2.8946i
      -0.9532 -     2.8946i
     -0.76059 +          0i
~~~

~~~text
>> sigma_todos = roots([8 -4*den(2) 2*p1*den(2) den(4)-p1*den(3)])

sigma_todos =

     -0.18306 +      2.604i
     -0.18306 -      2.604i
       1.6996 +          0i
~~~

~~~text
>> sigma = sort(real(sigma_todos(abs(imag(sigma_todos)) < 1e-9 & real(sigma_todos)>0)))

sigma =

       1.6996
~~~

~~~text
>> ganho_puro = (2*den(2)*sigma - den(3))/50

ganho_puro =

    -0.033432
~~~

~~~text
>> terceiro_polo = -den(2)+2*sigma

terceiro_polo =

      0.73222
~~~

~~~text
>> ganhos_admissiveis = ganho_puro(ganho_puro>=0 & terceiro_polo<0)

ganhos_admissiveis =

     []
~~~

~~~text
>> zeta = 0.5

zeta =

          0.5
~~~

~~~text
>> wn = 10

wn =

    10
~~~

~~~text
>> pd = wn*(-zeta+1i*sqrt(1-zeta^2))

pd =

           -5 +     8.6603i
~~~

~~~text
>> fase_falta = mod(rad2deg(angle(-1/evalfr(G,pd))),360)

fase_falta =

       106.79
~~~

~~~text
>> z = 10.75

z =

        10.75
~~~

~~~text
>> ang_p = rad2deg(angle(pd+z))-fase_falta/2

ang_p =

       3.0244
~~~

~~~text
>> h = -real(pd)+imag(pd)/tand(ang_p)

h =

       168.91
~~~

~~~text
>> Cforma = ((s+z)/(s+h))^2;
~~~

~~~text
>> P = Cforma*G;
~~~

~~~text
>> fase = rad2deg(angle(evalfr(P,pd)))

fase =

   180
~~~

~~~text
>> [K,polos] = rlocfind(P,pd)

K =

       429.08


polos =

      -162.71 +     139.17i
      -162.71 -     139.17i
           -5 +     8.6603i
           -5 -     8.6603i
      -5.0668 +          0i
~~~

~~~text
>> min(abs(polos-pd))

ans =

   9.2729e-15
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

      -162.71 +     139.17i
      -162.71 -     139.17i
           -5 +     8.6603i
           -5 -     8.6603i
      -5.0668 +          0i
~~~

~~~text
>> Kp = dcgain(C3*G)

Kp =

       114.25
~~~

~~~text
>> ess_percentual = 100/(1+Kp)

ess_percentual =

      0.86767
~~~

~~~text
>> T3 = feedback(K*P,1);
~~~

~~~text
>> stepinfo(T3,'SettlingTimeThreshold',0.02)

ans = 

  struct with fields:

         RiseTime: 0.074605
    TransientTime: 0.70292
     SettlingTime: 0.70292
      SettlingMin: 0.89392
      SettlingMax: 1.1497
        Overshoot: 15.973
       Undershoot: 0
             Peak: 1.1497
         PeakTime: 0.20944
~~~

~~~text
>> out = sim('q3a');
~~~

~~~text
>> ts = out.y.Time; rr = out.r.Data; yy = out.y.Data; uu = out.u.Data;
~~~

~~~text
>> stepinfo(yy,ts,dcgain(T3),'SettlingTimeThreshold',0.02)

ans = 

  struct with fields:

         RiseTime: 0.07461
    TransientTime: 0.70295
     SettlingTime: 0.70295
      SettlingMin: 0.90838
      SettlingMax: 1.1495
        Overshoot: 15.958
       Undershoot: 0
             Peak: 1.1495
         PeakTime: 0.21347
~~~

~~~text
>> max(abs(uu))

ans =

       429.08
~~~

~~~text
>> erro_sim_percentual = 100*abs(rr(end)-yy(end))

erro_sim_percentual =

      0.86767
~~~

![Figura 54. Command Window do MATLAB. Ganho, polos em malha fechada e erro do compensador de avanço.](figs/cw_etapa_q3a.png){width=88%}

Na Figura 54, o compensador posiciona o par em −5 ± j8,6603 e mantém o erro abaixo de 4%.

~~~text
>> fig=figure('Visible','off','Color','w');
~~~

~~~text
>> rlocus(P)
~~~

~~~text
>> hold on
~~~

~~~text
>> sgrid(0.5,[])
~~~

~~~text
>> [rc,~]=rlocus(P);
~~~

~~~text
>> plot(real(rc.'),imag(rc.'),'b-')
~~~

~~~text
>> plot([-9 0 -9],sqrt(3)*[9 0 -9],'k:')
~~~

~~~text
>> plot(real(pd),[imag(pd) -imag(pd)],'rx','MarkerSize',14,'LineWidth',2)
~~~

~~~text
>> text(real(pd)+0.4,imag(pd)+0.7,sprintf('K = %.4f',K))
~~~

~~~text
>> title('Q3a - LGR com dois estágios de avanço')
~~~

~~~text
>> xlabel('Parte real (s^{-1})')
~~~

~~~text
>> ylabel('Parte imaginária (s^{-1})')
~~~

~~~text
>> xlim([-13 3])
~~~

~~~text
>> ylim([-13 13])
~~~

![Figura 55. LGR compensado e polos escolhidos.](figs/q3a_lgr.png){width=80%}

Na Figura 55, com dois estágios de avanço, o lugar passa por −5 ± j8,6603. O polo real em −5,0668 também participa do transitório e justifica simular a função completa.

![Figura 56. Modelo da Q3a com compensador e planta implementados separadamente.](figs/q3a_simulink.png){width=90%}

O compensador atua sobre a diferença entre a referência e a saída (Figura 56). A realimentação unitária permite verificar o erro estático diretamente pela separação entre as duas curvas em regime.

![Figura 57. Scope da Q3a com referência em amarelo e saída em azul. Tempo em segundos.](figs/q3a_scope_real_ry.png){width=85%}

Na Figura 57, a saída atinge um pico de 1,1495 para a referência unitária. Em regime permanece um erro de 0,868%, dentro da tolerância de 4%.

![Figura 58. Scope do esforço de controle, em unidades arbitrárias. Tempo em segundos.](figs/q3a_scope_real_u.png){width=85%}

Na Figura 58, o pico de comando chega a 429,08 unidades no início do degrau. Esse valor evidencia o esforço inicial associado ao ganho dos estágios de avanço.

Na Tabela 9, o amortecimento caracteriza o par escolhido no LGR e o tempo de acomodação caracteriza a resposta completa, incluindo o polo real próximo.

Tabela 9. Resposta do compensador de avanço.

| Indicador | Especificação | Simulink |
|---|---:|---:|
| Amortecimento do par $\zeta$ | $\text{0,5}$ | $\text{0,5}$ |
| Erro estacionário | $\leq 4\%$ | $\text{0,868}\%$ |
| Sobressinal sobre o valor final | — | $\text{15,96}\%$ |
| Acomodação a 2% | — | $\text{0,70295}$ s |
| Subida de 10% a 90% | — | $\text{0,07461}$ s |
| Pico de $\lvert u\rvert$ | — | $\text{429,08}$ u.a. |

## b) Controle integral com estados medidos e estimados

A realimentação deve eliminar o erro ao degrau e estabelecer amortecimento de 0,707. O ensaio verifica se um observador entre duas e cinco vezes mais rápido recupera a condição inicial.

Para $D=0$, define-se o estado auxiliar $X_3(s)=U(s)/(s^3+d_2s^2+d_1s+d_0)$. Com $X_2=sX_3$ e $X_1=sX_2$, segue a forma canônica controlável

$$
A=\begin{bmatrix}
-d_2&-d_1&-d_0\\
1&0&0\\
0&1&0
\end{bmatrix},\quad
B=\begin{bmatrix}1\\0\\0\end{bmatrix},\quad
C=\begin{bmatrix}0&50&50p_1\end{bmatrix}.
$$

A planta é controlável e observável. As matrizes $\mathcal C=[B,AB,A^2B]$ e $\mathcal O=[C^\mathsf{T},(CA)^\mathsf{T},(CA^2)^\mathsf{T}]^\mathsf{T}$ têm posto três. Para rastrear degraus, introduz-se $\dot\xi=r-y$:

$$
\frac{d}{dt}\begin{bmatrix}x\\\xi\end{bmatrix}
 =\underbrace{\begin{bmatrix}A&0\\-C&0\end{bmatrix}}_{A_a}
 \begin{bmatrix}x\\\xi\end{bmatrix}
 +\underbrace{\begin{bmatrix}B\\0\end{bmatrix}}_{B_a}u
 +\begin{bmatrix}0\\0\\0\\1\end{bmatrix}r,\qquad
 u=-K_x x+K_i\xi.
$$

O sistema aumentado tem posto quatro. A frequência escolhida de $3\ \mathrm{rad/s}$ é próxima da frequência natural da planta, 3,048 rad/s. A alocação em $-\text{2,121}\pm j\text{2,122}$, $-5$ e $-6$ estabelece o amortecimento de 0,707 e coloca os polos reais pelo menos 2,35 vezes mais à esquerda que o par. Os ganhos de estado e integral são discriminados na transcrição.

O observador de ordem completa usa o mesmo $u$ aplicado à planta e a inovação $y-C\hat x$:

$$
\dot{\hat x}=A\hat x+Bu+L(y-C\hat x),\qquad
\frac{d}{dt}(x-\hat x)=(A-LC)(x-\hat x).
$$

Os polos do observador em $-\text{6,5}$, $-\text{7,5}$ e $-\text{8,5}$ dão taxas de convergência entre 3,06 e 4,01 vezes a taxa dominante. O ganho $L$ foi obtido pela alocação de polos do sistema dual. No equilíbrio, $\dot\xi=0$ implica $y=r$.

~~~text
>> format short g
~~~

~~~text
>> [A,B,Cm,Dm] = tf2ss(num,den)

A =

       -2.667      -10.737      -7.0639
            1            0            0
            0            1            0


B =

     1
     0
     0


Cm =

            0           50       464.36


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

       -2.667      -10.737      -7.0639            0
            1            0            0            0
            0            1            0            0
            0          -50      -464.36            0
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
>> wn = 3

wn =

     3
~~~

~~~text
>> pd = wn*(-zeta+1i*sqrt(1-zeta^2))

pd =

       -2.121 +     2.1216i
~~~

~~~text
>> p_desejados = [pd conj(pd) -5 -6]

p_desejados =

       -2.121 +     2.1216i       -2.121 -     2.1216i           -5 +          0i           -6 +          0i
~~~

~~~text
>> K = place(Aa,Ba,p_desejados)

K =

       12.575       74.925       190.12     -0.58144
~~~

~~~text
>> Kx = K(1:3)

Kx =

       12.575       74.925       190.12
~~~

~~~text
>> Ki = -K(4)

Ki =

      0.58144
~~~

~~~text
>> Acl = Aa-Ba*K;
~~~

~~~text
>> polos_controlador = eig(Acl)

polos_controlador =

           -6 +          0i
           -5 +          0i
       -2.121 +     2.1216i
       -2.121 -     2.1216i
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
>> p_obs = [-6.5 -7.5 -8.5]

p_obs =

         -6.5         -7.5         -8.5
~~~

~~~text
>> L = place(A',Cm',p_obs)'

L =

      0.11335
      0.21201
     0.019882
~~~

~~~text
>> polos_observador = eig(A-L*Cm)

polos_observador =

         -6.5
         -7.5
         -8.5
~~~

~~~text
>> x0_planta = [0;0;0.001]

x0_planta =

            0
            0
        0.001
~~~

~~~text
>> x0_real = x0_planta

x0_real =

            0
            0
        0.001
~~~

~~~text
>> y_inicial = Cm*x0_planta

y_inicial =

      0.46436
~~~

~~~text
>> x0_observador = zeros(3,1)

x0_observador =

     0
     0
     0
~~~

~~~text
>> out = sim('q3b_obs'); t = out.y.Time;
~~~

~~~text
>> y_real = out.y_real.Data; u_real = out.u_real.Data;
~~~

~~~text
>> y_obs = out.y.Data; u_obs = out.u.Data;
~~~

~~~text
>> norma_e = vecnorm(out.erro_estado.Data,2,2);
~~~

~~~text
>> medidas_real = stepinfo(y_real,t,1,'SettlingTimeThreshold',0.02)

medidas_real = 

  struct with fields:

         RiseTime: 1.4275
    TransientTime: 2.5133
     SettlingTime: 2.3611
      SettlingMin: 0.90151
      SettlingMax: 1.0242
        Overshoot: 2.4227
       Undershoot: 0
             Peak: 1.0242
         PeakTime: 2.1257
~~~

~~~text
>> medidas_obs = stepinfo(y_obs,t,1,'SettlingTimeThreshold',0.02)

medidas_obs = 

  struct with fields:

         RiseTime: 1.2918
    TransientTime: 1.6572
     SettlingTime: 1.6364
      SettlingMin: 0.90156
      SettlingMax: 1.0013
        Overshoot: 0.13053
       Undershoot: 0
             Peak: 1.0013
         PeakTime: 2.2807
~~~

~~~text
>> pico_u = [max(abs(u_real)) max(abs(u_obs))]

pico_u =

      0.19012      0.19589
~~~

~~~text
>> erro_final = abs([1-y_real(end) 1-y_obs(end)])

erro_final =

   6.9857e-12   9.2593e-13
~~~

~~~text
>> norma_inicio_e_fim = norma_e([1 end])

norma_inicio_e_fim =

        0.001
   1.9728e-18
~~~

~~~text
>> diferenca_max_saidas = max(abs(y_real-y_obs))

diferenca_max_saidas =

      0.14135
~~~

![Figura 59. Command Window do MATLAB. Polos do observador e erro de estimação no início e no fim do ensaio.](figs/cw_etapa_q3b.png){width=88%}

Na Figura 59, a comparação mostra a redução da norma do erro e quantifica a maior diferença entre as saídas dos dois ramos.

![Figura 60. Modelo com os dois ensaios em paralelo.](figs/q3b_simulink.png){width=78%}

Os dois ramos recebem o mesmo degrau e partem da mesma condição física, com saída inicial de 0,46436 (Figura 60). A diferença no transitório revela o efeito de inicializar o observador na origem.

![Figura 61. Ramo de realimentação de estados medidos.](figs/q3b_ramo_real.png){width=100%}

Na Figura 61, o ramo medido aplica diretamente os três estados na lei de controle. O integrador acumula o erro de rastreamento e assegura erro estático nulo no equilíbrio estável.

![Figura 62. Ramo com observador e realimentação de estados estimados.](figs/q3b_ramo_estimado.png){width=100%}

Na Figura 62, a diferença entre a saída medida e a prevista corrige a estimativa dos estados. O sinal aplicado à planta também alimenta o observador, como exige a equação do erro de estimação.

![Figura 63. Referência e resposta do ramo com estados medidos.](figs/q3b_estados_reais_scope_ry.png){width=80%}

Com estados medidos, o sobressinal é de 2,42% (Figura 63). A acomodação em torno da referência unitária ocorre em 2,3611 s.

![Figura 64. Esforço de controle com estados medidos.](figs/q3b_estados_reais_scope_u.png){width=80%}

Na Figura 64, a ação de controle responde de imediato à condição inicial conhecida. O maior módulo do comando nesse ramo é de 0,19012 unidade.

As Figuras 63a e 64a são capturas diretas dos Scopes do ramo com estados medidos. Elas complementam os gráficos de reserva das Figuras 63 e 64.

![Figura 63a. Scope real da referência e saída do ramo com estados medidos.](figs/q3b_medido_scope_real_ry.png){width=85%}

![Figura 64a. Scope real do esforço de controle do ramo com estados medidos.](figs/q3b_medido_scope_real_u.png){width=85%}

![Figura 65. Scope do ramo estimado. A referência está em amarelo e a saída em azul. Tempo em segundos.](figs/q3b_scope_real_ry.png){width=85%}

Na Figura 65, a saída cai inicialmente de 0,46436 para cerca de 0,11 antes de subir em direção à referência. A queda também ocorre no ramo medido, até cerca de 0,25 (Figura 67), e decorre da condição inicial da planta. No ramo estimado ela é mais acentuada, porque o controle usa a estimativa enquanto o observador reconstrói o estado. A resposta retorna à faixa de 2% em 1,6364 s.

![Figura 66. Scope do esforço de controle no ramo estimado, em unidades arbitrárias. Tempo em segundos.](figs/q3b_scope_real_u.png){width=85%}

O comando estimado atinge módulo de 0,19589 unidade (Figura 66). A diferença em relação ao pico de 0,19012 do ramo medido concentra-se no transitório de estimação.

![Figura 67. Respostas da mesma planta com realimentação medida e estimada nos primeiros quatro segundos.](figs/q3b_comparacao.png){width=84%}

Na Figura 67, as duas saídas têm o mesmo valor inicial, mas chegam a diferir em 0,1414 unidade. A aproximação posterior acompanha a redução do erro do observador.

![Figura 68. Norma do erro do observador.](figs/q3b_erro_estimacao.png){width=80%}

Na Figura 68, a norma do erro parte de 0,001 e chega a aproximadamente 2 × 10⁻¹⁸ ao final do ensaio. Na curva, o patamar inferior decorre do limite numérico usado na escala logarítmica. O valor final indicado foi obtido diretamente do sinal registrado.

As duas plantas começam em $x(0)=[0,0,\text{0,001}]^\mathsf{T}$, o que corresponde a $y(0)=\text{0,46436}$. O observador parte da origem. A maior diferença entre as saídas é de 0,1414 u.a. A norma inicial do erro é 0,001 e a tabela registra os erros de saída após 12 s.

A Tabela 10 compara os dois ramos para a mesma saída inicial. Os tempos seguem a convenção de referência unitária usada no comando `stepinfo` transcrito.

Tabela 10. Controle com estados medidos e estimados.

| Indicador | Especificação | Estado medido | Estado estimado |
|---|---:|---:|---:|
| Amortecimento do par $\zeta$ | $\text{0,707}$ | $\text{0,707}$ | $\text{0,707}$ |
| Erro estacionário analítico | $0$ | $0$ | $0$ |
| Erro absoluto em $12\ \mathrm{s}$ | — | $\text{6,99}\times10^{-12}$ | $\text{9,26}\times10^{-13}$ |
| Sobressinal | — | $\text{2,42}\%$ | $\text{0,13}\%$ |
| Acomodação a 2% | — | $\text{2,3611}$ s | $\text{1,6364}$ s |
| Subida de 10% a 90% | — | $\text{1,4275}$ s | $\text{1,2918}$ s |
| Pico de $\lvert u\rvert$ (u.a.) | — | $\text{0,19012}$ | $\text{0,19589}$ |

## Conclusão da questão 3

A comparação entre as condições de ângulo e de ganho mostrou por que o projeto clássico exigiu dois estágios de avanço. O par da planta apresenta amortecimento próximo de 0,31, e a tentativa de obter 0,5 apenas com ganho deixou um polo instável. Com a fase adicional de 106,79° e o ganho de 429,08, o par passou para −5 ± j8,6603 e o erro estacionário caiu para 0,868%, dentro do limite de 4%. O esforço inicial de 429,08 unidades é uma limitação relevante se o atuador tiver saturação.

Na realimentação de estados, a inclusão da integral do erro assegurou rastreamento em regime. A planta começou com saída de 0,46436 e o observador com estimativa nula. Essa hipótese tornou visível o período de reconstrução, durante o qual as saídas diferiram em até 0,1414 unidade. Ao final de 12 s, a norma do erro de estimação chegou a aproximadamente 2 × 10⁻¹⁸. A escolha entre as duas estruturas depende, portanto, das medições disponíveis e do esforço admitido. Um ensaio com ruído na saída permitiria verificar a sensibilidade do observador à qualidade da medição.

# Questão 4 — Controle de velocidade e posição do portão pivotante robô

## Enunciado e requisitos da questão

O tipo de portão é escolhido pela regra das matrículas. A opção da equipe é o portão pivotante robô, acionado por motor de corrente contínua, redutor e pneu.

a) Modelar matematicamente o sistema escolhido usando as características do portão e do motor fornecidas no enunciado.

b) Projetar um controlador de velocidade com erro nulo ao degrau e tempo de acomodação de até 4 s. Usar 25 rpm para o portão pivotante e apresentar a resposta simulada.

c) Propor controle de posição liga/desliga com sensores de fim de curso. Simular um ciclo e interpretar as posições angular e translacional.

d) Ajustar os sensores para evitar posição entreaberta e esforço nos batentes e no acoplamento. No caso de transmissão por cremalheira, o ajuste também deve impedir a saída do pinhão.

Os dados, as figuras e a formulação integral do professor estão no Anexo A (páginas 5 a 9 do original).

## Desenvolvimento

O controle do portão tem dois objetivos distintos. Durante o movimento, a coroa deve atingir 25 rpm e acomodar-se em até 4 s. No fim do percurso, o portão deve parar na posição prevista mesmo que o motor continue girando por um breve intervalo após o corte da tensão. Por isso, o primeiro ensaio regula a velocidade com um PI. O segundo usa os sensores de posição para comandar a parada e medir o deslocamento residual.

## a) Modelo eletromecânico do motor, do redutor e do portão

Determina-se como a tensão do motor produz velocidade na coroa e deslocamento na ponta do portão.

A opção é $1+\operatorname{mod}(181,5)=2$. O portão gira em torno de um eixo vertical e o conjunto motor e redutor fica na ponta do portão, a $a=3\ \mathrm{m}$ do eixo. O pneu tem raio adotado de $r_w=\text{0,075}\ \mathrm{m}$ e a redução é $N=40$. Com rolamento sem deslizamento,

$$
\omega_c=\omega_m/N,\qquad v=r_w\omega_c,\qquad
\dot\theta=\frac{v}{a}=\frac{r_w}{aN}\omega_m=k\omega_m,\qquad
x_{\mathrm{ponta}}=a\theta.
$$

A massa calculada pelas matrículas é $M_p=\text{45,0532137}\ \mathrm{kg}$. Para uma placa uniforme girando em torno da borda, $J_p=\int_0^a \ell^2(M_p/a)\,d\ell=M_pa^2/3$. Da energia cinética do portão, $\tfrac12J_p\dot\theta^2=\tfrac12J_{\mathrm{ref}}\omega_m^2$, obtém-se $J_{\mathrm{ref}}=J_p k^2$. A redução cinemática entre a rotação do motor e o pivô é de 1600:1. Resulta $J_{\mathrm{eq}}=J_m+J_{\mathrm{ref}}=\text{0,02505280}\ \mathrm{kg\,m^2}$. O modelo despreza o atrito do pivô, o atrito de rolamento e a massa do conjunto sobre o portão. Como o eixo é vertical, a gravidade não produz torque de abertura.

Com $R_a=2\ \Omega$, $L_a=\text{0,25}\ \mathrm{mH}$, $K_b=\text{0,25}\ \mathrm{V\,s/rad}$, $K_i=9\ \mathrm{N\,m/A}$ e $B_m=\text{1,2}\ \mathrm{N\,m\,s/rad}$, as equações do motor são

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

O ganho $K_i=9\ \mathrm{N\,m/A}$ desta equação é a constante de torque do motor. A função obtida pelas equações em espaço de estados coincide com $G_m$ no teste em frequência. Os polos são $-\text{7954,565}$ e $-\text{93,334}\ \mathrm{s^{-1}}$ e o ganho DC é $\text{1,93548}\ \mathrm{rad/(s\,V)}$.

~~~text
>> addpath('simulink');
~~~

~~~text
>> a = 3;
~~~

~~~text
>> rw = 0.075;
~~~

~~~text
>> N = 40;
~~~

~~~text
>> mat = [22250362 22251336 22252624 22250359];
~~~

~~~text
>> D = mod(mat,100);
~~~

~~~text
>> C = mod(mat,1000);
~~~

~~~text
>> p = arrayfun(@(i) sum(C(i:end))/sum(D(i:end)),1:numel(mat));
~~~

~~~text
>> JL = sum(C)/(80*sum(D));
~~~

~~~text
>> Mp = 40 + p(1)*p(2)/(p(1)+p(2));
~~~

~~~text
>> Ra = 2;
~~~

~~~text
>> La = 0.25e-3;
~~~

~~~text
>> Ki_m = 9;
~~~

~~~text
>> Kb = 0.25;
~~~

~~~text
>> Jm = 0.025;
~~~

~~~text
>> Bm = 1.2;
~~~

~~~text
>> k = rw/(a*N);
~~~

~~~text
>> Jporta = Mp*a^2/3;
~~~

~~~text
>> Jref = Jporta*k^2;
~~~

~~~text
>> Jeq = Jm+Jref;
~~~

~~~text
>> s = tf('s');
~~~

~~~text
>> Gm = Ki_m/((Ra+La*s)*(Jeq*s+Bm)+Ki_m*Kb);
~~~

~~~text
>> Am = [-Ra/La -Kb/La; Ki_m/Jeq -Bm/Jeq];
~~~

~~~text
>> Bm_in = [1/La;0];
~~~

~~~text
>> Cm = [0 1];
~~~

~~~text
>> wref = 25*N*2*pi/60;
~~~

~~~text
>> Vreg = wref/dcgain(Gm);
~~~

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

          45.0532136980432
~~~

~~~text
>> k

k =

                  0.000625
~~~

~~~text
>> Jporta

Jporta =

           135.15964109413
~~~

~~~text
>> Jref

Jref =

      5.27967348023944e-05
~~~

~~~text
>> Jeq

Jeq =

        0.0250527967348024
~~~

~~~text
>> pp = sort(pole(Gm))

pp =

         -7954.56475163814
          -93.334092259513
~~~

~~~text
>> g0 = dcgain(Gm)

g0 =

          1.93548387096774
~~~

~~~text
>> [num_g,den_g] = tfdata(Gm,'v')

num_g =

     0     0     9


den_g =

       6.2631991837006e-06        0.0504055934696048                      4.65
~~~

~~~text
>> Gp_ss = tf(ss(Am,Bm_in,Cm,0));
~~~

~~~text
>> delta_f = max(abs(freqresp(Gp_ss,[0 1 10 1000])./freqresp(Gm,[0 1 10 1000])-1),[],'all')

delta_f =

      4.44092827597413e-16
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

![Figura 69. Command Window do MATLAB. Massa, inércia equivalente e polos do motor do portão.](figs/cw_etapa_q4a.png){width=88%}

Na Figura 69, os valores quantificam a dinâmica da planta usada na sintonia do controlador de velocidade.

## b) Sintonia do PI de velocidade

Projeta-se o PI para atingir 25 rpm na coroa com erro estacionário nulo e acomodação em até 4 s.

A referência de $25\ \mathrm{rpm}$ na coroa equivale a $1000\ \mathrm{rpm}=\text{104,7198}\ \mathrm{rad/s}$ no motor. Esse valor está abaixo da velocidade nominal de 1540 rpm (38,5 rpm na coroa), e a tensão de regime de 54,1 V corresponde a cerca de 65% dos 83,3 V necessários na velocidade nominal. Em regime, a ponta percorre $\text{0,19635}\ \mathrm{m/s}$ e a inclinação nominal de $\theta(t)$ é $\text{0,06545}\ \mathrm{rad/s}$. Um quarto de volta corresponde a um arco de $\text{4,7124}\ \mathrm{m}$ e leva cerca de 24 s.

$$
C(s)=K_p\frac{s+10}{s},\qquad
1+K_p\left[\frac{s+10}{s}G_m(s)\right]=0 .
$$

Escolhe-se o polo dominante em $-4\ \mathrm{s^{-1}}$, que dá uma escala de acomodação de aproximadamente 1 s. O zero em $-10\ \mathrm{s^{-1}}$ coloca esse ponto no trecho real entre o zero e a origem. A fase é $180^\circ$ e o módulo fornece $K_p=\text{0,32952}$ e ganho integral $\text{3,2952}$. Os demais polos são $-\text{149,96}$ e $-\text{7893,9}\ \mathrm{s^{-1}}$.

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
      -149.96
           -4
~~~

~~~text
>> min(abs(polos-pd))

ans =

   4.4409e-16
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
    TransientTime: 0.85719
     SettlingTime: 0.85719
      SettlingMin: 94.26
      SettlingMax: 104.63
        Overshoot: 0
       Undershoot: 0
             Peak: 104.63
         PeakTime: 1.6331
~~~

~~~text
>> out = sim('q4b_vel');
~~~

~~~text
>> info_b = stepinfo(out.y.Data,out.y.Time,wref,'SettlingTimeThreshold',0.02)

info_b = 

  struct with fields:

         RiseTime: 0.4528
    TransientTime: 0.8572
     SettlingTime: 0.8572
      SettlingMin: 94.28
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

![Figura 70. Command Window do MATLAB. Ganho do PI, velocidade da coroa e tempo de acomodação.](figs/cw_etapa_q4b.png){width=88%}

Na Figura 70, os 25 rpm são atingidos com acomodação em 0,8572 s, dentro do limite de 4 s.

~~~text
>> fig=figure('Visible','off','Color','w');
~~~

~~~text
>> rlocus(P)
~~~

~~~text
>> hold on
~~~

~~~text
>> sgrid(0.707,[])
~~~

~~~text
>> [rq,~]=rlocus(P);
~~~

~~~text
>> plot(real(rq.'),imag(rq.'),'b-')
~~~

~~~text
>> plot(pd,0,'rx','MarkerSize',12,'LineWidth',2)
~~~

~~~text
>> text(pd-1.4,1.45,sprintf('K = %.6f',Kp))
~~~

~~~text
>> title('Q4b - LGR do PI de velocidade')
~~~

~~~text
>> xlabel('Parte real (s^{-1})')
~~~

~~~text
>> ylabel('Parte imaginária (s^{-1})')
~~~

~~~text
>> xlim([-13 2])
~~~

~~~text
>> ylim([-5 5])
~~~

![Figura 71. Detalhe do LGR de velocidade com o polo dominante selecionado.](figs/q4b_lgr.png){width=76%}

O polo escolhido em −4 s⁻¹ pertence ao trecho real do lugar entre o zero do PI e a origem (Figura 71). Os polos em −149,96 e −7.893,9 s⁻¹ decaem mais depressa e permitem regular o transitório pelo polo dominante.

![Figura 72. Diagrama do PI de velocidade do motor.](figs/q4b_simulink.png){width=94%}

Na Figura 72, a realimentação mede a rotação do motor. A transmissão converte a referência de 25 rpm na coroa em 104,72 rad/s no eixo do motor.

![Figura 73. Scope de velocidade do eixo do motor, em rad/s. A referência está em amarelo e a resposta em azul.](figs/q4b_scope_real_ry.png){width=85%}

Na Figura 73, a velocidade aproxima-se da referência sem ultrapassá-la no ensaio. A acomodação em 0,8572 s atende ao limite de 4 s.

![Figura 74. Scope da tensão de armadura, em volts. Tempo em segundos.](figs/q4b_scope_real_u.png){width=85%}

O PI ajusta a tensão à medida que a velocidade aumenta (Figura 74). O pico de 54,11 V quantifica o esforço elétrico a confrontar com os limites do acionamento.

A Tabela 11 expressa a velocidade na coroa e o esforço elétrico nos terminais do motor.

Tabela 11. Regulação da velocidade na coroa.

| Indicador | Especificação | Simulink |
|---|---:|---:|
| Velocidade na coroa (rpm) | $25$ | $25$ |
| Erro estacionário analítico | $0$ | $0$ |
| Acomodação a 2% (s) | $\leq 4$ | $\text{0,8572}$ |
| Subida de 10% a 90% (s) | — | $\text{0,4528}$ |
| Sobressinal | — | $0\%$ |
| Pico de $\lvert V_a\rvert$ (V) | — | $\text{54,11}$ |

Os três polos são reais. A resposta é aperiódica na simulação, então não há um par oscilatório para medir $\zeta$.

## c) Movimento de abertura e fechamento com controle liga/desliga

Verifica-se se os relés comandam um ciclo completo de abertura e fechamento e mede-se a posição atingida após o corte da tensão.

O comando solicita abertura em $t=0$ e fechamento em $t=30\ \mathrm{s}$. Para abrir, o atuador recebe $+\text{54,105}\ \mathrm{V}$ até que o relé do sensor de abertura comute. Para fechar, recebe $-\text{54,105}\ \mathrm{V}$ até a comutação do outro relé. Em cada parada a tensão comandada vai a zero. O integrador de $k\omega_m$ fornece a posição angular e o ganho $a$ fornece a distância percorrida em arco.

~~~text
>> mdl = 'q4c_fimcurso'; load_system(mdl);
~~~

~~~text
>> in = Simulink.SimulationInput(mdl);
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Fim aberto'],'OnSwitchValue',num2str(pi/2,17));
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Fim aberto'],'OffSwitchValue',num2str(pi/2-1e-5,17));
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Fim fechado'],'OnSwitchValue','0');
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Fim fechado'],'OffSwitchValue','-1e-5');
~~~

~~~text
>> no_batente = sim(in);
~~~

~~~text
>> theta_c = no_batente.y.Data;
~~~

~~~text
>> t_c = no_batente.y.Time;
~~~

~~~text
>> extremos_nominais_graus = rad2deg([min(theta_c) max(theta_c)])

extremos_nominais_graus =

     -0.04065       90.041
~~~

~~~text
>> arco_nominal = [min(no_batente.arco_ponta.Data) max(no_batente.arco_ponta.Data)]

arco_nominal =

   -0.0021284       4.7145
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

![Figura 75. Command Window do MATLAB. Posições extremas e instantes de comutação dos fins de curso.](figs/cw_etapa_q4c.png){width=88%}

Na Figura 75, o ensaio com sensores nos batentes mede o avanço residual nos dois sentidos.

![Figura 76. Modelo do ciclo com os dois relés e registros de posição e tensão.](figs/q4c_simulink.png){width=100%}

Na Figura 76, cada relé observa uma extremidade do percurso e desliga o motor ao atingir o limiar correspondente. A posição angular resulta da integração da velocidade do motor após a redução de 1600:1.

![Figura 77. Posições angular e translacional e tensão ao longo do ciclo.](figs/q4c_ciclo.png){width=84%}

Na Figura 77, os trechos inclinados correspondem ao deslocamento do portão e os patamares à espera. A ponta percorre 4,7124 m em um quarto de volta de 90°.

![Figura 78. Scope de referência e posição em radianos. Tempo em segundos.](figs/q4c_scope_real_ry.png){width=85%}

O comando de fechamento entra aos 30 s (Figura 78). O portão retorna à vizinhança de zero depois de ter alcançado a abertura total.

![Figura 79. Scope de tensão de armadura durante o ciclo, em volts.](figs/q4c_scope_real_u.png){width=85%}

Na Figura 79, a inversão entre +54,105 V e −54,105 V estabelece o sentido do movimento. Os trechos de tensão nula separam o acionamento da parada.

## d) Antecipação dos sensores para compensar o avanço residual

Calcula-se a antecipação dos sensores necessária para compensar o movimento residual nos dois sentidos.

Após $V_a=0$, o estado eletromecânico $x_m=[i,\omega_m]^\mathsf{T}$ decai por $\dot x_m=A_m x_m$. Adota-se a condição anterior ao desligamento em regime. O movimento residual é

$$
\Delta\theta=k\int_0^\infty \omega_m(t)\,dt
=-k[\,0\ \ 1\,]A_m^{-1}x_m(0).
$$

A integração numérica e a expressão analítica dão $\Delta\theta=\text{0,00070947}\ \mathrm{rad}=\text{0,04065}^\circ$, ou $\text{2,128}\ \mathrm{mm}$ no arco da ponta. O sensor de abertura comuta a $\text{89,95935}^\circ$ e o de fechamento a $\text{0,04065}^\circ$. A transmissão por sem fim evita que um torque no portão retroacione o motor depois da parada. No mecanismo robô, o elemento móvel é o pneu. O ajuste protege o fim do percurso e os batentes.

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

   0.00070947
~~~

~~~text
>> delta_sim = k*trapz(tempo_freio,wf)

delta_sim =

   0.00070947
~~~

~~~text
>> delta_m = a*delta_theta

delta_m =

    0.0021284
~~~

~~~text
>> theta_abre = pi/2-delta_theta

theta_abre =

       1.5701
~~~

~~~text
>> theta_fecha = delta_theta

theta_fecha =

   0.00070947
~~~

~~~text
>> sensores_graus = rad2deg([theta_abre theta_fecha])

sensores_graus =

       89.959      0.04065
~~~

~~~text
>> ajustado = sim('q4c_fimcurso');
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

   1.0538e-12
~~~

~~~text
>> erros_terminais_graus = rad2deg([theta_pos_abertura-pi/2 theta_pos_fechamento])

erros_terminais_graus =

   3.3968e-12   6.0376e-11
~~~

~~~text
>> arco_ajustado = [min(ajustado.arco_ponta.Data) max(ajustado.arco_ponta.Data)]

arco_ajustado =

  -6.9947e-12       4.7124
~~~

~~~text
>> pico_tensao = max(abs(ajustado.u.Data))

pico_tensao =

       54.105
~~~

![Figura 80. Command Window do MATLAB. Deslocamento residual, antecipação dos sensores e erros terminais.](figs/cw_etapa_q4d.png){width=88%}

Na Figura 80, o ajuste compensa aproximadamente 2,128 mm de avanço residual no modelo nominal.

![Figura 81. Ampliação do movimento após a comutação nos dois batentes.](figs/q4d_batentes.png){width=84%}

Na Figura 81, com sensores nos batentes, a ponta avança mais 2,128 mm após o corte. Antecipar ambos os sensores por esse deslocamento corrige as duas posições terminais no modelo nominal.

A Tabela 12 compara as posições efetivamente atingidas depois que cessa o movimento.

Tabela 12. Efeito da antecipação dos fins de curso.

| Configuração | Posição após abrir | Posição após fechar | Arco máximo |
|---|---:|---:|---:|
| Sensores alinhados nos batentes | $\text{90,04065}^\circ$ | $-\text{0,04065}^\circ$ | $\text{4,7145}\ \mathrm{m}$ |
| Sensores antecipados | $\text{90,00000}^\circ$ | $\text{0,00000}^\circ$ | $\text{4,7124}\ \mathrm{m}$ |

O maior desvio terminal no ensaio ajustado foi de $\text{6,04}\times10^{-11}$ grau. A antecipação indicada corresponde ao deslocamento residual no modelo nominal.

## Conclusão da questão 4

O modelo do portão relacionou a rotação do motor ao deslocamento da ponta sob as hipóteses de rolamento sem deslizamento, eixo vertical e redução ideal. A relação de 1600:1 reduziu a inércia refletida para aproximadamente 0,0000528 kg·m². Com essa dinâmica, o PI levou a coroa a 25 rpm sem sobressinal e com acomodação em 0,8572 s. O resultado atende ao limite de 4 s com margem superior a 3 s no ensaio nominal.

A precisão de parada dependeu de um fenômeno diferente da regulação de velocidade. Mesmo com tensão comandada nula, o movimento residual acrescentou 2,128 mm ao percurso da ponta. A antecipação dos sensores em 0,04065° permitiu terminar o ciclo nas posições de 90° e 0° na precisão apresentada. A irreversibilidade admitida para o sem-fim mantém a posição após a parada. Para uma instalação real, seria necessário medir o avanço residual com diferentes cargas e condições de aderência. Um sensor antiesmagamento complementaria os fins de curso ao detectar obstáculos antes de o portão alcançar os batentes.

# Conclusão geral

O desempenho no domínio do tempo depende tanto da posição dos polos quanto das grandezas que o atuador precisa fornecer para seguir a referência. No motor de ímãs permanentes, a realimentação de corrente permitiu projetar a malha de velocidade com amortecimento de 0,707. O pré-filtro reduziu o pico de corrente de 121,00 A para 45,09 A porque suavizou a solicitação inicial de torque. O aumento no tempo de subida foi aceitável para o objetivo de reduzir o sobressinal. Para usar esse projeto em bancada, ainda seria necessário confrontar o esforço calculado com os limites elétricos do acionamento.

Nos reservatórios, o teste diário revelou uma restrição que o degrau local, por si só, não mostrava. A bomba pode levar a pressão a 12 mca quando há água suficiente, mas o consumo de 66,67 L/min excede a vazão de reposição de 43 L/min. A consequência aparece nos 11 bloqueios registrados em 24 h. Uma revisão da rede deveria começar pela perda de carga nas tubulações e conexões. Reduzir essa perda alteraria a potência necessária para fornecer água à pressão desejada.

Na planta de terceira ordem, o lugar das raízes permitiu relacionar o avanço de fase ao amortecimento e ao erro de regime. A realimentação de estados acrescentou a possibilidade de recuperar os estados a partir da saída medida e eliminar o erro constante com um integrador. A convergência observada depende do modelo usado pelo observador. A presença de ruído e de erros nos parâmetros seria uma condição relevante para comparar novamente as duas estratégias.

No portão, regular a velocidade e acertar a posição final exigiu ensaios distintos. A antecipação dos sensores compensou os 2,128 mm de avanço residual da ponta. Esse ajuste depende das hipóteses de aderência e atrito adotadas. A medição do percurso após o corte de tensão, nos dois sentidos, seria o ensaio apropriado para ajustar o mecanismo físico.

A Tabela 13 reúne os requisitos de projeto e identifica a condição em que o abastecimento pressurizado foi interrompido.

Tabela 13. Atendimento das especificações nas quatro questões.

| Questão e requisito | Resultado obtido | Avaliação |
|---|---|---|
| Q1 · Selecionar a realimentação de corrente e obter ζ = 0,707 e erro nulo na velocidade | Ganho de corrente 0,030760, ζ = 0,707 e erro estacionário analítico zero | ✔ Atendido |
| Q1 · Reduzir o sobressinal com pré-filtro | 23,40% sem filtro e 4,31% com filtro no degrau de 100 rad/s | ✔ Atendido |
| Q2a/b · Comutar a boia a 90% e 25%, com o mesmo consumo nas duas redes | Desligamento próximo de 978 s e religação após 7,442 e 25,969 dias | ✔ Atendido |
| Q2a/b · Aplicar o limiar de funcionamento do chuveiro de 3,5 mca | Chuveiro fechado nas duas redes por gravidade | ✔ Regra atendida |
| Q2c · Regular a pressão a 12 mca e proteger a entrada da bomba | 12 mca no ensaio local e nível mínimo de 0,15546 m no ensaio diário | ✔ Regulação local e proteção atendidas; sobrepressão na retomada após os bloqueios (ver Q2c) |
| Q2d · Avaliar o atendimento durante o consumo | Gravidade forneceu 0 L ao chuveiro. Com pressão, foram 5.771,5 L e houve interrupções | ✔ Comparação realizada. O fornecimento a 12 mca foi interrompido nos bloqueios |
| Q3a · ζ = 0,5 e erro de até 4% | ζ = 0,5 e erro de 0,868% | ✔ Atendido |
| Q3b · ζ = 0,707, erro estacionário nulo e observador 2 a 5 vezes mais rápido | ζ = 0,707, erro analítico zero e taxas de convergência 3,06 a 4,01 vezes maiores | ✔ Atendido |
| Q4b · Coroa a 25 rpm, erro estacionário nulo e acomodação em até 4 s | 25 rpm, erro analítico zero e acomodação em 0,8572 s | ✔ Atendido |
| Q4c/d · Completar o ciclo e ajustar os fins de curso | Posições finais de 90° e 0° na precisão exibida, com antecipação de 0,04065° | ✔ Atendido no modelo nominal |


\clearpage

# Apêndice B — Verificações numéricas

As transcrições a seguir documentam verificações independentes e comparações de implementação. Os resultados essenciais foram descritos no corpo da Questão 2.

## Solução por intervalos do balanço das caixas abertas

A propagação entre transições por exponencial de matriz produz $x_1(24\,\mathrm h)=\text{1,118247}\,\mathrm m$ e mínimo de $x_2=\text{2,551313}\,\mathrm m$.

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

## Previsão da religação da caixa hermética

A previsão numérica após o desligamento da boia dá religação em aproximadamente 25,969 dias.

~~~text
>> format long g
~~~

~~~text
>> limiares = [0.25 0.90]*H1

limiares =

         0.388644896289845          1.39912162664344
~~~

~~~text
>> mdl = 'q2b_fechada';
~~~

~~~text
>> zoom = sim(mdl,'StopTime','2000');
~~~

~~~text
>> t_zoom = zoom.u.Time;
~~~

~~~text
>> boia_zoom = zoom.u.Data>0;
~~~

~~~text
>> desliga_zoom_s = t_zoom(find(diff(boia_zoom)<0,1)+1)

desliga_zoom_s =

          978.370124167912
~~~

~~~text
>> estado = [zoom.y.Data(end);zoom.x2.Data(end)]; t_atual=t_zoom(end);
~~~

~~~text
>> retencao = @(v) max(0,h1+v(1)-H2-Pg(v(2)))/R1h;
~~~

~~~text
>> balanco = @(v,ut) [-retencao(v)/A1; (retencao(v)-ut*Pn(v(2)+Pg(v(2)),ut,0)/Rt)/A2];
~~~

~~~text
>> opcoes = odeset('RelTol',1e-8,'AbsTol',1e-10);
~~~

~~~text
>> while estado(1)>limiares(1) && t_atual<365*86400, inicio=7200*floor(t_atual/7200); ut=mod(t_atual,7200)<600; fim=inicio+600*ut+7200*(1-ut); sol=ode45(@(t,x) balanco(x,ut),[t_atual fim],estado,opcoes); estado=sol.y(:,end); if estado(1)<=limiares(1), t_atual=fzero(@(t) deval(sol,t,1)-limiares(1),[t_atual fim]); estado=deval(sol,t_atual); else, t_atual=fim; end; end
~~~

~~~text
>> estimativa_religa_s = t_atual

estimativa_religa_s =

          2243756.21320236
~~~

~~~text
>> estimativa_religa_dias = t_atual/86400

estimativa_religa_dias =

           25.969400615768
~~~

~~~text
>> nivel_estimado_religa = estado(1)

nivel_estimado_religa =

         0.388644896289845
~~~

~~~text
>> segunda = sim(mdl,'StopTime','2288632');
~~~

~~~text
>> t_segunda = segunda.u.Time;
~~~

~~~text
>> boia_segunda = segunda.u.Data>0;
~~~

~~~text
>> t_religa_fechada_s = t_segunda(find(diff(boia_segunda)>0,1)+1)

t_religa_fechada_s =

           2243737.9529958
~~~

## Comparação das realizações em blocos

As diferenças máximas e os volumes integrados estão resumidos no item Q2c do corpo do relatório.

~~~text
>> rmpath('simulink');
~~~

~~~text
>> antigo_dir = fullfile('simulink','comparacao','antes'); novo_dir = fullfile('simulink','comparacao','depois');
~~~

~~~text
>> format long g
~~~

~~~text
>> casos = {'q2a_boia','q2b_fechada'};
~~~

~~~text
>> for k=1:2, mdl=casos{k}; nomes={fullfile(antigo_dir,[mdl '.slx']),fullfile('simulink',[mdl '.slx'])}; resultados=cell(1,2); for i=1:2, if bdIsLoaded(mdl), close_system(mdl,0); end; load_system(nomes{i}); in=Simulink.SimulationInput(mdl); registros=find_system(mdl,'SearchDepth',1,'BlockType','ToWorkspace'); for j=1:numel(registros), in=in.setBlockParameter(registros{j},'SampleTime','1'); end; resultados{i}=sim(in); end; antigo_out=resultados{1}; novo_out=resultados{2}; erros{k}=[max(abs(antigo_out.y.Data-novo_out.y.Data)) max(abs(antigo_out.x2.Data-novo_out.x2.Data)) max(abs(antigo_out.q12.Data-novo_out.q12.Data)) max(abs(antigo_out.p_no.Data-novo_out.p_no.Data))]; assert(isequal(antigo_out.y.Time,novo_out.y.Time) && all(erros{k}<1e-6)); end
~~~

~~~text
>> erro_caixas_abertas = erros{1}

erro_caixas_abertas =

      1.66941183099567e-09      2.38843639976949e-07      3.51640264690113e-15      1.93876709797536e-07
~~~

~~~text
>> erro_caixa_hermetica = erros{2}

erro_caixa_hermetica =

      8.53005222012371e-10       9.8672142123668e-09      7.28512851020708e-14      4.40585202765575e-08
~~~

~~~text
>> amostras = numel(novo_out.y.Time)

amostras =

       86401
~~~

~~~text
>> if bdIsLoaded('q2c_bomba'), close_system('q2c_bomba',0); end;
~~~

~~~text
>> mdl = 'q2c_bomba';
~~~

~~~text
>> load_system(fullfile(antigo_dir,[mdl '.slx']));
~~~

~~~text
>> in = Simulink.SimulationInput(mdl);
~~~

~~~text
>> in = in.setModelParameter('StopTime','150','MaxStep','0.15');
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Comando torneira'],'Amplitude','0');
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Comando chuveiro'],'PhaseDelay','0');
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Comando chuveiro'],'PulseWidth','99');
~~~

~~~text
>> in = in.setBlockParameter([mdl '/Referencia'],'Before','11.5');
~~~

~~~text
>> ql = 11.5/Rc;
~~~

~~~text
>> x2l = fzero(@(x) x+Pg(x)-11.5*(1+R2h/Rc),[0 0.99*H2]);
~~~

~~~text
>> hl = Pg(x2l)-(h1+x1s-H2)+R1h*ql;
~~~

~~~text
>> wl = sqrt((hl+a2*ql^2)/a0);
~~~

~~~text
>> il = (rho*g*hl*ql/(eta*wl)+Bb*wl)/Kt;
~~~

~~~text
>> sub = [mdl '/Planta hidropneumatica'];
~~~

~~~text
>> in = in.setBlockParameter([sub '/Nivel caixa 2'],'InitialCondition',num2str(x2l,17));
~~~

~~~text
>> in = in.setBlockParameter([sub '/Vazao no cano 1'],'InitialCondition',num2str(ql,17));
~~~

~~~text
>> in = in.setBlockParameter([sub '/Rotacao da bomba'],'InitialCondition',num2str(wl,17));
~~~

~~~text
>> in = in.setBlockParameter([mdl '/PI de pressao/Integral'],'InitialCondition',num2str(wl-ws,17));
~~~

~~~text
>> in = in.setBlockParameter([mdl '/PI de velocidade/Integral'],'InitialCondition',num2str(il-is,17));
~~~

~~~text
>> antigo_local = sim(in);
~~~

~~~text
>> close_system(mdl,0);
~~~

~~~text
>> load_system(fullfile(novo_dir,[mdl '.slx']));
~~~

~~~text
>> novo_local = sim(in);
~~~

~~~text
>> degrau_antigo = stepinfo(antigo_local.y.Data-11.5,antigo_local.y.Time,0.5,'SettlingTimeThreshold',0.02)

degrau_antigo =

  struct with fields:

         RiseTime: 5.8171714042572
    TransientTime: 22.3651432430686
     SettlingTime: 22.3651432430686
      SettlingMin: 0.452532592483962
      SettlingMax: 0.529029305805157
        Overshoot: 5.80586116103134
       Undershoot: 3.5527136788005e-13
             Peak: 0.529029305805157
         PeakTime: 13.2181808434752
~~~

~~~text
>> degrau_novo = stepinfo(novo_local.y.Data-11.5,novo_local.y.Time,0.5,'SettlingTimeThreshold',0.02)

degrau_novo =

  struct with fields:

         RiseTime: 5.81717140437816
    TransientTime: 22.3651432428201
     SettlingTime: 22.3651432428201
      SettlingMin: 0.452532591974357
      SettlingMax: 0.529029305804034
        Overshoot: 5.80586116080681
       Undershoot: 3.5527136788005e-13
             Peak: 0.529029305804034
         PeakTime: 13.2181808189814
~~~

~~~text
>> dif_picos_A = max(novo_local.u.Data)-max(antigo_local.u.Data)

dif_picos_A =

     -2.02362571144477e-11
~~~

~~~text
>> close_system(mdl,0);
~~~

# Apêndice — Command Window do MATLAB

As capturas mostram trechos da execução no MATLAB R2024a. As transcrições completas dos comandos e resultados estão nas questões correspondentes.

## Questão 1 — Controle de velocidade do PMSM

![Figura 82. Ganho e polos obtidos com `rlocfind`, ganho integral e erro estacionário ao degrau.](figs/q1_command_window.png){width=16.2cm}

O ganho proporcional e o ganho integral determinam a resposta da malha de velocidade (Figura 82). O erro estacionário analítico verifica o rastreamento de uma referência constante.

## Questão 2 — Proteção da bomba pressurizadora

![Figura 83. Ensaio final com limites superiores: nível mínimo, bloqueios e volume em 24 h.](figs/q2_command_window.png){width=16.2cm}

Na Figura 83, a captura final confirma 11 bloqueios, nível mínimo de 0,15546 m e 5.771,5 L entregues ao chuveiro no ciclo limitado, conforme o log F1 e a Tabela 8.

# Apêndice — Command Window do MATLAB (continuação)

## Questão 3 — Compensador por LGR

![Figura 84. Ganho e polos do compensador, amortecimento e erro estacionário percentual.](figs/q3_command_window.png){width=16.2cm}

Na Figura 84, a condição de módulo fornece o ganho no ponto escolhido do LGR. A leitura conjunta do amortecimento e do erro estacionário permite verificar as duas exigências da Q3a.

## Questão 4 — Controle de velocidade do portão

![Figura 85. Velocidade final na coroa em rpm, tempo de acomodação em segundos e tensão máxima em volts.](figs/q4_command_window.png){width=16.2cm}

A rotação final na coroa verifica o rastreamento de 25 rpm (Figura 85). O tempo de acomodação permite confrontar o ensaio com o limite de 4 s.
