import std.stdio;
import verdictan;

void main(string[] args) {
    auto api = Client(args[1], "control");
    auto gateway = Client(args[2], "application");
    foreach (r; [api.agents(), api.gateways(), api.teams(), api.policies(), gateway.models(),
                 gateway.chat(args[3]), gateway.responses(args[3]), api.request("GET", "agents?limit=1")])
        writeln(r.status, " ", r.body);
}
