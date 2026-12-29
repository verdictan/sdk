import std/os
import verdictan

let api = newClient(paramStr(1), "control")
let gateway = newClient(paramStr(2), "application")
for r in [api.agents(), api.gateways(), api.teams(), api.policies(), gateway.models(),
          gateway.chat(paramStr(3)), gateway.responses(paramStr(3)),
          api.request("GET", "agents?limit=1")]:
  echo r.status, " ", r.body
