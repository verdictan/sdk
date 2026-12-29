let args = CommandLine.arguments
let api = try Client(base: args[1], token: "control")
let gateway = try Client(base: args[2], token: "application")
for result in try await [api.agents(), api.gateways(), api.teams(), api.policies(),
                         gateway.models(), gateway.chat(args[3]), gateway.responses(args[3]),
                         api.request("GET", "agents?limit=1")] {
    print(result.status, result.body)
}
