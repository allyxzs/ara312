--  Testes do ARA 312 (harness próprio, sem dependências).
--  Compila com: make test

with Ada.Strings.Unbounded;
with Ada.Text_IO;
with Ara312.Agent;
with Ara312.Combinatoria;
with Ara312.Probabilidade;

procedure Test_Ara312 is

   use Ada.Strings.Unbounded;
   use Ada.Text_IO;
   use Ara312.Agent;
   use Ara312.Combinatoria;
   use Ara312.Probabilidade;

   Passed : Natural := 0;
   Failed : Natural := 0;

   procedure Check (Name : String; Condition : Boolean) is
   begin
      if Condition then
         Passed := Passed + 1;
         Put_Line ("ok - " & Name);
      else
         Failed := Failed + 1;
         Put_Line ("FALHOU - " & Name);
      end if;
   end Check;

   function Close (A, B : Long_Float; Tol : Long_Float := 0.0000001)
     return Boolean
   is
   begin
      return abs (A - B) <= Tol;
   end Close;

   function Answer (Prompt : String) return String is
   begin
      return To_String (Solve (Prompt).Answer);
   end Answer;

   function Has_Answer (Prompt, Sub : String) return Boolean is
   begin
      for I in 1 .. Answer (Prompt)'Length - Sub'Length + 1 loop
         if Answer (Prompt) (I .. I + Sub'Length - 1) = Sub then
            return True;
         end if;
      end loop;
      return False;
   end Has_Answer;

begin
   Put_Line ("ARA 312 — testes");

   --  Combinatória (motor)
   Check ("0! = 1", Fatorial (0) = 1);
   Check ("5! = 120", Fatorial (5) = 120);
   Check ("20! = 2432902008176640000",
          Fatorial (20) = 2_432_902_008_176_640_000);
   Check ("permutação de 5 = 120", Permutacao (5) = 120);
   Check ("permutação com repetição 10; 3,3,4 = 4200",
          Permutacao_Com_Repeticao (10, (3, 3, 4)) = 4200);
   Check ("arranjo A(10,3) = 720", Arranjo (10, 3) = 720);
   Check ("arranjo com repetição 5^3 = 125",
          Arranjo_Com_Repeticao (5, 3) = 125);
   Check ("combinação C(10,3) = 120", Combinacao (10, 3) = 120);
   Check ("combinação C(52,5) = 2598960", Combinacao (52, 5) = 2_598_960);
   Check ("combinação com repetição C(14,3) = 364",
          Combinacao_Com_Repeticao (12, 3) = 364);
   Check ("princípio multiplicativo 3·4·5 = 60",
          Principio_Multiplicativo ((3, 4, 5)) = 60);
   Check ("princípio aditivo 3+4+5 = 12",
          Principio_Aditivo ((3, 4, 5)) = 12);
   Check ("MDC(48, 180) = 12", MDC (48, 180) = 12);
   Check ("C(10,3) float = 120.0",
          Close (Combinacao_Float (10, 3), 120.0));

   --  Probabilidade (motor)
   Check ("binomial P(X=5) n=10 p=0.5 = 0.24609375",
          Close (Binomial_PMF (10, 5, 0.5), 0.24609375));
   Check ("binomial P(X<=5) n=10 p=0.5 = 0.623046875",
          Close (Binomial_CDF_Le (10, 5, 0.5), 0.623046875));
   Check ("binomial P(X>=8) n=10 p=0.5 = 0.0546875",
          Close (Binomial_CDF_Ge (10, 8, 0.5), 0.0546875));
   Check ("binomial média 10·0.5 = 5.0",
          Close (Binomial_Media (10, 0.5), 5.0));
   Check ("binomial variância 10·0.5·0.5 = 2.5",
          Close (Binomial_Variancia (10, 0.5), 2.5));
   Check ("geométrica P(X=4) p=0.3 = 0.1029",
          Close (Geometrica_PMF (4, 0.3), 0.1029));
   Check ("geométrica média 1/0.3",
          Close (Geometrica_Media (0.3), 1.0 / 0.3));
   Check ("hipergeométrica N=50 K=10 n=5 k=2 ≈ 0.2098397176",
          Close (Hipergeometrica_PMF (50, 10, 5, 2), 0.2098397176));
   Check ("poisson λ=3 k=2 ≈ 0.2240418077",
          Close (Poisson_PMF (3.0, 2), 0.2240418077));
   Check ("poisson λ=2 k=0 ≈ 0.1353352832",
          Close (Poisson_PMF (2.0, 0), 0.1353352832));
   Check ("normal CDF(1.96) ≈ 0.9750021",
          Close (Normal_CDF (1.96), 0.9750021, 0.000001));
   Check ("normal CDF(0) = 0.5", Close (Normal_CDF (0.0), 0.5));
   Check ("normal P(-1<=Z<=1) ≈ 0.6826894921",
          Close (Normal_Intervalo (-1.0, 1.0), 0.6826894921, 0.000001));
   Check ("uniforme 6 valores = 1/6",
          Close (Uniforme_Discreta (6), 1.0 / 6.0));
   Check ("valor esperado [1,2,3] p [.2,.5,.3] = 2.1",
          Close (Valor_Esperado ((1.0, 2.0, 3.0), (0.2, 0.5, 0.3)), 2.1));
   Check ("variância [1,2,3] p [.2,.5,.3] = 0.49",
          Close (Variancia_Discreta ((1.0, 2.0, 3.0), (0.2, 0.5, 0.3)),
                 0.49));
   Check ("aniversário 23 pessoas ≈ 0.5072972343",
          Close (Aniversario (23), 0.5072972343, 0.000001));
   Check ("aniversário 365 pessoas = 1.0",
          Close (Aniversario (365), 1.0));
   Check ("soma 7 em 2 dados = 1/6",
          Close (Dados_Soma (7, 2), 1.0 / 6.0));
   Check ("3 caras em 5 moedas = 0.3125",
          Close (Moedas_Caras (5, 3), 0.3125));
   Check ("flush ≈ 0.0019807923",
          Close (Cartas_Flush, 0.0019807923, 0.000001));
   Check ("um par ≈ 0.4225690276",
          Close (Cartas_Par, 0.4225690276, 0.000001));
   Check ("dois pares ≈ 0.0475390156",
          Close (Cartas_Dois_Pares, 0.0475390156, 0.000001));
   Check ("trinca ≈ 0.0211284514",
          Close (Cartas_Trinca, 0.0211284514, 0.000001));
   Check ("full house ≈ 0.0014405762",
          Close (Cartas_Full_House, 0.0014405762, 0.000001));
   Check ("quadra ≈ 0.0002400960",
          Close (Cartas_Quadra, 0.0002400960, 0.000001));
   Check ("straight ≈ 0.0039246468",
          Close (Cartas_Straight, 0.0039246468, 0.000001));
   Check ("clássica 3/12 = 0.25",
          Close (Probabilidade_Classica (3, 12), 0.25));
   Check ("complementar de 0.3 = 0.7",
          Close (Complementar (0.3), 0.7));
   Check ("união 0.5+0.4-0.2 = 0.7",
          Close (Uniao (0.5, 0.4, 0.2), 0.7));
   Check ("interseção independentes 0.5·0.4 = 0.2",
          Close (Intersecao_Independentes (0.5, 0.4), 0.2));
   Check ("condicional 0.2/0.5 = 0.4",
          Close (Condicional (0.2, 0.5), 0.4));
   Check ("bayes 0.9·0.1/0.2 = 0.45",
          Close (Bayes (0.9, 0.1, 0.2), 0.45));

   --  Agente de ponta a ponta
   Check ("agente: fatorial de 5 = 120",
          Answer ("fatorial de 5") = "120");
   Check ("agente: combinação de 10 tomados 3 a 3 = 120",
          Answer ("combinação de 10 tomados 3 a 3") = "120");
   Check ("agente: C(10,3) = 120", Answer ("C(10,3)") = "120");
   Check ("agente: permutação de 5 = 120",
          Answer ("permutação de 5") = "120");
   Check ("agente: arranjo de 10 tomados 3 a 3 = 720",
          Answer ("arranjo de 10 tomados 3 a 3") = "720");
   Check ("agente: binomial n=10 p=0,5 P(X=5) = 0,24609375",
          Has_Answer ("binomial n=10 p=0,5 P(X=5)", "0,24609375"));
   Check ("agente: aniversário com 23 pessoas ≈ 0,5072972343",
          Has_Answer ("aniversário com 23 pessoas", "0,5072972343"));
   Check ("agente: soma 7 em 2 dados = 1/6",
          Has_Answer ("probabilidade de soma 7 em 2 dados", "1/6"));
   Check ("agente: normal de 1,96 ≈ 0,9750021",
          Has_Answer ("probabilidade normal de 1,96", "0,9750021"));
   Check ("agente: senha de 4 dígitos = 10000 senhas",
          Has_Answer ("senha de 4 dígitos", "10000"));
   Check ("agente: flush ≈ 0,0019807923",
          Has_Answer ("flush em 5 cartas", "0,0019807923"));
   Check ("agente: valor esperado = 2,1",
          Has_Answer ("valor esperado valores 1, 2, 3 com probabilidades "
                      & "0,2, 0,5, 0,3", "2,1"));

   --  Formatação
   Check ("formata 0.24609375 com vírgula",
          Format_Float (0.24609375) = "0,24609375");
   Check ("formata 1/6 com 10 casas",
          Format_Float (1.0 / 6.0) = "0,1666666667");
   Check ("formata 2.5 sem zeros extras", Format_Float (2.5) = "2,5");
   Check ("formata 0 como 0", Format_Float (0.0) = "0");

   Put_Line ("");
   Put_Line ("ARA 312 — " & Natural'Image (Passed) & " passaram, "
             & Natural'Image (Failed) & " falharam.");
   if Failed > 0 then
      raise Program_Error with "Testes falharam.";
   end if;
end Test_Ara312;
