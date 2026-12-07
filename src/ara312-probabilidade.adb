with Ada.Numerics;
with Ada.Numerics.Long_Elementary_Functions;
with Ara312.Combinatoria;

package body Ara312.Probabilidade is

   use Ada.Numerics.Long_Elementary_Functions;
   use Ara312.Combinatoria;

   function Check_P (P : Long_Float) return Long_Float is
   begin
      if P < 0.0 or P > 1.0 then
         raise Constraint_Error with
           "A probabilidade precisa estar entre 0 e 1.";
      end if;
      return P;
   end Check_P;

   function Fatorial_Float (N : Natural) return Long_Float is
      Result : Long_Float := 1.0;
   begin
      for I in 2 .. N loop
         Result := Result * Long_Float (I);
      end loop;
      return Result;
   end Fatorial_Float;

   --  Binomial -----------------------------------------------------

   function Binomial_PMF (N, K : Natural; P : Long_Float) return Long_Float is
      Q : constant Long_Float := 1.0 - Check_P (P);
   begin
      if K > N then
         return 0.0;
      end if;
      return Combinacao_Float (N, K) * (P ** K) * (Q ** (N - K));
   end Binomial_PMF;

   function Binomial_CDF_Le (N, K : Natural; P : Long_Float) return Long_Float is
      Soma : Long_Float := 0.0;
      Limite : constant Natural := (if K > N then N else K);
   begin
      for I in 0 .. Limite loop
         Soma := Soma + Binomial_PMF (N, I, P);
      end loop;
      return Soma;
   end Binomial_CDF_Le;

   function Binomial_CDF_Ge (N, K : Natural; P : Long_Float) return Long_Float is
   begin
      if K = 0 then
         return 1.0;
      end if;
      return 1.0 - Binomial_CDF_Le (N, K - 1, P);
   end Binomial_CDF_Ge;

   function Binomial_Media (N : Natural; P : Long_Float) return Long_Float is
   begin
      return Long_Float (N) * Check_P (P);
   end Binomial_Media;

   function Binomial_Variancia (N : Natural; P : Long_Float) return Long_Float is
      Q : constant Long_Float := 1.0 - Check_P (P);
   begin
      return Long_Float (N) * P * Q;
   end Binomial_Variancia;

   --  Geométrica ---------------------------------------------------

   function Geometrica_PMF (K : Positive; P : Long_Float) return Long_Float is
   begin
      return ((1.0 - Check_P (P)) ** (K - 1)) * P;
   end Geometrica_PMF;

   function Geometrica_Media (P : Long_Float) return Long_Float is
   begin
      if Check_P (P) = 0.0 then
         raise Constraint_Error with
           "A probabilidade precisa ser maior que zero.";
      end if;
      return 1.0 / P;
   end Geometrica_Media;

   function Geometrica_Variancia (P : Long_Float) return Long_Float is
   begin
      if Check_P (P) = 0.0 then
         raise Constraint_Error with
           "A probabilidade precisa ser maior que zero.";
      end if;
      return (1.0 - P) / (P * P);
   end Geometrica_Variancia;

   --  Hipergeométrica ----------------------------------------------

   function Hipergeometrica_PMF
     (Total, Sucessos, Retiradas, K : Natural) return Long_Float
   is
   begin
      if Sucessos > Total or Retiradas > Total then
         raise Constraint_Error with
           "Os sucessos e as retiradas não podem passar do total.";
      end if;
      if K > Sucessos or Retiradas - K > Total - Sucessos then
         return 0.0;
      end if;
      return Combinacao_Float (Sucessos, K)
        * Combinacao_Float (Total - Sucessos, Retiradas - K)
        / Combinacao_Float (Total, Retiradas);
   end Hipergeometrica_PMF;

   --  Poisson ------------------------------------------------------

   function Poisson_PMF (Lambda : Long_Float; K : Natural) return Long_Float is
   begin
      if Lambda < 0.0 then
         raise Constraint_Error with
           "A taxa λ precisa ser maior ou igual a zero.";
      end if;
      return Exp (-Lambda) * (Lambda ** K) / Fatorial_Float (K);
   end Poisson_PMF;

   --  Normal padrão -------------------------------------------------

   function Normal_PDF (Z : Long_Float) return Long_Float is
   begin
      return Exp (-(Z * Z) / 2.0) / Sqrt (2.0 * Ada.Numerics.Pi);
   end Normal_PDF;

   function Normal_CDF (Z : Long_Float) return Long_Float is
      --  Aproximação de Abramowitz–Stegun para a CDF normal padrão.
      T : constant Long_Float := 1.0 / (1.0 + 0.2316419 * abs (Z));
      Poly_Erf : constant Long_Float :=
        T * (0.319381530 + T * (-0.356563782 +
             T * (1.781477937 + T * (-1.821255978 + T * 1.330274429))));
      Tail : constant Long_Float := Normal_PDF (Z) * Poly_Erf;
   begin
      if Z >= 0.0 then
         return 1.0 - Tail;
      else
         return Tail;
      end if;
   end Normal_CDF;

   function Normal_Intervalo (A, B : Long_Float) return Long_Float is
   begin
      if B < A then
         raise Constraint_Error with
           "O limite superior precisa ser maior que o inferior.";
      end if;
      return Normal_CDF (B) - Normal_CDF (A);
   end Normal_Intervalo;

   --  Uniforme discreta ---------------------------------------------

   function Uniforme_Discreta (N : Positive) return Long_Float is
   begin
      return 1.0 / Long_Float (N);
   end Uniforme_Discreta;

   --  Variável discreta em tabela ------------------------------------

   procedure Check_Tabela
     (Valores, Probabilidades : Float_Array)
   is
      Soma : Long_Float := 0.0;
   begin
      if Valores'Length /= Probabilidades'Length then
         raise Constraint_Error with
           "Precisa haver uma probabilidade para cada valor.";
      end if;
      for P of Probabilidades loop
         if P < 0.0 or P > 1.0 then
            raise Constraint_Error with
              "As probabilidades precisam estar entre 0 e 1.";
         end if;
         Soma := Soma + P;
      end loop;
      if abs (Soma - 1.0) > 0.000001 then
         raise Constraint_Error with
           "As probabilidades precisam somar 1.";
      end if;
   end Check_Tabela;

   function Valor_Esperado
     (Valores, Probabilidades : Float_Array) return Long_Float
   is
      Soma : Long_Float := 0.0;
   begin
      Check_Tabela (Valores, Probabilidades);
      for I in Valores'Range loop
         Soma := Soma + Valores (I) * Probabilidades (I - Valores'First + Probabilidades'First);
      end loop;
      return Soma;
   end Valor_Esperado;

   function Variancia_Discreta
     (Valores, Probabilidades : Float_Array) return Long_Float
   is
      Media : constant Long_Float := Valor_Esperado (Valores, Probabilidades);
      E2 : Long_Float := 0.0;
   begin
      for I in Valores'Range loop
         E2 := E2 + Valores (I) * Valores (I)
           * Probabilidades (I - Valores'First + Probabilidades'First);
      end loop;
      return E2 - Media * Media;
   end Variancia_Discreta;

   --  Paradoxo do aniversário ----------------------------------------

   function Aniversario (Pessoas : Positive) return Long_Float is
      Sem_Repeticao : Long_Float := 1.0;
   begin
      if Pessoas > 365 then
         return 1.0;
      end if;
      for I in 0 .. Pessoas - 1 loop
         Sem_Repeticao := Sem_Repeticao
           * Long_Float (365 - I) / 365.0;
      end loop;
      return 1.0 - Sem_Repeticao;
   end Aniversario;

   --  Problemas clássicos --------------------------------------------

   function Dados_Soma (Soma : Positive; Dados : Positive := 2)
     return Long_Float
   is
   begin
      if Dados = 1 then
         if Soma in 1 .. 6 then
            return 1.0 / 6.0;
         else
            return 0.0;
         end if;
      elsif Dados = 2 then
         if Soma < 2 or Soma > 12 then
            return 0.0;
         end if;
         --  Contagem de pares (a, b) com a + b = Soma: 6 - |7 - Soma|.
         return Long_Float (6 - abs (7 - Soma)) / 36.0;
      else
         raise Constraint_Error with
           "Só calculo a soma de 1 ou 2 dados.";
      end if;
   end Dados_Soma;

   function Moedas_Caras (Moedas, Caras : Natural) return Long_Float is
   begin
      return Binomial_PMF (Moedas, Caras, 0.5);
   end Moedas_Caras;

   function Cartas_Flush return Long_Float is
   begin
      --  4 naipes × C(13, 5) mãos de um só naipe, sobre C(52, 5).
      return 4.0 * Combinacao_Float (13, 5) / Combinacao_Float (52, 5);
   end Cartas_Flush;

   function Cartas_Par return Long_Float is
   begin
      --  Um par: escolhe o valor do par, 2 dos 4 naipes, 3 valores
      --  distintos dos 12 restantes e 1 naipe para cada um.
      return 13.0 * Combinacao_Float (4, 2) * Combinacao_Float (12, 3)
        * (4.0 ** 3) / Combinacao_Float (52, 5);
   end Cartas_Par;

   function Cartas_Dois_Pares return Long_Float is
   begin
      return Combinacao_Float (13, 2) * (Combinacao_Float (4, 2) ** 2)
        * 11.0 * 4.0 / Combinacao_Float (52, 5);
   end Cartas_Dois_Pares;

   function Cartas_Trinca return Long_Float is
   begin
      return 13.0 * Combinacao_Float (4, 3) * Combinacao_Float (12, 2)
        * (4.0 ** 2) / Combinacao_Float (52, 5);
   end Cartas_Trinca;

   function Cartas_Full_House return Long_Float is
   begin
      return 13.0 * Combinacao_Float (4, 3) * 12.0
        * Combinacao_Float (4, 2) / Combinacao_Float (52, 5);
   end Cartas_Full_House;

   function Cartas_Quadra return Long_Float is
   begin
      return 13.0 * 12.0 * 4.0 / Combinacao_Float (52, 5);
   end Cartas_Quadra;

   function Cartas_Straight return Long_Float is
   begin
      --  10 sequências × 4^5 naipes, menos os 40 straight flushes.
      return (10.0 * (4.0 ** 5) - 40.0) / Combinacao_Float (52, 5);
   end Cartas_Straight;

   --  Probabilidade básica --------------------------------------------

   function Probabilidade_Classica
     (Favoraveis, Possiveis : Long_Long_Integer) return Long_Float
   is
   begin
      if Possiveis <= 0 then
         raise Constraint_Error with
           "O número de casos possíveis precisa ser maior que zero.";
      end if;
      if Favoraveis < 0 or Favoraveis > Possiveis then
         raise Constraint_Error with
           "Os casos favoráveis precisam estar entre 0 e o total.";
      end if;
      return Long_Float (Favoraveis) / Long_Float (Possiveis);
   end Probabilidade_Classica;

   function Complementar (P : Long_Float) return Long_Float is
   begin
      return 1.0 - Check_P (P);
   end Complementar;

   function Uniao (PA, PB, P_Intersecao : Long_Float) return Long_Float is
   begin
      return Check_P (PA) + Check_P (PB) - Check_P (P_Intersecao);
   end Uniao;

   function Intersecao_Independentes (PA, PB : Long_Float) return Long_Float is
   begin
      return Check_P (PA) * Check_P (PB);
   end Intersecao_Independentes;

   function Condicional (P_Intersecao, PB : Long_Float) return Long_Float is
   begin
      if Check_P (PB) = 0.0 then
         raise Constraint_Error with
           "P(B) precisa ser maior que zero para condicionar.";
      end if;
      return P_Intersecao / PB;
   end Condicional;

   function Bayes (P_B_Dado_A, PA, PB : Long_Float) return Long_Float is
   begin
      if Check_P (PB) = 0.0 then
         raise Constraint_Error with
           "P(B) precisa ser maior que zero para aplicar Bayes.";
      end if;
      return Check_P (P_B_Dado_A) * Check_P (PA) / PB;
   end Bayes;

end Ara312.Probabilidade;
