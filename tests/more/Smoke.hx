import verdictan.Client;

class Smoke {
    static function main() {
        var args:Array<String> = js.Syntax.code("process.argv.slice(2)");
        var api = new Client(args[0], "control");
        var gateway = new Client(args[1], "application");
        var steps = [api.agents, api.gateways, api.teams, api.policies, gateway.models,
            () -> gateway.chat(args[2]), () -> gateway.responses(args[2]),
            () -> api.request("GET", "agents?limit=1")];
        var chain = js.lib.Promise.resolve(null);
        for (step in steps) {
            chain = chain.then(_ -> step()).then(r -> {
                js.Browser.console.log(r.status + " " + r.body);
                return null;
            });
        }
    }
}
