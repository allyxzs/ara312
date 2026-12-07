--  Ponto de entrada do ARA 312.
--  Uso: ara312 "combinação de 10 tomados 3 a 3" | ara312 | ara312 --serve
--  (Comentário para o GitHub recalcular as linguagens do repositório.)

with Ada.Command_Line;
with Ada.Strings.Unbounded;
with Ara312.CLI;

procedure Ara312_Main is
   use Ada.Command_Line;
   Arguments : Ada.Strings.Unbounded.Unbounded_String;
begin
   for I in 1 .. Argument_Count loop
      if I > 1 then
         Ada.Strings.Unbounded.Append (Arguments, " ");
      end if;
      Ada.Strings.Unbounded.Append (Arguments, Argument (I));
   end loop;
   Ara312.CLI.Run (Ada.Strings.Unbounded.To_String (Arguments));
end Ara312_Main;
