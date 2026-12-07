<p align="center">
  <img src="assets/logo.png" alt="ARA 312" width="180">
</p>

<h1 align="center">ARA 312</h1>

<p align="center"><strong>Um agente com uma função específica: combinatória e probabilidade em Ada, passo a passo.</strong></p>

<p align="center">
  <a href="https://github.com/allyxzs/ara312/blob/main/LICENSE"><img alt="Licença MIT" src="https://img.shields.io/badge/licen%C3%A7a-MIT-6366f1"></a>
  <img alt="Ada" src="https://img.shields.io/badge/linguagem-Ada-ec4899">
  <img alt="Testes" src="https://img.shields.io/badge/testes-63%2F63-fbbf24">
</p>

<p align="center">
  <img src="assets/banner.png" alt="ARA 312 — combinatória e probabilidade em Ada">
</p>

---

## O que é

O **ARA 312** é um agente em **Ada puro** (só a biblioteca padrão, compilado com GNAT) que resolve problemas de **combinatória e probabilidade** a partir de pedidos em português. Você pergunta em linguagem natural — "combinação de 10 tomados 3 a 3", "aniversário com 23 pessoas" — e recebe o resultado com **passo a passo** e a fórmula em **LaTeX**.

Funciona de três jeitos: **pergunta única** na linha de comando, **modo conversa** e **interface web local** (porta 3120).

## Demonstração

<p align="center">
  <img src="assets/demo.gif" alt="Demonstração do ARA 312">
</p>

## Exemplos

```bash
$ ara312 "combinação de 10 tomados 3 a 3"
ARA 312 · Combinação
  Entrada  : C(10, 3)
  Resultado: 120
  Passo a passo:
    1. A ordem não importa: C(n, k) = n! / (k! (n - k)!).
    2. C(10, 3) = 120.
  LaTeX    : \binom{10}{3} = 120
```

```bash
$ ara312 "binomial n=10 p=0,5 P(X=5)"
ARA 312 · Binomial — P(X = k)
  Entrada  : n = 10, p = 0,5, k = 5
  Resultado: 0,24609375
  Passo a passo:
    1. P(X = k) = C(n, k) p^k (1 - p)^(n - k).
    2. C(10, 5) = 252.
    3. P(X = 5) = 0,24609375.
  LaTeX    : P(X = 5) = 0,24609375
```

```bash
$ ara312 "aniversário com 23 pessoas"
ARA 312 · Paradoxo do aniversário
  Entrada  : 23 pessoas
  Resultado: 0,5072972343
  Passo a passo:
    1. Calculo a chance de ninguém repetir o aniversário:
    2. P(ninguém repete) = 365/365 · 364/365 · ... · 343/365.
    3. P(ao menos dois repetem) = 1 - P(ninguém repete) = 0,5072972343.
  LaTeX    : P = 0,5072972343
```

| Pedido | Resultado |
|---|---|
| `combinação de 10 tomados 3 a 3` | `120` |
| `permutação de 5` | `120` |
| `fatorial de 20` | `2432902008176640000` |
| `arranjo de 10 tomados 3 a 3` | `720` |
| `combinação com repetição de 12 tomados 3` | `364` |
| `permutação com repetição de 10 com 3, 3 e 4` | `4200` |
| `princípio multiplicativo 3, 4 e 5` | `60` |
| `binomial n=10 p=0,5 P(X=5)` | `0,24609375` |
| `binomial n=10 p=0,5 P(X<=5)` | `0,623046875` |
| `binomial n=10 p=0,5 P(X>=8)` | `0,0546875` |
| `binomial n=10 p=0,5 média` | `5` |
| `binomial n=10 p=0,5 variância` | `2,5` |
| `geométrica p=0,3 P(X=4)` | `0,1029` |
| `hipergeométrica N=50 K=10 n=5 k=2` | `0,2098397176` |
| `poisson λ=3 P(X=2)` | `0,2240418077` |
| `probabilidade normal de 1,96` | `0,9750021748` |
| `normal entre -1 e 1` | `0,6826894809` |
| `valor esperado valores 1, 2, 3 com probabilidades 0,2, 0,5, 0,3` | `2,1` |
| `variância valores 1, 2, 3 com probabilidades 0,2, 0,5, 0,3` | `0,49` |
| `aniversário com 23 pessoas` | `0,5072972343` |
| `probabilidade de soma 7 em 2 dados` | `1/6 ≈ 0,1666666667` |
| `probabilidade de 3 caras em 5 moedas` | `0,3125` |
| `flush em 5 cartas` | `0,0019807923` |
| `par em 5 cartas` | `0,4225690276` |
| `dois pares em 5 cartas` | `0,0475390156` |
| `trinca em 5 cartas` | `0,0211284514` |
| `full house em 5 cartas` | `0,0014405762` |
| `quadra em 5 cartas` | `0,000240096` |
| `straight em 5 cartas` | `0,0039246468` |
| `urna com 5 vermelhas e 3 brancas, retirar 2 bolas, probabilidade de 2 vermelhas` | `0,3571428571` |
| `senha de 4 dígitos` | `10000 senhas` |
| `senha de 4 dígitos distintos` | `5040 senhas` |
| `união com P(A) 0,5, P(B) 0,4 e interseção 0,2` | `0,7` |
| `bayes com P(B|A) 0,9, P(A) 0,1 e P(B) 0,2` | `0,45` |

## O que ele resolve

### Contagem (combinatória)

- **Fatorial** `n!` — com `Long_Long_Integer` e erro claro em português quando o valor não cabe em 64 bits (só até `20!`).
- **Permutações** simples e **com repetição** (`10! / (3! · 3! · 4!) = 4200`).
- **Arranjos** simples e **com repetição**.
- **Combinações** simples e **com repetição** — a divisão é feita antes da multiplicação para os intermediários não estourarem.
- **Princípio multiplicativo e aditivo**, explicados no passo a passo.

