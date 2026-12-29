using Verdictan
api = Client(ARGS[1], "control")
gateway = Client(ARGS[2], "application")
for r in (agents(api), gateways(api), teams(api), policies(api), models(gateway),
          chat(gateway, ARGS[3]), responses(gateway, ARGS[3]), request(api, "GET", "agents?limit=1"))
    println(r.status, " ", r.body)
end
