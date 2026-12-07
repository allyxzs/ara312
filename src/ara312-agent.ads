--  O agente: interpreta pedidos em português e resolve com os
--  motores de combinatória e probabilidade (Ara312.Combinatoria
--  e Ara312.Probabilidade).

with Ada.Containers.Vectors;
with Ada.Strings.Unbounded;

package Ara312.Agent is

   use Ada.Strings.Unbounded;

   package Step_Vectors is new Ada.Containers.Vectors
     (Index_Type => Positive, Element_Type => Unbounded_String);

   type Result is record
      Operation  : Unbounded_String;
      Prompt     : Unbounded_String;
      Expression : Unbounded_String;
      Answer     : Unbounded_String;
      Latex      : Unbounded_String;
      Steps      : Step_Vectors.Vector;
   end record;

   function Solve (Prompt : String) return Result;
   --  Levanta Constraint_Error com mensagem em português quando o
   --  pedido não pode ser interpretado ou resolvido.

   function Format_Int (Value : Long_Long_Integer) return String;
   function Format_Float (Value : Long_Float) return String;
   --  Até 10 casas decimais, vírgula decimal (pt-BR), sem notação
   --  científica. Ex.: 0.24609375 -> "0,24609375".

   function Render (R : Result) return String;

end Ara312.Agent;
