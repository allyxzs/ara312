--  Interface de linha de comando do ARA 312.

package Ara312.CLI is

   procedure Run (Arguments : String);
   --  Pergunta única quando Arguments não é vazio; modo conversa
   --  quando é vazio. "--serve" sobe a interface web na porta 3120.

end Ara312.CLI;
