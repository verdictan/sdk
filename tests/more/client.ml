open Verdictan

let () =
  let api = create ~base:Sys.argv.(1) ~token:"control" in
  let gw = create ~base:Sys.argv.(2) ~token:"application" in
  let body = Sys.argv.(3) in
  let show r = Printf.printf "%d %s\n" r.status r.body in
  show (agents api); show (gateways api); show (teams api); show (policies api);
  show (models gw); show (chat gw body); show (responses gw body);
  show (request api "GET" "agents?limit=1")
