Imports Verdictan.VisualBasic
Module Program
    Sub Main(args As String())
        Dim api As New Client(args(0), "control")
        Dim gateway As New Client(args(1), "application")
        For Each r In {api.AgentsAsync().Result, api.GatewaysAsync().Result,
                       api.TeamsAsync().Result, api.PoliciesAsync().Result,
                       gateway.ModelsAsync().Result, gateway.ChatAsync(args(2)).Result,
                       gateway.ResponsesAsync(args(2)).Result, api.RequestAsync("GET", "agents?limit=1").Result}
            Console.WriteLine($"{r.Status} {r.Body}")
        Next
    End Sub
End Module
