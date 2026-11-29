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

{{log:q0_parametros}}
