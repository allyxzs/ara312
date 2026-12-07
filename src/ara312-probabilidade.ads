--  Probabilidade em Long_Float: distribuições, valor esperado,
--  paradoxo do aniversário e problemas clássicos (dados, moedas,
--  cartas, urnas). Probabilidades são números entre 0 e 1.

package Ara312.Probabilidade is

   type Float_Array is array (Positive range <>) of Long_Float;

   --  Binomial -----------------------------------------------------
   function Binomial_PMF (N, K : Natural; P : Long_Float) return Long_Float;
   --  P(X = k) = C(n, k) p^k (1 - p)^(n - k).

   function Binomial_CDF_Le (N, K : Natural; P : Long_Float) return Long_Float;
   --  P(X <= k).

   function Binomial_CDF_Ge (N, K : Natural; P : Long_Float) return Long_Float;
   --  P(X >= k).

   function Binomial_Media (N : Natural; P : Long_Float) return Long_Float;
   --  E[X] = n p.

   function Binomial_Variancia (N : Natural; P : Long_Float) return Long_Float;
   --  Var(X) = n p (1 - p).

   --  Geométrica ---------------------------------------------------
   function Geometrica_PMF (K : Positive; P : Long_Float) return Long_Float;
   --  P(X = k) = (1 - p)^(k - 1) p, com k = 1, 2, ...

   function Geometrica_Media (P : Long_Float) return Long_Float;
   --  E[X] = 1 / p.

   function Geometrica_Variancia (P : Long_Float) return Long_Float;
   --  Var(X) = (1 - p) / p².

   --  Hipergeométrica ----------------------------------------------
   function Hipergeometrica_PMF
     (Total, Sucessos, Retiradas, K : Natural) return Long_Float;
   --  P(X = k) = C(K, k) C(N - K, n - k) / C(N, n).

   --  Poisson ------------------------------------------------------
   function Poisson_PMF (Lambda : Long_Float; K : Natural) return Long_Float;
   --  P(X = k) = e^(-λ) λ^k / k! . Média e variância iguais a λ.

   --  Normal padrão -------------------------------------------------
   function Normal_PDF (Z : Long_Float) return Long_Float;
   --  Densidade φ(z) = e^(-z²/2) / sqrt(2π).

   function Normal_CDF (Z : Long_Float) return Long_Float;
   --  P(Z <= z), aproximação de Abramowitz–Stegun (erro < 1,5e-7).

   function Normal_Intervalo (A, B : Long_Float) return Long_Float;
   --  P(a <= Z <= b) = Φ(b) - Φ(a).

   --  Uniforme discreta ---------------------------------------------
   function Uniforme_Discreta (N : Positive) return Long_Float;
   --  P = 1 / n para cada um dos n valores igualmente prováveis.

   --  Variável discreta em tabela ------------------------------------
   function Valor_Esperado
     (Valores, Probabilidades : Float_Array) return Long_Float;
   --  E[X] = Σ x_i p_i. As probabilidades precisam somar 1.

   function Variancia_Discreta
     (Valores, Probabilidades : Float_Array) return Long_Float;
   --  Var(X) = E[X²] - (E[X])².

   --  Paradoxo do aniversário ----------------------------------------
   function Aniversario (Pessoas : Positive) return Long_Float;
   --  Probabilidade de ao menos duas pessoas no grupo compartilharem
   --  o aniversário (ano de 365 dias).

   --  Problemas clássicos --------------------------------------------
   function Dados_Soma (Soma : Positive; Dados : Positive := 2)
     return Long_Float;
   --  Probabilidade de a soma de `Dados` dados de 6 faces ser `Soma`.
   --  Suporta 1 ou 2 dados.

   function Moedas_Caras (Moedas, Caras : Natural) return Long_Float;
   --  P(k caras em n moedas justas) = binomial(n, k, 0.5).

   --  Mãos de 5 cartas de um baralho de 52 (flush conta incluindo
   --  o straight flush; straight exclui o straight flush).
   function Cartas_Flush return Long_Float;
   function Cartas_Par return Long_Float;
   function Cartas_Dois_Pares return Long_Float;
   function Cartas_Trinca return Long_Float;
   function Cartas_Full_House return Long_Float;
   function Cartas_Quadra return Long_Float;
   function Cartas_Straight return Long_Float;

   --  Probabilidade básica --------------------------------------------
   function Probabilidade_Classica
     (Favoraveis, Possiveis : Long_Long_Integer) return Long_Float;
   --  P(A) = casos favoráveis / casos possíveis.

   function Complementar (P : Long_Float) return Long_Float;
   --  P(não A) = 1 - P(A).

   function Uniao (PA, PB, P_Intersecao : Long_Float) return Long_Float;
   --  P(A ∪ B) = P(A) + P(B) - P(A ∩ B).

   function Intersecao_Independentes (PA, PB : Long_Float) return Long_Float;
   --  P(A ∩ B) = P(A) P(B), para eventos independentes.

   function Condicional (P_Intersecao, PB : Long_Float) return Long_Float;
   --  P(A | B) = P(A ∩ B) / P(B).

   function Bayes (P_B_Dado_A, PA, PB : Long_Float) return Long_Float;
   --  P(A | B) = P(B | A) P(A) / P(B).

end Ara312.Probabilidade;
