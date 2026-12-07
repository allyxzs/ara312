with Ada.Exceptions;
with Ada.Strings.Unbounded;
with Ada.Text_IO;
with Ara312.Agent;
with Ara312.Web;

package body Ara312.CLI is

   use Ada.Strings.Unbounded;
   use Ada.Text_IO;

   Banner : constant String :=
     ASCII.LF &
     "    ___    __   ___       ____   __   ___" & ASCII.LF &
     "   /   |  / /  /   |     |__  / / /  /__ \" & ASCII.LF &
     "  / /| | / /  / /| |      /_ < / /   __/ /" & ASCII.LF &
     " / ___ |/ /__ / ___ |    ___/ / /__ / __/ " & ASCII.LF &
     "/_/  |_/____//_/  |_|   /____/_____/____/ " & ASCII.LF &
     "        combinatória e probabilidade em Ada" & ASCII.LF;

   Examples : constant array (Positive range <>) of Unbounded_String :=
     (To_Unbounded_String ("combinação de 10 tomados 3 a 3"),
      To_Unbounded_String ("permutação de 5"),
      To_Unbounded_String ("binomial n=10 p=0,5 P(X=5)"),
      To_Unbounded_String ("aniversário com 23 pessoas"),
      To_Unbounded_String ("probabilidade de soma 7 em 2 dados"),
      To_Unbounded_String ("flush em 5 cartas"),
      To_Unbounded_String ("probabilidade normal de 1,96"),
      To_Unbounded_String ("senha de 4 dígitos"));

   procedure Answer (Prompt : String) is
   begin
      Put_Line (Agent.Render (Agent.Solve (Prompt)));
   exception
      when E : Constraint_Error =>
         Put_Line (Standard_Error,
                   "Não consegui resolver isso: "
                   & Ada.Exceptions.Exception_Message (E));
   end Answer;

   procedure Run (Arguments : String) is
   begin
      if Arguments = "--serve" then
         Ara312.Web.Serve (Port => 3120);
         return;
      end if;

      if Arguments /= "" then
         Answer (Arguments);
         return;
      end if;

      Put_Line (Banner);
      Put_Line ("Exemplos:");
      for Example of Examples loop
         Put_Line ("  • " & To_String (Example));
      end loop;
      Put_Line (ASCII.LF & "Digite 'sair' para encerrar." & ASCII.LF);
      loop
         Put ("ARA 312 › ");
         declare
            Line : constant String := Get_Line;
         begin
            exit when Line = "sair" or Line = "exit" or Line = "quit";
            if Line /= "" then
               Answer (Line);
               New_Line;
            end if;
         end;
      end loop;
   exception
      when End_Error =>
         null;
   end Run;

end Ara312.CLI;
