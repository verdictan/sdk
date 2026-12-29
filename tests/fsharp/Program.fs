open Verdictan.FSharp.Client

[<EntryPoint>]
let main args =
    let api = create args[0] "control"
    let gateway = create args[1] "application"
    [ agents api; gateways api; teams api; policies api; models gateway
      chat args[2] gateway; responses args[2] gateway; request "GET" "agents?limit=1" None api ]
    |> List.iter (fun action ->
        let r = Async.RunSynchronously action
        printfn "%d %s" r.Status r.Body)
    0
