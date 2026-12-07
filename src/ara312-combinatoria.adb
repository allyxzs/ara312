with Ada.Strings.Fixed;

package body Ara312.Combinatoria is

   function Num (N : Natural) return String is
   begin
      return Ada.Strings.Fixed.Trim (Natural'Image (N), Ada.Strings.Both);
   end Num;

   --  Todos os chamadores passam valores não negativos.
   function Mult_Checada (A, B : Long_Long_Integer) return Long_Long_Integer is
   begin
      if A < 0 or B < 0 then
         raise Constraint_Error with
           "Valores negativos não são esperados em contagem.";
      end if;
      if A /= 0 and then B > Long_Long_Integer'Last / A then
         raise Constraint_Error with
           "Resultado grande demais: não cabe em um inteiro de 64 bits.";
      end if;
      return A * B;
   end Mult_Checada;

   function Fatorial (N : Natural) return Long_Long_Integer is
      Result : Long_Long_Integer := 1;
   begin
      if N > 20 then
         raise Constraint_Error with
           "Fatorial de " & Num (N)
           & " é grande demais: só cabe até 20! em 64 bits.";
      end if;
      for I in 2 .. N loop
         Result := Mult_Checada (Result, Long_Long_Integer (I));
      end loop;
      return Result;
   end Fatorial;

   function Permutacao (N : Natural) return Long_Long_Integer is
   begin
      return Fatorial (N);
   end Permutacao;

   function Permutacao_Com_Repeticao
     (Total : Natural; Repeticoes : Count_Array) return Long_Long_Integer
   is
      Soma : Natural := 0;
      Result : Long_Long_Integer := Fatorial (Total);
   begin
      for R of Repeticoes loop
         Soma := Soma + R;
      end loop;
      if Soma /= Total then
         raise Constraint_Error with
           "A soma das repetições precisa ser igual ao total de objetos.";
      end if;
      for R of Repeticoes loop
         Result := Result / Fatorial (R);
      end loop;
      return Result;
   end Permutacao_Com_Repeticao;

   function Arranjo (N, K : Natural) return Long_Long_Integer is
      Result : Long_Long_Integer := 1;
   begin
      if K > N then
         raise Constraint_Error with
           "Não dá para escolher " & Num (K)
           & " objetos de " & Num (N) & ".";
      end if;
      for I in 0 .. K - 1 loop
         Result := Mult_Checada (Result, Long_Long_Integer (N - I));
      end loop;
      return Result;
   end Arranjo;

   function Potencia_Inteira (Base : Long_Long_Integer; Expoente : Natural)
     return Long_Long_Integer
   is
      Result : Long_Long_Integer := 1;
   begin
      for I in 1 .. Expoente loop
         Result := Mult_Checada (Result, Base);
      end loop;
      return Result;
   end Potencia_Inteira;

   function Arranjo_Com_Repeticao (N, K : Natural) return Long_Long_Integer is
   begin
      return Potencia_Inteira (Long_Long_Integer (N), K);
   end Arranjo_Com_Repeticao;

   function Combinacao (N, K : Natural) return Long_Long_Integer is
      Menor : Natural;
      Result : Long_Long_Integer := 1;
   begin
      if K > N then
         raise Constraint_Error with
           "Não dá para escolher " & Num (K)
           & " objetos de " & Num (N) & ".";
      end if;
      --  Usa k ou n-k, o menor, para manter os números pequenos.
      Menor := (if K < N - K then K else N - K);
      for I in 1 .. Menor loop
         --  Divide antes de multiplicar sempre que for exato, para
         --  o intermediário ficar o menor possível.
         if Result mod Long_Long_Integer (I) = 0 then
            Result := Mult_Checada (Result / Long_Long_Integer (I),
                                    Long_Long_Integer (N - Menor + I));
         else
            Result := Mult_Checada (Result,
                                    Long_Long_Integer (N - Menor + I))
                      / Long_Long_Integer (I);
         end if;
      end loop;
      return Result;
   end Combinacao;

   function Combinacao_Com_Repeticao (N, K : Natural) return Long_Long_Integer is
   begin
      if N = 0 then
         raise Constraint_Error with
           "Precisa haver ao menos um tipo de objeto.";
      end if;
      return Combinacao (N + K - 1, K);
   end Combinacao_Com_Repeticao;

   function Principio_Multiplicativo (Opcoes : Count_Array)
     return Long_Long_Integer
   is
      Result : Long_Long_Integer := 1;
   begin
      for O of Opcoes loop
         Result := Mult_Checada (Result, Long_Long_Integer (O));
      end loop;
      return Result;
   end Principio_Multiplicativo;

   function Principio_Aditivo (Opcoes : Count_Array)
     return Long_Long_Integer
   is
      Result : Long_Long_Integer := 0;
   begin
      for O of Opcoes loop
         Result := Result + Long_Long_Integer (O);
      end loop;
      return Result;
   end Principio_Aditivo;

   function Combinacao_Float (N, K : Natural) return Long_Float is
      Menor : Natural;
      Result : Long_Float := 1.0;
   begin
      if K > N then
         raise Constraint_Error with
           "Não dá para escolher " & Num (K)
           & " objetos de " & Num (N) & ".";
      end if;
      Menor := (if K < N - K then K else N - K);
      for I in 1 .. Menor loop
         Result := Result * Long_Float (N - Menor + I) / Long_Float (I);
      end loop;
      return Result;
   end Combinacao_Float;

   function MDC (A, B : Long_Long_Integer) return Long_Long_Integer is
      X : Long_Long_Integer := (if A < 0 then -A else A);
      Y : Long_Long_Integer := (if B < 0 then -B else B);
      Resto : Long_Long_Integer;
   begin
      while Y /= 0 loop
         Resto := X mod Y;
         X := Y;
         Y := Resto;
      end loop;
      return X;
   end MDC;

end Ara312.Combinatoria;
