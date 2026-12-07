--  Interface web local do ARA 312 (GNAT.Sockets, biblioteca padrão).
--  GET / serve a página; POST /api/solve resolve o pedido em JSON.

package Ara312.Web is

   procedure Serve (Port : Positive := 3120);

end Ara312.Web;
