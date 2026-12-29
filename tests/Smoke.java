import verdictan.Client;

public class Smoke {
    public static void main(String[] args) throws Exception {
        var api = new Client(args[0], "control");
        var gateway = new Client(args[1], "application");
        for (var r : new Client.Response[] {
                api.agents(), api.gateways(), api.teams(), api.policies(), gateway.models(),
                gateway.chat(args[2]), gateway.responses(args[2]),
                api.request("GET", "agents?limit=1", null)}) {
            System.out.println(r.status() + " " + r.body());
        }
    }
}