### Probabilidade

- **Clássica**: `P(A) = casos favoráveis / casos possíveis`, com fração simplificada (ex.: `1/6`).
- **Complementar**, **união** `P(A∪B)`, **interseção de eventos independentes**, **probabilidade condicional** e **teorema de Bayes**.

### Distribuições

- **Binomial**: `P(X = k)`, `P(X ≤ k)`, `P(X ≥ k)`, média e variância.
- **Geométrica**, **hipergeométrica**, **Poisson**, **normal** e **uniforme discreta**.
- A CDF normal usa a aproximação de **Abramowitz–Stegun** (erro menor que `1,5 × 10⁻⁷`).

<p align="center">
  <img src="assets/screenshot-stats.png" alt="Distribuição binomial n=10, p=0,5" width="700">
</p>

### Valor esperado e variância

Para uma variável discreta dada por tabela de valores e probabilidades:

```bash
$ ara312 "valor esperado valores 1, 2, 3 com probabilidades 0,2, 0,5, 0,3"
  Resultado: 2,1
```

### Paradoxo do aniversário

```bash
$ ara312 "aniversário com 23 pessoas"
  Resultado: 0,5072972343
```

Com 23 pessoas já há mais de 50% de chance de ao menos duas compartilharem o aniversário.

### Problemas clássicos

- **Dados**: probabilidade de uma soma em 1 ou 2 dados.
- **Moedas**: probabilidade de k caras em n lançamentos.
- **Cartas**: par, dois pares, trinca, straight, flush, full house e quadra em 5 cartas de um baralho de 52.
- **Urnas**: bolas de cores diferentes retiradas sem reposição.
- **Senhas**: quantas senhas de n dígitos existem, com ou sem repetição.

## Interface web

```bash
make
./bin/ara312 --serve
```

Abra <http://127.0.0.1:3120> no navegador. A API aceita JSON:

```bash
curl -X POST http://127.0.0.1:3120/api/solve \
  -H 'Content-Type: application/json' \
  -d '{"prompt": "combinação de 10 tomados 3 a 3"}'
```

```json
{"operation":"Combinação","result":"120","latex":"\\binom{10}{3} = 120","steps":["A ordem não importa: C(n, k) = n! / (k! (n - k)!).","C(10, 3) = 120."]}
```

<p align="center">
  <img src="assets/screenshot-web.png" alt="Interface web do ARA 312" width="700">
</p>

## Linha de comando

<p align="center">
  <img src="assets/screenshot-cli.png" alt="ARA 312 no terminal" width="700">
</p>

```bash
# Pergunta única
./bin/ara312 "combinação de 10 tomados 3 a 3"

# Modo conversa (digite "sair" para encerrar)
./bin/ara312

# Servidor web na porta 3120
./bin/ara312 --serve
```

Você pode escrever os números com vírgula (`0,5`) ou ponto (`0.5`), e usar tanto `P(X=5)` quanto `P(X = 5)`. Os resultados usam até 10 casas decimais, com vírgula, e nunca notação científica.

## Como instalar e rodar

Pré-requisitos: **GNAT 13** (ou mais recente) e `make`.

```bash
make          # compila o projeto (bin/ara312)
make test     # roda os testes
make clean    # remove bin/ e obj/
```

No Ubuntu/Debian, instale o GNAT com:

```bash
sudo apt install gnat
```

## Testes

```bash
$ make test
ARA 312 —  63 passaram,  0 falharam.
```

Os 63 testes cobrem o motor de combinatória (fatorial, permutações, arranjos, combinações, com e sem repetição), o motor de probabilidade (todas as distribuições, valor esperado, aniversário, dados, moedas, cartas e urnas), o agente de ponta a ponta e a formatação dos números.

## Exemplos prontos

```bash
sh examples/exemplos.sh
```

## Estrutura do projeto

```
ara-312/
├── src/
│   ├── ara312.ads                  # pacote raiz
│   ├── ara312-combinatoria.ads/.adb  # fatorial, permutações, arranjos, combinações
│   ├── ara312-probabilidade.ads/.adb # distribuições, valor esperado, clássicos
│   ├── ara312-agent.ads/.adb       # parser em português + passo a passo + LaTeX
│   ├── ara312-cli.ads/.adb         # CLI: pergunta única, conversa, --serve
│   ├── ara312-web.ads/.adb         # servidor HTTP (GNAT.Sockets, porta 3120)
│   └── ara312_main.adb             # ponto de entrada
├── tests/
│   └── test_ara312.adb             # 63 testes
├── examples/
│   └── exemplos.sh                 # exemplos de uso
├── tools/
│   └── generate_assets.py          # gera logo, banner, prints e GIF
├── assets/
│   ├── logo.png  logo.svg  banner.png
│   ├── screenshot-web.png  screenshot-cli.png  screenshot-stats.png
│   └── demo.gif
├── Makefile
├── README.md
├── LICENSE
└── CHANGELOG.md
```

## Limites conhecidos

- O fatorial cabe até `20!` em 64 bits; acima disso o agente avisa em português em vez de estourar silenciosamente.
- A CDF normal é uma aproximação (Abramowitz–Stegun), exata até a 7ª casa decimal.
- As probabilidades de cartas consideram uma mão de 5 cartas de um baralho de 52, sem reposição.

## Licença

MIT — veja [LICENSE](LICENSE). © 2026 allyxzs.

---

<p align="center">ARA 312 · combinatória e probabilidade em Ada · feito por <a href="https://github.com/allyxzs">allyxzs</a></p>
