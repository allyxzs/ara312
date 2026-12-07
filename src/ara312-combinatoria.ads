--  Contagem em inteiros de 64 bits (Long_Long_Integer).
--  Toda multiplicação é checada: quando o resultado não cabe em
--  64 bits, levanta Constraint_Error com mensagem em português,
--  em vez de devolver um valor errado em silêncio.

package Ara312.Combinatoria is

   type Count_Array is array (Positive range <>) of Natural;

   function Fatorial (N : Natural) return Long_Long_Integer;
   --  N! . Aceita N até 20 (20! = 2_432_902_008_176_640_000).
   --  Levanta Constraint_Error para N > 20.

   function Permutacao (N : Natural) return Long_Long_Integer;
   --  P(n) = n! : maneiras de ordenar n objetos distintos.

   function Permutacao_Com_Repeticao
     (Total : Natural; Repeticoes : Count_Array) return Long_Long_Integer;
   --  n! / (n1! n2! ... nk!), com n1 + ... + nk = Total.
   --  Levanta Constraint_Error quando a soma das repetições não
   --  é igual a Total.

   function Arranjo (N, K : Natural) return Long_Long_Integer;
   --  A(n, k) = n! / (n - k)! : k objetos distintos escolhidos
   --  de n, com ordem. Levanta Constraint_Error quando K > N.

   function Arranjo_Com_Repeticao (N, K : Natural) return Long_Long_Integer;
   --  n^k : k posições, cada uma com n escolhas (ordem importa,
   --  repetição permitida).

   function Combinacao (N, K : Natural) return Long_Long_Integer;
   --  C(n, k) = n! / (k! (n - k)!) : k objetos de n, sem ordem.
   --  Levanta Constraint_Error quando K > N ou quando o resultado
   --  não cabe em 64 bits.

   function Combinacao_Com_Repeticao (N, K : Natural) return Long_Long_Integer;
   --  C(n + k - 1, k) : k objetos de n tipos, com repetição,
   --  sem ordem.

   function Potencia_Inteira (Base : Long_Long_Integer; Expoente : Natural)
     return Long_Long_Integer;
   --  Base**Expoente com checagem de overflow.

   function Principio_Multiplicativo (Opcoes : Count_Array)
     return Long_Long_Integer;
   --  Produto das quantidades de opções de cada etapa.

   function Principio_Aditivo (Opcoes : Count_Array)
     return Long_Long_Integer;
   --  Soma das quantidades de opções de eventos disjuntos.

   function Combinacao_Float (N, K : Natural) return Long_Float;
   --  C(n, k) calculado em Long_Float (para as distribuições de
   --  probabilidade, onde n pode ser maior que o limite de 64 bits
   --  do inteiro exato). Levanta Constraint_Error quando K > N.

   function MDC (A, B : Long_Long_Integer) return Long_Long_Integer;
   --  Máximo divisor comum (algoritmo de Euclides), para simplificar
   --  frações nas respostas.

end Ara312.Combinatoria;
