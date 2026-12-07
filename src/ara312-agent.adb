with Ada.Strings.Fixed;
with Ada.Strings.Maps;
with Ara312.Combinatoria;
with Ara312.Probabilidade;

package body Ara312.Agent is

   use Ada.Strings.Fixed;
   use Ada.Strings.Maps;
   use Ara312.Combinatoria;
   use Ara312.Probabilidade;

   --  ---------------------------------------------------------- texto

   function Lower (S : String) return String is
   begin
      return Translate (S, Ada.Strings.Maps.To_Mapping
                          ("ABCDEFGHIJKLMNOPQRSTUVWXYZ",
                           "abcdefghijklmnopqrstuvwxyz"));
   end Lower;

   function Trim (S : String) return String is
   begin
      return Trim (S, Ada.Strings.Both);
   end Trim;

   function Has (S, Sub : String) return Boolean is
   begin
      return Index (S, Sub) /= 0;
   end Has;

   function Format_Int (Value : Long_Long_Integer) return String is
   begin
      return Trim (Long_Long_Integer'Image (Value));
   end Format_Int;

   function Format_Float (Value : Long_Float) return String is
      Scale : constant Long_Long_Integer := 10_000_000_000;
      Scaled : constant Long_Long_Integer :=
        Long_Long_Integer (Long_Float'Rounding (Value * Long_Float (Scale)));
      Neg : constant Boolean := Scaled < 0;
      Abs_Scaled : constant Long_Long_Integer :=
        (if Neg then -Scaled else Scaled);
      Int_Part : constant Long_Long_Integer := Abs_Scaled / Scale;
      Frac_Part : constant Long_Long_Integer := Abs_Scaled mod Scale;
      Frac_Text : String (1 .. 10);
      Frac_Last : Natural := 10;
      Temp : Long_Long_Integer := Frac_Part;
      Result : Unbounded_String;
   begin
      for I in reverse 1 .. 10 loop
         Frac_Text (I) :=
           Character'Val (Character'Pos ('0') + Integer (Temp mod 10));
         Temp := Temp / 10;
      end loop;
      while Frac_Last > 0 and then Frac_Text (Frac_Last) = '0' loop
         Frac_Last := Frac_Last - 1;
      end loop;
      if Neg then
         Append (Result, "-");
      end if;
      Append (Result, Format_Int (Int_Part));
      if Frac_Last > 0 then
         Append (Result, ",");
         Append (Result, Frac_Text (1 .. Frac_Last));
      end if;
      return To_String (Result);
   end Format_Float;

   function Fraction_Text
     (Favoraveis, Possiveis : Long_Long_Integer) return String
   is
      D : constant Long_Long_Integer := MDC (Favoraveis, Possiveis);
   begin
      return Format_Int (Favoraveis / D) & "/"
        & Format_Int (Possiveis / D);
   end Fraction_Text;

   --  ------------------------------------------------------- números

   type Int_Array is array (Positive range <>) of Long_Long_Integer;

   type Float_Array is array (1 .. 64) of Long_Float;

   type Float_List is record
      Values : Float_Array;
      Count  : Natural := 0;
   end record;

   function Is_Digit (Ch : Character) return Boolean is
   begin
      return Ch in '0' .. '9';
   end Is_Digit;

   function Contains_Digit (Text : String) return Boolean is
   begin
      for Ch of Text loop
         if Is_Digit (Ch) then
            return True;
         end if;
      end loop;
      return False;
   end Contains_Digit;

   --  Extrai os números de um texto. A vírgula só é decimal quando
   --  vem grudada em dígitos dos dois lados ("0,5"); caso contrário
   --  é separador de lista ("3, 3 e 4").
   function Parse_Numbers (Text : String) return Float_List is
      Result : Float_List;
      Token : Unbounded_String;
      Ch : Character;
      Next_Ch : Character;

      procedure Flush is
         Raw : constant String := To_String (Token);
         Fixed : Unbounded_String;
      begin
         if Length (Token) = 0 or Raw = "-" then
            Token := Null_Unbounded_String;
            return;
         end if;
         for C of Raw loop
            if C = ',' then
               Append (Fixed, '.');
            else
               Append (Fixed, C);
            end if;
         end loop;
         Result.Count := Result.Count + 1;
         Result.Values (Result.Count) :=
           Long_Float'Value (To_String (Fixed));
         Token := Null_Unbounded_String;
      exception
         when others =>
            raise Constraint_Error with
              "Não entendi o número '" & Raw & "'.";
      end Flush;

   begin
      for I in Text'Range loop
         Ch := Text (I);
         Next_Ch := (if I < Text'Last then Text (I + 1) else ' ');
         if Is_Digit (Ch) then
            Append (Token, Ch);
         elsif (Ch = '-' and Length (Token) = 0 and I < Text'Last)
           and then Is_Digit (Text (I + 1))
         then
            Append (Token, Ch);
         elsif ((Ch = '.' or Ch = ',') and Length (Token) > 0)
           and then Is_Digit (Next_Ch)
           and then To_String (Token) /= "-"
         then
            --  Só é decimal se o token já tem dígito e o próximo
            --  caractere também é dígito ("0,5" sim; "3, 4" não).
            Append (Token, Ch);
         else
            Flush;
         end if;
      end loop;
      Flush;
      if Result.Count = 0 then
         raise Constraint_Error with "Nenhum número encontrado no pedido.";
      end if;
      return Result;
   end Parse_Numbers;

   function Parse_Integers (Text : String) return Int_Array is
      Max_Numbers : constant Positive := 64;
      Values : Int_Array (1 .. Max_Numbers);
      Count  : Natural := 0;
      Token  : Unbounded_String;
      Ch     : Character;
   begin
      for I in Text'Range loop
         Ch := Text (I);
         if (Ch in '0' .. '9') or
           (Ch = '-' and Length (Token) = 0)
         then
            Append (Token, Ch);
         else
            if Length (Token) > 0 and then To_String (Token) /= "-" then
               Count := Count + 1;
               Values (Count) := Long_Long_Integer'Value (To_String (Token));
               Token := Null_Unbounded_String;
            elsif Length (Token) > 0 then
               Token := Null_Unbounded_String;
            end if;
         end if;
      end loop;
      if Length (Token) > 0 and then To_String (Token) /= "-" then
         Count := Count + 1;
         Values (Count) := Long_Long_Integer'Value (To_String (Token));
      end if;
      if Count = 0 then
         raise Constraint_Error with "Nenhum número encontrado no pedido.";
      end if;
      return Values (1 .. Count);
   end Parse_Integers;

   function Need_Floats (Numbers : Float_List; Count : Natural)
     return Float_List
   is
   begin
      if Numbers.Count < Count then
         raise Constraint_Error with "Faltam números no pedido.";
      end if;
      return Numbers;
   end Need_Floats;

   function Need_Ints (Numbers : Int_Array; Count : Natural) return Int_Array is
   begin
      if Numbers'Length < Count then
         raise Constraint_Error with "Faltam números no pedido.";
      end if;
      return Numbers;
   end Need_Ints;

   --  Primeiro número depois de um marcador ("n=", "p=", "x="...).
   function Number_After
     (Text, Marker : String; Found : out Boolean) return Long_Float
   is
      Pos : constant Natural := Index (Text, Marker);
      Start : Natural;
   begin
      Found := False;
      if Pos = 0 then
         return 0.0;
      end if;
      Start := Pos + Marker'Length;
      while Start <= Text'Last loop
         if Is_Digit (Text (Start))
           or ((Text (Start) = '-' and Start < Text'Last)
               and then Is_Digit (Text (Start + 1)))
         then
            declare
               Numbers : constant Float_List :=
                 Parse_Numbers (Text (Start .. Text'Last));
            begin
               Found := True;
               return Numbers.Values (1);
            end;
         end if;
         Start := Start + 1;
      end loop;
      return 0.0;
   end Number_After;

   --  Último número antes de um marcador ("3 favoráveis", "12 possíveis").
   function Number_Before
     (Text, Marker : String; Found : out Boolean) return Long_Float
   is
      Pos : constant Natural := Index (Text, Marker);
      Numbers : Float_List;
   begin
      Found := False;
      if Pos <= Text'First then
         return 0.0;
      end if;
      begin
         Numbers := Parse_Numbers (Text (Text'First .. Pos - 1));
         Found := True;
         return Numbers.Values (Numbers.Count);
      exception
         when Constraint_Error =>
            return 0.0;
      end;
   end Number_Before;

   --  ------------------------------------------------------ formatação

   function Prob_Text (P : Long_Float) return String is
   begin
      return Format_Float (P);
   end Prob_Text;

   --  -------------------------------------------------------- resultado

   function Make
     (Operation, Prompt, Expression, Answer, Latex : String) return Result
   is
      R : Result;
   begin
      R.Operation := To_Unbounded_String (Operation);
      R.Prompt := To_Unbounded_String (Prompt);
      R.Expression := To_Unbounded_String (Expression);
      R.Answer := To_Unbounded_String (Answer);
      R.Latex := To_Unbounded_String (Latex);
      return R;
   end Make;

   procedure Add_Step (R : in out Result; Step : String) is
   begin
      R.Steps.Append (To_Unbounded_String (Step));
   end Add_Step;

   function Render (R : Result) return String is
      Output : Unbounded_String;
   begin
      Append (Output, "ARA 312 · " & To_String (R.Operation) & ASCII.LF);
      Append (Output, "  Entrada  : " & To_String (R.Expression) & ASCII.LF);
      Append (Output, "  Resultado: " & To_String (R.Answer) & ASCII.LF);
      if not R.Steps.Is_Empty then
         Append (Output, "  Passo a passo:" & ASCII.LF);
         for I in 1 .. Natural (R.Steps.Length) loop
            Append (Output, "    " & Trim (Natural'Image (I)) & ". "
                    & To_String (R.Steps (I)) & ASCII.LF);
         end loop;
      end if;
      Append (Output, "  LaTeX    : " & To_String (R.Latex) & ASCII.LF);
      return To_String (Output);
   end Render;

   --  ------------------------------------------------------- operações

   function Fatorial_Result (Prompt : String; N : Long_Long_Integer)
     return Result
   is
      Value : constant Long_Long_Integer := Fatorial (Natural (N));
      R : Result := Make
        ("Fatorial", Prompt, Format_Int (N) & "!",
         Format_Int (Value),
         Format_Int (N) & "! = " & Format_Int (Value));
   begin
      Add_Step (R, "Multiplico todos os inteiros de 1 até "
                & Format_Int (N) & ".");
      Add_Step (R, Format_Int (N) & "! = " & Format_Int (Value) & ".");
      return R;
   end Fatorial_Result;

   function Permutacao_Result
     (Prompt : String; Numbers : Int_Array) return Result
   is
      N : constant Natural := Natural (Numbers (1));
      R : Result;
   begin
      if Numbers'Length > 1 then
         --  Permutação com repetição: primeiro número é o total,
         --  os demais são as repetições de cada tipo.
         declare
            Counts : Count_Array (1 .. Numbers'Length - 1);
            Value : Long_Long_Integer;
            Soma_Text : Unbounded_String;
            Denom : Unbounded_String;
         begin
            for I in Counts'Range loop
               Counts (I) := Natural (Numbers (I + 1));
               if I > Counts'First then
                  Append (Soma_Text, " + ");
                  Append (Denom, " \cdot ");
               end if;
               Append (Soma_Text, Format_Int (Numbers (I + 1)));
               Append (Denom, Format_Int (Numbers (I + 1)) & "!");
            end loop;
            Value := Permutacao_Com_Repeticao (N, Counts);
            R := Make ("Permutação com repetição", Prompt,
                       Format_Int (Long_Long_Integer (N)) & " objetos, "
                       & "repetições " & To_String (Soma_Text),
                       Format_Int (Value),
                       "\frac{" & Format_Int (Long_Long_Integer (N)) & "!}{"
                       & To_String (Denom) & "} = " & Format_Int (Value));
            Add_Step (R, "Total de objetos: " & Format_Int (Long_Long_Integer (N))
                      & "; repetições: " & To_String (Soma_Text) & ".");
            Add_Step (R, "P = " & Format_Int (Long_Long_Integer (N))
                      & "! / (" & To_String (Soma_Text) & ")! = "
                      & Format_Int (Value) & ".");
            return R;
         end;
      end if;
      declare
         Value : constant Long_Long_Integer := Permutacao (N);
      begin
         R := Make ("Permutação", Prompt,
                    "ordenar " & Format_Int (Long_Long_Integer (N))
                    & " objetos",
                    Format_Int (Value),
                    "P(" & Format_Int (Long_Long_Integer (N)) & ") = "
                    & Format_Int (Long_Long_Integer (N)) & "! = "
                    & Format_Int (Value));
         Add_Step (R, "Cada ordem diferente conta uma vez: P(n) = n!.");
         Add_Step (R, Format_Int (Long_Long_Integer (N)) & "! = "
                   & Format_Int (Value) & ".");
         return R;
      end;
   end Permutacao_Result;

   function Arranjo_Result
     (Prompt : String; Numbers : Int_Array; Com_Repeticao : Boolean)
     return Result
   is
      N : constant Natural := Natural (Numbers (1));
      K : constant Natural := Natural (Numbers (2));
      Value : Long_Long_Integer;
      R : Result;
   begin
      if Com_Repeticao then
         Value := Arranjo_Com_Repeticao (N, K);
         R := Make ("Arranjo com repetição", Prompt,
                    "A(" & Format_Int (Long_Long_Integer (N)) & ", "
                    & Format_Int (Long_Long_Integer (K)) & ") com repetição",
                    Format_Int (Value),
                    Format_Int (Long_Long_Integer (N)) & "^{"
                    & Format_Int (Long_Long_Integer (K)) & "} = "
                    & Format_Int (Value));
         Add_Step (R, "São " & Format_Int (Long_Long_Integer (K))
                   & " posições e cada uma tem "
                   & Format_Int (Long_Long_Integer (N)) & " escolhas.");
         Add_Step (R, Format_Int (Long_Long_Integer (N)) & "^"
                   & Format_Int (Long_Long_Integer (K)) & " = "
                   & Format_Int (Value) & ".");
      else
         Value := Arranjo (N, K);
         R := Make ("Arranjo", Prompt,
                    "A(" & Format_Int (Long_Long_Integer (N)) & ", "
                    & Format_Int (Long_Long_Integer (K)) & ")",
                    Format_Int (Value),
                    "A(" & Format_Int (Long_Long_Integer (N)) & ", "
                    & Format_Int (Long_Long_Integer (K)) & ") = "
                    & Format_Int (Value));
         Add_Step (R, "A ordem importa e não há repetição: "
                   & "A(n, k) = n! / (n - k)!.");
         Add_Step (R, "A(" & Format_Int (Long_Long_Integer (N)) & ", "
                   & Format_Int (Long_Long_Integer (K)) & ") = "
                   & Format_Int (Long_Long_Integer (N)) & " · "
                   & Format_Int (Long_Long_Integer (N - 1)) & " · ... = "
                   & Format_Int (Value) & ".");
      end if;
      return R;
   end Arranjo_Result;

   function Combinacao_Result
     (Prompt : String; Numbers : Int_Array; Com_Repeticao : Boolean)
     return Result
   is
      N : constant Natural := Natural (Numbers (1));
      K : constant Natural := Natural (Numbers (2));
      Value : Long_Long_Integer;
      R : Result;
   begin
      if Com_Repeticao then
         Value := Combinacao_Com_Repeticao (N, K);
         R := Make ("Combinação com repetição", Prompt,
                    "C(" & Format_Int (Long_Long_Integer (N)) & " + "
                    & Format_Int (Long_Long_Integer (K)) & " - 1, "
                    & Format_Int (Long_Long_Integer (K)) & ")",
                    Format_Int (Value),
                    "\binom{" & Format_Int (Long_Long_Integer (N + K - 1))
                    & "}{" & Format_Int (Long_Long_Integer (K)) & "} = "
                    & Format_Int (Value));
         Add_Step (R, "Com repetição e sem ordem: C(n + k - 1, k).");
         Add_Step (R, "C(" & Format_Int (Long_Long_Integer (N + K - 1))
                   & ", " & Format_Int (Long_Long_Integer (K)) & ") = "
                   & Format_Int (Value) & ".");
      else
         Value := Combinacao (N, K);
         R := Make ("Combinação", Prompt,
                    "C(" & Format_Int (Long_Long_Integer (N)) & ", "
                    & Format_Int (Long_Long_Integer (K)) & ")",
                    Format_Int (Value),
                    "\binom{" & Format_Int (Long_Long_Integer (N)) & "}{"
                    & Format_Int (Long_Long_Integer (K)) & "} = "
                    & Format_Int (Value));
         Add_Step (R, "A ordem não importa: C(n, k) = n! / (k! (n - k)!).");
         Add_Step (R, "C(" & Format_Int (Long_Long_Integer (N)) & ", "
                   & Format_Int (Long_Long_Integer (K)) & ") = "
                   & Format_Int (Value) & ".");
      end if;
      return R;
   end Combinacao_Result;

   function Principio_Result
     (Prompt : String; Numbers : Int_Array; Multiplicativo : Boolean)
     return Result
   is
      Counts : Count_Array (1 .. Numbers'Length);
      Value : Long_Long_Integer;
      R : Result;
      Lista : Unbounded_String;
   begin
      for I in Counts'Range loop
         Counts (I) := Natural (Numbers (I));
         if I > Counts'First then
            Append (Lista, (if Multiplicativo then " × " else " + "));
         end if;
         Append (Lista, Format_Int (Numbers (I)));
      end loop;
      if Multiplicativo then
         Value := Principio_Multiplicativo (Counts);
         R := Make ("Princípio multiplicativo", Prompt,
                    To_String (Lista), Format_Int (Value),
                    To_String (Lista) & " = " & Format_Int (Value));
         Add_Step (R, "Cada etapa multiplica as opções da anterior.");
         Add_Step (R, To_String (Lista) & " = " & Format_Int (Value) & ".");
      else
         Value := Principio_Aditivo (Counts);
         R := Make ("Princípio aditivo", Prompt,
                    To_String (Lista), Format_Int (Value),
                    To_String (Lista) & " = " & Format_Int (Value));
         Add_Step (R, "Os eventos são disjuntos: somo as opções.");
         Add_Step (R, To_String (Lista) & " = " & Format_Int (Value) & ".");
      end if;
      return R;
   end Principio_Result;

   function Classica_Result
     (Prompt : String; Favoraveis, Possiveis : Long_Long_Integer)
     return Result
   is
      P : constant Long_Float :=
        Probabilidade_Classica (Favoraveis, Possiveis);
      R : Result := Make
        ("Probabilidade clássica", Prompt,
         Format_Int (Favoraveis) & " favoráveis em "
         & Format_Int (Possiveis) & " possíveis",
         Fraction_Text (Favoraveis, Possiveis)
         & " ≈ " & Prob_Text (P),
         "P = \frac{" & Format_Int (Favoraveis) & "}{"
         & Format_Int (Possiveis) & "} = " & Format_Float (P));
   begin
      Add_Step (R, "P(A) = casos favoráveis / casos possíveis.");
      Add_Step (R, "P = " & Format_Int (Favoraveis) & " / "
                & Format_Int (Possiveis) & " = "
                & Fraction_Text (Favoraveis, Possiveis)
                & " ≈ " & Prob_Text (P) & ".");
      return R;
   end Classica_Result;

   function Binomial_Result
     (Prompt, Low : String; Numbers : Float_List) return Result
   is
      Found_N, Found_P, Found_K : Boolean;
      N_Float : constant Long_Float :=
        Number_After (Low, "n=", Found_N);
      P_Float : constant Long_Float :=
        Number_After (Low, "p=", Found_P);
      K_Float : constant Long_Float :=
        Number_After (Low, "x=", Found_K);
      N : Natural;
      K : Natural;
      P : Long_Float;
      R : Result;
   begin
      if N_Float = 0.0 then
         N := Natural (Numbers.Values (1));
      else
         N := Natural (N_Float);
      end if;
      if P_Float = 0.0 then
         P := Numbers.Values (2);
      else
         P := P_Float;
      end if;
      if K_Float = 0.0 then
         K := Natural (Numbers.Values (3));
      else
         K := Natural (K_Float);
      end if;

      if Has (Low, "média") or Has (Low, "media") then
         declare
            Media : constant Long_Float := Binomial_Media (N, P);
         begin
            R := Make ("Binomial — média", Prompt,
                       "n = " & Format_Int (Long_Long_Integer (N))
                       & ", p = " & Prob_Text (P),
                       Format_Float (Media),
                       "E[X] = " & Format_Int (Long_Long_Integer (N))
                       & " \cdot " & Format_Float (P)
                       & " = " & Format_Float (Media));
            Add_Step (R, "A média da binomial é E[X] = n · p.");
            Add_Step (R, "E[X] = " & Format_Int (Long_Long_Integer (N))
                      & " · " & Prob_Text (P) & " = "
                      & Format_Float (Media) & ".");
            return R;
         end;
      end if;

      if Has (Low, "variância") or Has (Low, "variancia") then
         declare
            Var : constant Long_Float := Binomial_Variancia (N, P);
         begin
            R := Make ("Binomial — variância", Prompt,
                       "n = " & Format_Int (Long_Long_Integer (N))
                       & ", p = " & Prob_Text (P),
                       Format_Float (Var),
                       "Var(X) = " & Format_Int (Long_Long_Integer (N))
                       & " \cdot " & Format_Float (P)
                       & " \cdot " & Format_Float (1.0 - P)
                       & " = " & Format_Float (Var));
            Add_Step (R, "A variância da binomial é Var(X) = n p (1 - p).");
            Add_Step (R, "Var(X) = " & Format_Float (Var) & ".");
            return R;
         end;
      end if;

      if Has (Low, "<=") or Has (Low, "menor ou igual")
        or Has (Low, "no máximo") or Has (Low, "≤")
      then
         declare
            Value : constant Long_Float := Binomial_CDF_Le (N, K, P);
         begin
            R := Make ("Binomial — P(X ≤ k)", Prompt,
                       "n = " & Format_Int (Long_Long_Integer (N))
                       & ", p = " & Prob_Text (P)
                       & ", k = " & Format_Int (Long_Long_Integer (K)),
                       Prob_Text (Value),
                       "P(X \leq " & Format_Int (Long_Long_Integer (K))
                       & ") = " & Format_Float (Value));
            Add_Step (R, "Somo P(X = i) para i de 0 até "
                      & Format_Int (Long_Long_Integer (K)) & ".");
            Add_Step (R, "P(X ≤ " & Format_Int (Long_Long_Integer (K))
                      & ") = " & Prob_Text (Value) & ".");
            return R;
         end;
      end if;

      if Has (Low, ">=") or Has (Low, "maior ou igual")
        or Has (Low, "pelo menos") or Has (Low, "≥")
      then
         declare
            Value : constant Long_Float := Binomial_CDF_Ge (N, K, P);
         begin
            R := Make ("Binomial — P(X ≥ k)", Prompt,
                       "n = " & Format_Int (Long_Long_Integer (N))
                       & ", p = " & Prob_Text (P)
                       & ", k = " & Format_Int (Long_Long_Integer (K)),
                       Prob_Text (Value),
                       "P(X \geq " & Format_Int (Long_Long_Integer (K))
                       & ") = " & Format_Float (Value));
            Add_Step (R, "P(X ≥ k) = 1 - P(X ≤ k - 1).");
            Add_Step (R, "P(X ≥ " & Format_Int (Long_Long_Integer (K))
                      & ") = " & Prob_Text (Value) & ".");
            return R;
         end;
      end if;

      declare
         Value : constant Long_Float := Binomial_PMF (N, K, P);
      begin
         R := Make ("Binomial — P(X = k)", Prompt,
                    "n = " & Format_Int (Long_Long_Integer (N))
                    & ", p = " & Prob_Text (P)
                    & ", k = " & Format_Int (Long_Long_Integer (K)),
                    Prob_Text (Value),
                    "P(X = " & Format_Int (Long_Long_Integer (K))
                    & ") = " & Format_Float (Value));
         Add_Step (R, "P(X = k) = C(n, k) p^k (1 - p)^(n - k).");
         Add_Step (R, "C(" & Format_Int (Long_Long_Integer (N)) & ", "
                   & Format_Int (Long_Long_Integer (K)) & ") = "
                   & Format_Float (Combinacao_Float (N, K)) & ".");
         Add_Step (R, "P(X = " & Format_Int (Long_Long_Integer (K))
                   & ") = " & Prob_Text (Value) & ".");
         return R;
      end;
   end Binomial_Result;

   function Geometrica_Result
     (Prompt, Low : String; Numbers : Float_List) return Result
   is
      Found_P, Found_K : Boolean;
      P_Float : constant Long_Float := Number_After (Low, "p=", Found_P);
      K_Float : constant Long_Float := Number_After (Low, "x=", Found_K);
      P : Long_Float;
      K : Positive;
      R : Result;
   begin
      if P_Float = 0.0 then
         P := Numbers.Values (1);
      else
         P := P_Float;
      end if;
      if K_Float = 0.0 then
         K := Positive (Numbers.Values (2));
      else
         K := Positive (K_Float);
      end if;

      if Has (Low, "média") or Has (Low, "media") then
         declare
            Media : constant Long_Float := Geometrica_Media (P);
         begin
            R := Make ("Geométrica — média", Prompt,
                       "p = " & Prob_Text (P), Format_Float (Media),
                       "E[X] = \frac{1}{" & Format_Float (P) & "} = "
                       & Format_Float (Media));
            Add_Step (R, "A média da geométrica é E[X] = 1 / p.");
            return R;
         end;
      end if;

      declare
         Value : constant Long_Float := Geometrica_PMF (K, P);
      begin
         R := Make ("Geométrica — P(X = k)", Prompt,
                    "p = " & Prob_Text (P)
                    & ", k = " & Format_Int (Long_Long_Integer (K)),
                    Prob_Text (Value),
                    "P(X = " & Format_Int (Long_Long_Integer (K))
                    & ") = " & Format_Float (Value));
         Add_Step (R, "P(X = k) = (1 - p)^(k - 1) · p.");
         Add_Step (R, "São " & Format_Int (Long_Long_Integer (K - 1))
                   & " fracassos e depois 1 sucesso.");
         Add_Step (R, "P(X = " & Format_Int (Long_Long_Integer (K))
                   & ") = " & Prob_Text (Value) & ".");
         return R;
      end;
   end Geometrica_Result;

   function Hipergeometrica_Result
     (Prompt : String; Numbers : Float_List) return Result
   is
      N : constant Natural := Natural (Numbers.Values (1));
      K_Sucessos : constant Natural := Natural (Numbers.Values (2));
      N_Retiradas : constant Natural := Natural (Numbers.Values (3));
      K : constant Natural := Natural (Numbers.Values (4));
      Value : constant Long_Float :=
        Hipergeometrica_PMF (N, K_Sucessos, N_Retiradas, K);
      R : Result := Make
        ("Hipergeométrica — P(X = k)", Prompt,
         "N = " & Format_Int (Long_Long_Integer (N))
         & ", K = " & Format_Int (Long_Long_Integer (K_Sucessos))
         & ", n = " & Format_Int (Long_Long_Integer (N_Retiradas))
         & ", k = " & Format_Int (Long_Long_Integer (K)),
         Prob_Text (Value),
         "P(X = " & Format_Int (Long_Long_Integer (K))
         & ") = " & Format_Float (Value));
   begin
      Add_Step (R, "P(X = k) = C(K, k) · C(N - K, n - k) / C(N, n).");
      Add_Step (R, "Sem reposição: cada retirada muda as chances.");
      Add_Step (R, "P(X = " & Format_Int (Long_Long_Integer (K))
                & ") = " & Prob_Text (Value) & ".");
      return R;
   end Hipergeometrica_Result;

   function Poisson_Result
     (Prompt, Low : String; Numbers : Float_List) return Result
   is
      Found_Lambda, Found_K : Boolean;
      Lambda : Long_Float := Number_After (Low, "λ=", Found_Lambda);
      K_Float : constant Long_Float := Number_After (Low, "x=", Found_K);
      K : Natural;
      R : Result;
   begin
      if not Found_Lambda then
         Lambda := Number_After (Low, "lambda=", Found_Lambda);
      end if;
      if Lambda = 0.0 then
         Lambda := Numbers.Values (1);
      end if;
      if K_Float = 0.0 then
         K := Natural (Numbers.Values (2));
      else
         K := Natural (K_Float);
      end if;
      declare
         Value : constant Long_Float := Poisson_PMF (Lambda, K);
      begin
         R := Make ("Poisson — P(X = k)", Prompt,
                    "λ = " & Prob_Text (Lambda)
                    & ", k = " & Format_Int (Long_Long_Integer (K)),
                    Prob_Text (Value),
                    "P(X = " & Format_Int (Long_Long_Integer (K))
                    & ") = " & Format_Float (Value));
         Add_Step (R, "P(X = k) = e^(-λ) · λ^k / k!.");
         Add_Step (R, "A média e a variância são λ = "
                   & Prob_Text (Lambda) & ".");
         Add_Step (R, "P(X = " & Format_Int (Long_Long_Integer (K))
                   & ") = " & Prob_Text (Value) & ".");
         return R;
      end;
   end Poisson_Result;

   function Normal_Result
     (Prompt, Low : String; Numbers : Float_List) return Result
   is
      Found_Z : Boolean;
      Z : Long_Float := Number_After (Low, "z=", Found_Z);
      R : Result;
   begin
      if Has (Low, "entre") then
         declare
            A : constant Long_Float := Numbers.Values (1);
            B : constant Long_Float := Numbers.Values (2);
            Value : constant Long_Float := Normal_Intervalo (A, B);
         begin
            R := Make ("Normal — P(a ≤ Z ≤ b)", Prompt,
                       Format_Float (A) & " ≤ Z ≤ " & Format_Float (B),
                       Prob_Text (Value),
                       "P(" & Format_Float (A) & " \leq Z \leq "
                       & Format_Float (B) & ") = " & Format_Float (Value));
            Add_Step (R, "P(a ≤ Z ≤ b) = Φ(b) - Φ(a).");
            Add_Step (R, "Φ(" & Format_Float (B) & ") - Φ("
                      & Format_Float (A) & ") = " & Prob_Text (Value) & ".");
            return R;
         end;
      end if;
      if Z = 0.0 and not Found_Z then
         Z := Numbers.Values (1);
      end if;
      declare
         Value : constant Long_Float := Normal_CDF (Z);
      begin
         R := Make ("Normal padrão — P(Z ≤ z)", Prompt,
                    "z = " & Format_Float (Z),
                    Prob_Text (Value),
                    "P(Z \leq " & Format_Float (Z) & ") = "
                    & Format_Float (Value));
         Add_Step (R, "Uso a aproximação de Abramowitz–Stegun para Φ(z).");
         Add_Step (R, "P(Z ≤ " & Format_Float (Z) & ") = "
                   & Prob_Text (Value) & ".");
         return R;
      end;
   end Normal_Result;

   function Tabela_Result
     (Prompt, Low : String; Is_Variancia : Boolean) return Result
   is
      V_Pos : constant Natural := Index (Low, "valores");
      P_Pos : constant Natural := Index (Low, "probabilidades");
      Valores_List : Float_List;
      Probs_List : Float_List;
      Valores : Float_Array;
      Probs : Float_Array;
      Count : Natural;
      R : Result;
   begin
      if V_Pos = 0 or P_Pos = 0 then
         raise Constraint_Error with
           "Informe os valores e as probabilidades, por exemplo: " &
           "'valor esperado valores 1, 2, 3 com probabilidades " &
           "0,2, 0,5, 0,3'.";
      end if;
      Valores_List := Parse_Numbers (Low (V_Pos + 7 .. P_Pos - 1));
      Probs_List := Parse_Numbers (Low (P_Pos + 14 .. Low'Last));
      if Valores_List.Count /= Probs_List.Count then
         raise Constraint_Error with
           "Precisa haver uma probabilidade para cada valor.";
      end if;
      Count := Valores_List.Count;
      for I in 1 .. Count loop
         Valores (I) := Valores_List.Values (I);
         Probs (I) := Probs_List.Values (I);
      end loop;
      if Is_Variancia then
         declare
            Var : constant Long_Float :=
              Variancia_Discreta
                (Probabilidade.Float_Array (Valores (1 .. Count)),
                 Probabilidade.Float_Array (Probs (1 .. Count)));
            Media : constant Long_Float :=
              Valor_Esperado
                (Probabilidade.Float_Array (Valores (1 .. Count)),
                 Probabilidade.Float_Array (Probs (1 .. Count)));
         begin
            R := Make ("Variância discreta", Prompt,
                       "tabela de valores e probabilidades",
                       Format_Float (Var),
                       "Var(X) = " & Format_Float (Var));
            Add_Step (R, "Primeiro calculo a média: E[X] = "
                      & Format_Float (Media) & ".");
            Add_Step (R, "Var(X) = E[X²] - (E[X])² = "
                      & Format_Float (Var) & ".");
            return R;
         end;
      else
         declare
            Media : constant Long_Float :=
              Valor_Esperado
                (Probabilidade.Float_Array (Valores (1 .. Count)),
                 Probabilidade.Float_Array (Probs (1 .. Count)));
         begin
            R := Make ("Valor esperado", Prompt,
                       "tabela de valores e probabilidades",
                       Format_Float (Media),
                       "E[X] = " & Format_Float (Media));
            Add_Step (R, "E[X] = Σ x_i · p_i.");
            Add_Step (R, "E[X] = " & Format_Float (Media) & ".");
            return R;
         end;
      end if;
   end Tabela_Result;

   function Aniversario_Result (Prompt : String; Pessoas : Positive)
     return Result
   is
      P : constant Long_Float := Aniversario (Pessoas);
      R : Result := Make
        ("Paradoxo do aniversário", Prompt,
         Format_Int (Long_Long_Integer (Pessoas)) & " pessoas",
         Prob_Text (P),
         "P = " & Format_Float (P));
   begin
      Add_Step (R, "Calculo a chance de ninguém repetir o aniversário:");
      Add_Step (R, "P(ninguém repete) = 365/365 · 364/365 · ... · "
                & Format_Int (Long_Long_Integer (365 - Pessoas + 1))
                & "/365.");
      Add_Step (R, "P(ao menos dois repetem) = 1 - P(ninguém repete) = "
                & Prob_Text (P) & ".");
      return R;
   end Aniversario_Result;

   function Cartas_Result (Prompt, Low : String) return Result is
      Value : Long_Float;
      Nome : Unbounded_String;
      Detalhe : Unbounded_String;
   begin
      if Has (Low, "flush") then
         Value := Cartas_Flush;
         Nome := To_Unbounded_String ("Flush em 5 cartas");
         Detalhe := To_Unbounded_String
           ("4 naipes × C(13, 5) mãos de um só naipe, sobre C(52, 5)");
      elsif Has (Low, "dois pares") then
         Value := Cartas_Dois_Pares;
         Nome := To_Unbounded_String ("Dois pares em 5 cartas");
         Detalhe := To_Unbounded_String
           ("C(13, 2) pares de valores × C(4, 2)² × 11 × 4");
      elsif Has (Low, "full house") then
         Value := Cartas_Full_House;
         Nome := To_Unbounded_String ("Full house em 5 cartas");
         Detalhe := To_Unbounded_String
           ("13 × C(4, 3) × 12 × C(4, 2), sobre C(52, 5)");
      elsif Has (Low, "quadra") then
         Value := Cartas_Quadra;
         Nome := To_Unbounded_String ("Quadra em 5 cartas");
         Detalhe := To_Unbounded_String
           ("13 × 12 × 4, sobre C(52, 5)");
      elsif Has (Low, "straight") then
         Value := Cartas_Straight;
         Nome := To_Unbounded_String ("Straight em 5 cartas");
         Detalhe := To_Unbounded_String
           ("10 sequências × 4^5, menos os 40 straight flushes");
      elsif Has (Low, "trinca") then
         Value := Cartas_Trinca;
         Nome := To_Unbounded_String ("Trinca em 5 cartas");
         Detalhe := To_Unbounded_String
           ("13 × C(4, 3) × C(12, 2) × 4², sobre C(52, 5)");
      else
         Value := Cartas_Par;
         Nome := To_Unbounded_String ("Um par em 5 cartas");
         Detalhe := To_Unbounded_String
           ("13 × C(4, 2) × C(12, 3) × 4³, sobre C(52, 5)");
      end if;
      declare
         R : Result := Make
           (To_String (Nome), Prompt, "mão de 5 cartas de 52",
            Prob_Text (Value),
            "P = " & Format_Float (Value));
      begin
         Add_Step (R, "O total de mãos é C(52, 5) = 2.598.960.");
         Add_Step (R, To_String (Detalhe) & ".");
         Add_Step (R, "P = " & Prob_Text (Value) & " — cerca de "
                   & Format_Float (Value * 100.0) & "% das mãos.");
         return R;
      end;
   end Cartas_Result;

   function Solve (Prompt : String) return Result is
      Text : constant String := Trim (Prompt);
      Low  : constant String := Lower (Text);
   begin
      if Text = "" then
         raise Constraint_Error with
           "Escreva um pedido, por exemplo: 'combinação de 10 tomados 3 a 3'.";
      end if;

      --  Paradoxo do aniversário.
      if Has (Low, "aniversario") or Has (Low, "aniversário") then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 1);
         begin
            return Aniversario_Result (Prompt, Positive (Numbers (1)));
         end;
      end if;

      --  Teorema de Bayes.
      if Has (Low, "bayes") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 3);
            Value : constant Long_Float :=
              Bayes (Numbers.Values (1), Numbers.Values (2),
                     Numbers.Values (3));
            R : Result := Make
              ("Teorema de Bayes", Prompt,
               "P(B|A) = " & Prob_Text (Numbers.Values (1))
               & ", P(A) = " & Prob_Text (Numbers.Values (2))
               & ", P(B) = " & Prob_Text (Numbers.Values (3)),
               Prob_Text (Value),
               "P(A|B) = " & Format_Float (Value));
         begin
            Add_Step (R, "P(A|B) = P(B|A) · P(A) / P(B).");
            Add_Step (R, "P(A|B) = " & Prob_Text (Numbers.Values (1))
                      & " · " & Prob_Text (Numbers.Values (2))
                      & " / " & Prob_Text (Numbers.Values (3))
                      & " = " & Prob_Text (Value) & ".");
            return R;
         end;
      end if;

      --  Probabilidade condicional.
      if Has (Low, "condicional") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 2);
            Value : constant Long_Float :=
              Condicional (Numbers.Values (1), Numbers.Values (2));
            R : Result := Make
              ("Probabilidade condicional", Prompt,
               "P(A ∩ B) = " & Prob_Text (Numbers.Values (1))
               & ", P(B) = " & Prob_Text (Numbers.Values (2)),
               Prob_Text (Value),
               "P(A|B) = " & Format_Float (Value));
         begin
            Add_Step (R, "P(A|B) = P(A ∩ B) / P(B).");
            Add_Step (R, "P(A|B) = " & Prob_Text (Numbers.Values (1))
                      & " / " & Prob_Text (Numbers.Values (2))
                      & " = " & Prob_Text (Value) & ".");
            return R;
         end;
      end if;

      --  União de eventos.
      if Has (Low, "uniao") or Has (Low, "união") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 3);
            Value : constant Long_Float :=
              Uniao (Numbers.Values (1), Numbers.Values (2),
                     Numbers.Values (3));
            R : Result := Make
              ("União de eventos", Prompt,
               "P(A) = " & Prob_Text (Numbers.Values (1))
               & ", P(B) = " & Prob_Text (Numbers.Values (2))
               & ", P(A ∩ B) = " & Prob_Text (Numbers.Values (3)),
               Prob_Text (Value),
               "P(A \cup B) = " & Format_Float (Value));
         begin
            Add_Step (R, "P(A ∪ B) = P(A) + P(B) - P(A ∩ B).");
            Add_Step (R, "P(A ∪ B) = " & Prob_Text (Numbers.Values (1))
                      & " + " & Prob_Text (Numbers.Values (2))
                      & " - " & Prob_Text (Numbers.Values (3))
                      & " = " & Prob_Text (Value) & ".");
            return R;
         end;
      end if;

      --  Interseção de eventos independentes.
      if Has (Low, "intersecao") or Has (Low, "interseção") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 2);
            Value : constant Long_Float :=
              Intersecao_Independentes (Numbers.Values (1),
                                        Numbers.Values (2));
            R : Result := Make
              ("Interseção de eventos independentes", Prompt,
               "P(A) = " & Prob_Text (Numbers.Values (1))
               & ", P(B) = " & Prob_Text (Numbers.Values (2)),
               Prob_Text (Value),
               "P(A \cap B) = " & Format_Float (Value));
         begin
            Add_Step (R, "Eventos independentes: P(A ∩ B) = P(A) · P(B).");
            Add_Step (R, "P(A ∩ B) = " & Prob_Text (Numbers.Values (1))
                      & " · " & Prob_Text (Numbers.Values (2))
                      & " = " & Prob_Text (Value) & ".");
            return R;
         end;
      end if;

      --  Probabilidade complementar.
      if Has (Low, "complementar") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 1);
            Value : constant Long_Float :=
              Complementar (Numbers.Values (1));
            R : Result := Make
              ("Probabilidade complementar", Prompt,
               "P(A) = " & Prob_Text (Numbers.Values (1)),
               Prob_Text (Value),
               "P(\bar{A}) = " & Format_Float (Value));
         begin
            Add_Step (R, "P(não A) = 1 - P(A).");
            Add_Step (R, "P(não A) = 1 - " & Prob_Text (Numbers.Values (1))
                      & " = " & Prob_Text (Value) & ".");
            return R;
         end;
      end if;

      --  Fatorial.
      if Has (Low, "fatorial") or Has (Low, "!") then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 1);
         begin
            return Fatorial_Result (Prompt, Numbers (1));
         end;
      end if;

      --  Permutação.
      if Has (Low, "permutacao") or Has (Low, "permutação") then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 1);
         begin
            return Permutacao_Result (Prompt, Numbers);
         end;
      end if;

      --  Arranjo.
      if Has (Low, "arranjo") then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 2);
         begin
            return Arranjo_Result
              (Prompt, Numbers,
               Has (Low, "repeticao") or Has (Low, "repetição"));
         end;
      end if;

      --  Combinação.
      if Has (Low, "combinacao") or Has (Low, "combinação")
        or Has (Low, "c(")
      then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 2);
         begin
            return Combinacao_Result
              (Prompt, Numbers,
               Has (Low, "repeticao") or Has (Low, "repetição"));
         end;
      end if;

      --  Princípios de contagem.
      if Has (Low, "multiplicativo") then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 2);
         begin
            return Principio_Result (Prompt, Numbers, True);
         end;
      end if;
      if Has (Low, "aditivo") then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 2);
         begin
            return Principio_Result (Prompt, Numbers, False);
         end;
      end if;

      --  Binomial.
      if Has (Low, "binomial") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 2);
         begin
            return Binomial_Result (Prompt, Low, Numbers);
         end;
      end if;

      --  Hipergeométrica (antes da geométrica: "hipergeométrica"
      --  contém "geométrica" como substring).
      if Has (Low, "hipergeometrica") or Has (Low, "hipergeométrica") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 4);
         begin
            return Hipergeometrica_Result (Prompt, Numbers);
         end;
      end if;

      --  Geométrica.
      if Has (Low, "geometrica") or Has (Low, "geométrica") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 2);
         begin
            return Geometrica_Result (Prompt, Low, Numbers);
         end;
      end if;

      --  Poisson.
      if Has (Low, "poisson") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 2);
         begin
            return Poisson_Result (Prompt, Low, Numbers);
         end;
      end if;

      --  Normal.
      if Has (Low, "normal") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 1);
         begin
            return Normal_Result (Prompt, Low, Numbers);
         end;
      end if;

      --  Uniforme discreta.
      if Has (Low, "uniforme") then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 1);
            Value : constant Long_Float :=
              Uniforme_Discreta (Positive (Numbers (1)));
            R : Result := Make
              ("Uniforme discreta", Prompt,
               Format_Int (Numbers (1)) & " valores igualmente prováveis",
               "1/" & Format_Int (Numbers (1)) & " ≈ " & Prob_Text (Value),
               "P = \frac{1}{" & Format_Int (Numbers (1)) & "} = "
               & Format_Float (Value));
         begin
            Add_Step (R, "Cada valor tem a mesma chance: P = 1/n.");
            Add_Step (R, "P = 1/" & Format_Int (Numbers (1)) & " = "
                      & Prob_Text (Value) & ".");
            return R;
         end;
      end if;

      --  Valor esperado / variância em tabela.
      if Has (Low, "valor esperado") or Has (Low, "esperanca")
        or Has (Low, "esperança")
      then
         return Tabela_Result (Prompt, Low, False);
      end if;
      if (Has (Low, "variancia") or Has (Low, "variância"))
        and Has (Low, "valores")
      then
         return Tabela_Result (Prompt, Low, True);
      end if;

      --  Soma de dados.
      if Has (Low, "dado") and Has (Low, "soma") then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 1);
            Soma : constant Positive := Positive (Numbers (1));
            Dados : constant Positive :=
              (if Numbers'Length > 1 then Positive (Numbers (2)) else 2);
            Value : constant Long_Float := Dados_Soma (Soma, Dados);
            R : Result;
         begin
            if Value = 0.0 then
               R := Make ("Soma de dados", Prompt,
                          "soma " & Format_Int (Long_Long_Integer (Soma))
                          & " em " & Format_Int (Long_Long_Integer (Dados))
                          & " dados",
                          "0 — soma impossível",
                          "P = 0");
               Add_Step (R, "Com " & Format_Int (Long_Long_Integer (Dados))
                         & " dados, a soma " & Format_Int (Long_Long_Integer (Soma))
                         & " não pode acontecer.");
            else
               declare
                  Favoraveis : constant Long_Long_Integer :=
                    (if Dados = 1 then 1
                     else Long_Long_Integer (6 - abs (7 - Soma)));
                  Possiveis : constant Long_Long_Integer :=
                    (if Dados = 1 then 6 else 36);
               begin
                  R := Make ("Soma de dados", Prompt,
                             "soma " & Format_Int (Long_Long_Integer (Soma))
                             & " em " & Format_Int (Long_Long_Integer (Dados))
                             & " dados",
                             Fraction_Text (Favoraveis, Possiveis)
                             & " ≈ " & Prob_Text (Value),
                             "P = \frac{"
                             & Format_Int (Favoraveis) & "}{"
                             & Format_Int (Possiveis) & "} = "
                             & Format_Float (Value));
                  Add_Step (R, "Há " & Format_Int (Possiveis)
                            & " resultados possíveis.");
                  Add_Step (R, Format_Int (Favoraveis)
                            & " deles somam "
                            & Format_Int (Long_Long_Integer (Soma)) & ".");
                  Add_Step (R, "P = " & Fraction_Text (Favoraveis, Possiveis)
                            & " ≈ " & Prob_Text (Value) & ".");
               end;
            end if;
            return R;
         end;
      end if;

      --  Moedas.
      if Has (Low, "moeda") or Has (Low, "cara") then
         if not Contains_Digit (Text) then
            declare
               R : Result := Classica_Result (Prompt, 1, 2);
            begin
               R.Operation := To_Unbounded_String ("Cara ou coroa");
               return R;
            end;
         end if;
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 1);
            R : Result;
         begin
            if Numbers'Length >= 2 then
               declare
                  Caras : constant Natural := Natural (Numbers (1));
                  Moedas : constant Natural := Natural (Numbers (2));
                  Value : constant Long_Float := Moedas_Caras (Moedas, Caras);
               begin
                  R := Make ("Caras em moedas", Prompt,
                             Format_Int (Long_Long_Integer (Caras))
                             & " caras em "
                             & Format_Int (Long_Long_Integer (Moedas))
                             & " moedas",
                             Prob_Text (Value),
                             "P = " & Format_Float (Value));
                  Add_Step (R, "Cada moeda é justa: p = 1/2 por lançamento.");
                  Add_Step (R, "P = C(" & Format_Int (Long_Long_Integer (Moedas))
                            & ", " & Format_Int (Long_Long_Integer (Caras))
                            & ") · (1/2)^"
                            & Format_Int (Long_Long_Integer (Moedas))
                            & " = " & Prob_Text (Value) & ".");
               end;
            else
               R := Classica_Result (Prompt, 1, 2);
               R.Operation := To_Unbounded_String ("Cara ou coroa");
            end if;
            return R;
         end;
      end if;

      --  Cartas.
      if Has (Low, "carta") then
         return Cartas_Result (Prompt, Low);
      end if;

      --  Urna.
      if Has (Low, "urna") then
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 4);
            Value : constant Long_Float :=
              Hipergeometrica_PMF
                (Natural (Numbers.Values (1) + Numbers.Values (2)),
                 Natural (Numbers.Values (1)),
                 Natural (Numbers.Values (3)),
                 Natural (Numbers.Values (4)));
            R : Result := Make
              ("Bolas em urna", Prompt,
               Format_Int (Long_Long_Integer (Numbers.Values (1)))
               & " de um tipo e "
               & Format_Int (Long_Long_Integer (Numbers.Values (2)))
               & " do outro, retirando "
               & Format_Int (Long_Long_Integer (Numbers.Values (3)))
               & " bolas",
               Prob_Text (Value),
               "P = " & Format_Float (Value));
         begin
            Add_Step (R, "Sem reposição: uso a hipergeométrica.");
            Add_Step (R, "P = C(K, k) · C(N - K, n - k) / C(N, n) = "
                      & Prob_Text (Value) & ".");
            return R;
         end;
      end if;

      --  Senha de dígitos.
      if Has (Low, "senha") then
         declare
            Numbers : constant Int_Array := Need_Ints (Parse_Integers (Text), 1);
            Digitos : constant Natural := Natural (Numbers (1));
            R : Result;
         begin
            if Has (Low, "distinto") or Has (Low, "sem repet") then
               declare
                  Value : constant Long_Long_Integer :=
                    Arranjo (10, Digitos);
               begin
                  R := Make ("Senha de dígitos distintos", Prompt,
                             Format_Int (Long_Long_Integer (Digitos))
                             & " dígitos, sem repetição",
                             Format_Int (Value) & " senhas",
                             "A(10, " & Format_Int (Long_Long_Integer (Digitos))
                             & ") = " & Format_Int (Value));
                  Add_Step (R, "Sem repetição: 10 · 9 · 8 · ...");
                  Add_Step (R, "A(10, "
                            & Format_Int (Long_Long_Integer (Digitos))
                            & ") = " & Format_Int (Value) & " senhas.");
               end;
            else
               declare
                  Value : constant Long_Long_Integer :=
                    Arranjo_Com_Repeticao (10, Digitos);
               begin
                  R := Make ("Senha de dígitos", Prompt,
                             Format_Int (Long_Long_Integer (Digitos))
                             & " dígitos, com repetição",
                             Format_Int (Value) & " senhas",
                             "10^{" & Format_Int (Long_Long_Integer (Digitos))
                             & "} = " & Format_Int (Value));
                  Add_Step (R, "Cada dígito tem 10 escolhas (0 a 9).");
                  Add_Step (R, "10^"
                            & Format_Int (Long_Long_Integer (Digitos))
                            & " = " & Format_Int (Value) & " senhas.");
               end;
            end if;
            return R;
         end;
      end if;

      --  Probabilidade clássica genérica.
      if Has (Low, "probabilidade") then
         if Has (Low, "dado") then
            return Classica_Result (Prompt, 1, 6);
         end if;
         if Has (Low, "ás") or Has (Low, "as ") then
            return Classica_Result (Prompt, 4, 52);
         end if;
         if Has (Low, "favor") then
            declare
               Found_F, Found_P : Boolean;
               Fav : constant Long_Float :=
                 Number_Before (Low, "favor", Found_F);
               Poss : constant Long_Float :=
                 Number_Before (Low, "poss", Found_P);
            begin
               if Found_F and Found_P then
                  return Classica_Result
                    (Prompt, Long_Long_Integer (Fav),
                     Long_Long_Integer (Poss));
               end if;
            end;
         end if;
         declare
            Numbers : constant Float_List :=
              Need_Floats (Parse_Numbers (Text), 2);
         begin
            return Classica_Result
              (Prompt, Long_Long_Integer (Numbers.Values (1)),
               Long_Long_Integer (Numbers.Values (2)));
         end;
      end if;

      raise Constraint_Error with
        "Não consegui interpretar esse pedido. Tente 'combinação de 10 tomados 3 a 3', " &
        "'binomial n=10 p=0,5 P(X=5)' ou 'aniversário com 23 pessoas'.";

   exception
      when Constraint_Error =>
         raise;
      when others =>
         raise Constraint_Error with
           "Não consegui interpretar esse pedido. Tente 'combinação de 10 tomados 3 a 3', " &
           "'binomial n=10 p=0,5 P(X=5)' ou 'aniversário com 23 pessoas'.";
   end Solve;

end Ara312.Agent;
