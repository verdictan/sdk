using Verdictan;
var api = new Client(args[0], "control");
var gateway = new Client(args[1], "application");
foreach (var r in new[] {
    await api.AgentsAsync(), await api.GatewaysAsync(), await api.TeamsAsync(), await api.PoliciesAsync(),
    await gateway.ModelsAsync(), await gateway.ChatAsync(args[2]), await gateway.ResponsesAsync(args[2]),
    await api.RequestAsync("GET", "agents?limit=1")
}) System.Console.WriteLine($"{r.Status} {r.Body}");
