with Ada.Exceptions;
with Ada.Streams;
with Ada.Strings;
with Ada.Strings.Fixed;
with Ada.Strings.Unbounded;
with Ada.Text_IO;
with Ara312.Agent;
with GNAT.Sockets;

package body Ara312.Web is

   use Ada.Strings.Unbounded;
   use Ada.Streams;
   use GNAT.Sockets;

   function Trim (S : String) return String is
   begin
      return Ada.Strings.Fixed.Trim (S, Ada.Strings.Both);
   end Trim;

   Page : constant String :=
     "<!doctype html>" & ASCII.LF &
     "<html lang=""pt-BR""><head><meta charset=""utf-8"">" &
     "<meta name=""viewport"" content=""width=device-width, initial-scale=1"">" &
     "<title>ARA 312 · Combinatória e Probabilidade</title><style>" &
     ":root{--bg:#171233;--card:#241a4d;--line:#4f46a8;--text:#f1efff;--muted:#c7c2f5;" &
     "--blue:#6366f1;--teal:#ec4899;--amber:#fbbf24}" &
     "*{box-sizing:border-box}body{margin:0;font-family:Inter,system-ui,sans-serif;color:var(--text);" &
     "background:radial-gradient(900px 500px at 15% -10%,#4f46e566,transparent)," &
     "radial-gradient(800px 500px at 90% 0,#ec489966,transparent),var(--bg)}" &
     "main{max-width:920px;margin:0 auto;padding:48px 20px 72px}" &
     ".logo{width:76px;height:76px;border-radius:22px;display:grid;place-items:center;font-size:34px;font-weight:900;" &
     "background:linear-gradient(135deg,var(--blue),var(--teal));box-shadow:0 18px 50px #6366f155}" &
     "h1{font-size:clamp(42px,7vw,72px);margin:18px 0 4px;letter-spacing:-.04em}" &
     "h1 span{background:linear-gradient(90deg,var(--blue),var(--amber));-webkit-background-clip:text;color:transparent}" &
     ".sub{color:var(--muted);font-size:19px;margin:0 0 30px}" &
     ".card{background:#1b1440cc;border:1px solid var(--line);border-radius:24px;padding:22px;box-shadow:0 24px 70px #0008}" &
     "form{display:flex;gap:12px}input{flex:1;background:#0f0a2e;color:var(--text);border:1px solid var(--line);" &
     "border-radius:16px;padding:17px 18px;font-size:18px;outline:none;min-width:0}input:focus{border-color:var(--blue)}" &
     "button{border:0;border-radius:16px;padding:0 26px;font-size:17px;font-weight:700;cursor:pointer;color:#fff;" &
     "background:linear-gradient(90deg,var(--blue),#4338ca)}" &
     ".chips{display:flex;flex-wrap:wrap;gap:9px;margin:18px 0 0}" &
     ".chip{background:#ffffff10;border:1px solid var(--line);color:var(--muted);border-radius:999px;" &
     "padding:8px 13px;font-size:14px;cursor:pointer}.chip:hover{color:var(--text);border-color:var(--blue)}" &
     "#result{margin-top:20px;display:none}.op{color:var(--teal);font-weight:800;text-transform:uppercase;" &
     "letter-spacing:.12em;font-size:13px}.answer{font-size:clamp(24px,4vw,38px);font-weight:800;margin:8px 0;word-break:break-word}" &
     "ol{color:var(--muted);line-height:1.75}code{background:#0f0a2e;border:1px solid var(--line);" &
     "border-radius:10px;padding:4px 8px;color:#fde68a}footer{color:#8b93d6;margin-top:28px;text-align:center}" &
     "</style></head><body><main><div class=""logo"">n!</div><h1>ARA <span>312</span></h1>" &
     "<p class=""sub"">Um agente com uma função específica: combinatória e probabilidade em Ada, passo a passo.</p>" &
     "<section class=""card""><form id=""form""><input id=""prompt"" autocomplete=""off"" " &
     "placeholder=""Ex.: combinação de 10 tomados 3 a 3"" value=""combinação de 10 tomados 3 a 3"">" &
     "<button>Resolver</button></form><div class=""chips"" id=""chips""></div>" &
     "<div id=""result""><div class=""op"" id=""op""></div><div class=""answer"" id=""answer""></div>" &
     "<ol id=""steps""></ol><p>LaTeX: <code id=""latex""></code></p></div></section>" &
     "<footer>ARA 312 · projeto de allyxzs</footer></main><script>" &
     "const examples=[""combinação de 10 tomados 3 a 3"",""permutação de 5""," &
     """binomial n=10 p=0,5 P(X=5)"",""aniversário com 23 pessoas""," &
     """probabilidade de soma 7 em 2 dados"",""flush em 5 cartas""," &
     """probabilidade normal de 1,96""];" &
     "const chips=document.querySelector(""#chips""),input=document.querySelector(""#prompt"");" &
     "examples.forEach(text=>{const b=document.createElement(""button"");b.className=""chip"";b.textContent=text;" &
     "b.onclick=()=>{input.value=text;document.querySelector(""#form"").requestSubmit()};chips.append(b)});" &
     "document.querySelector(""#form"").addEventListener(""submit"",async event=>{event.preventDefault();" &
     "const response=await fetch(""/api/solve"",{method:""POST"",headers:{""Content-Type"":""application/json""}," &
     "body:JSON.stringify({prompt:input.value})});const data=await response.json();" &
     "document.querySelector(""#result"").style.display=""block"";" &
     "document.querySelector(""#op"").textContent=data.operation||""Erro"";" &
     "document.querySelector(""#answer"").textContent=data.result||data.error;" &
     "document.querySelector(""#steps"").innerHTML=(data.steps||[]).map(s=>`<li>${s}</li>`).join("""");" &
     "document.querySelector(""#latex"").textContent=data.latex||"""";});" &
     "document.querySelector(""#form"").requestSubmit();</script></body></html>";

   function Json_Escape (S : String) return String is
      Output : Unbounded_String;
   begin
      for Ch of S loop
         case Ch is
            when '"' => Append (Output, "\""");
            when '\' => Append (Output, "\\");
            when ASCII.LF => Append (Output, "\n");
            when ASCII.CR => Append (Output, "\r");
            when others => Append (Output, Ch);
         end case;
      end loop;
      return To_String (Output);
   end Json_Escape;

   function Result_Json (R : Agent.Result) return String is
      Output : Unbounded_String;
   begin
      Append (Output, "{""operation"":""");
      Append (Output, Json_Escape (To_String (R.Operation)));
      Append (Output, """,""result"":""");
      Append (Output, Json_Escape (To_String (R.Answer)));
      Append (Output, """,""latex"":""");
      Append (Output, Json_Escape (To_String (R.Latex)));
      Append (Output, """,""steps"":[");
      for I in 1 .. Natural (R.Steps.Length) loop
         if I > 1 then
            Append (Output, ",");
         end if;
         Append (Output, """");
         Append (Output, Json_Escape (To_String (R.Steps (I))));
         Append (Output, """");
      end loop;
      Append (Output, "]}");
      return To_String (Output);
   end Result_Json;

   function Extract_Prompt (Request_Body : String) return String is
      Marker : constant String := """prompt""";
      Pos : Natural := 0;
   begin
      for I in Request_Body'First .. Request_Body'Last - Marker'Length loop
         if Request_Body (I .. I + Marker'Length - 1) = Marker then
            Pos := I + Marker'Length;
            exit;
         end if;
      end loop;
      if Pos = 0 then
         return "";
      end if;
      --  Pula espaços, ':' e a aspa de abertura.
      while Pos <= Request_Body'Last
        and then Request_Body (Pos) /= '"'
      loop
         Pos := Pos + 1;
      end loop;
      if Pos > Request_Body'Last then
         return "";
      end if;
      Pos := Pos + 1;
      for I in Pos .. Request_Body'Last loop
         if Request_Body (I) = '"' then
            return Request_Body (Pos .. I - 1);
         end if;
      end loop;
      return Request_Body (Pos .. Request_Body'Last);
   end Extract_Prompt;

   function To_String (Data : Stream_Element_Array) return String is
      Result : String (1 .. Data'Length);
   begin
      for I in Data'Range loop
         Result (Positive (I - Data'First + 1)) :=
           Character'Val (Data (I));
      end loop;
      return Result;
   end To_String;

   procedure Send_All (Client : Socket_Type; Text : String) is
      Data : Stream_Element_Array (1 .. Stream_Element_Offset (Text'Length));
      Sent : Stream_Element_Offset := 0;
      Last : Stream_Element_Offset;
   begin
      for I in Text'Range loop
         Data (Stream_Element_Offset (I - Text'First + 1)) :=
           Stream_Element (Character'Pos (Text (I)));
      end loop;
      while Sent < Data'Length loop
         Send_Socket (Client, Data (Data'First + Sent .. Data'Last), Last);
         Sent := Sent + Last;
      end loop;
   end Send_All;

   function Read_Chunk (Client : Socket_Type) return String is
      Data : Stream_Element_Array (1 .. 4096);
      Last : Stream_Element_Offset;
   begin
      Receive_Socket (Client, Data, Last);
      if Last < Data'First then
         return "";
      end if;
      return To_String (Data (Data'First .. Last));
   end Read_Chunk;

   procedure Serve (Port : Positive := 3120) is
      Address : Sock_Addr_Type;
      Server  : Socket_Type;
      Client  : Socket_Type;
   begin
      Address.Addr := Any_Inet_Addr;
      Address.Port := Port_Type (Port);
      Create_Socket (Server);
      Set_Socket_Option (Server, Socket_Level, (Reuse_Address, True));
      Bind_Socket (Server, Address);
      Listen_Socket (Server);
      Ada.Text_IO.Put_Line
        ("ARA 312 no ar: http://127.0.0.1:"
         & Trim (Positive'Image (Port)) & "  (Ctrl+C para parar)");
      loop
         Accept_Socket (Server, Client, Address);
         begin
            declare
               Request : Unbounded_String;
               Head_End : Natural := 0;
            begin
               while Head_End = 0 loop
                  Append (Request, Read_Chunk (Client));
                  Head_End := Ada.Strings.Fixed.Index
                    (To_String (Request),
                     ASCII.CR & ASCII.LF & ASCII.CR & ASCII.LF);
                  exit when Length (Request) = 0;
               end loop;

               declare
                  Text : constant String := To_String (Request);
                  Head : constant String :=
                    (if Head_End = 0 then Text
                     else Text (Text'First .. Head_End - 1));
                  Request_Body : Unbounded_String :=
                    (if Head_End = 0 then Null_Unbounded_String
                     else To_Unbounded_String
                       (Text (Head_End + 4 .. Text'Last)));
                  Content_Length : Natural := 0;
                  Status : Natural := 200;
                  Content_Type : Unbounded_String :=
                    To_Unbounded_String ("text/html; charset=utf-8");
                  Payload : Unbounded_String;
               begin
                  declare
                     CL : constant Natural :=
                       Ada.Strings.Fixed.Index (Head, "Content-Length:");
                     I : Natural;
                  begin
                     if CL /= 0 then
                        I := CL + 15;
                        while I <= Head'Last and then Head (I) = ' ' loop
                           I := I + 1;
                        end loop;
                        while I <= Head'Last and then Head (I) in '0' .. '9' loop
                           Content_Length := Content_Length * 10
                             + (Character'Pos (Head (I)) - Character'Pos ('0'));
                           I := I + 1;
                        end loop;
                     end if;
                  end;
                  while Length (Request_Body) < Content_Length loop
                     Append (Request_Body, Read_Chunk (Client));
                  end loop;

                  if Ada.Strings.Fixed.Index (Head, "GET / ") /= 0
                    or Ada.Strings.Fixed.Index (Head, "GET / HTTP") /= 0
                  then
                     Payload := To_Unbounded_String (Page);
                  elsif Ada.Strings.Fixed.Index (Head, "POST /api/solve") /= 0 then
                     Content_Type :=
                       To_Unbounded_String ("application/json; charset=utf-8");
                     begin
                        declare
                           R : constant Agent.Result :=
                             Agent.Solve (Extract_Prompt (To_String (Request_Body)));
                        begin
                           Payload := To_Unbounded_String (Result_Json (R));
                        end;
                     exception
                        when E : Constraint_Error =>
                           Status := 400;
                           Payload := To_Unbounded_String
                             ("{""error"":"""
                              & Json_Escape
                                (Ada.Exceptions.Exception_Message (E))
                              & """}");
                     end;
                  else
                     Status := 404;
                     Payload := To_Unbounded_String ("Não encontrado");
                  end if;

                  Send_All (Client,
                    "HTTP/1.1 " & Trim (Natural'Image (Status)) & " OK"
                    & ASCII.CR & ASCII.LF
                    & "Content-Type: " & To_String (Content_Type)
                    & ASCII.CR & ASCII.LF
                    & "Content-Length: "
                    & Trim (Natural'Image (Length (Payload)))
                    & ASCII.CR & ASCII.LF
                    & "Connection: close" & ASCII.CR & ASCII.LF & ASCII.CR & ASCII.LF
                    & To_String (Payload));
               end;
            end;
         exception
            when others =>
               null;
         end;
         Close_Socket (Client);
      end loop;
   end Serve;

end Ara312.Web;
