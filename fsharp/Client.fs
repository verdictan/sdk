namespace Verdictan.FSharp

open Verdictan

module Client =
    let create url token = Client(url, token)

    let request methodName path (body: string option) (client: Client) = async {
        let! ct = Async.CancellationToken
        return! client.RequestAsync(methodName, path, Option.toObj body, ct) |> Async.AwaitTask
    }

    let agents client = request "GET" "agents" None client
    let gateways client = request "GET" "gateways" None client
    let teams client = request "GET" "teams" None client
    let policies client = request "GET" "policies" None client
    let models client = request "GET" "models" None client
    let chat body client = request "POST" "chat/completions" (Some body) client
    let responses body client = request "POST" "responses" (Some body) client
