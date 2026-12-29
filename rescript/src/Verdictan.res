type client
type response = {status: int, body: string}

@module("@verdictan.com/javascript") @new external make: (string, string) => client = "Client"
@send external request: (client, string, string, ~body: string=?, unit) => promise<response> = "request"
@send external agents: (client) => promise<response> = "agents"
@send external gateways: (client) => promise<response> = "gateways"
@send external teams: (client) => promise<response> = "teams"
@send external policies: (client) => promise<response> = "policies"
@send external models: (client) => promise<response> = "models"
@send external chat: (client, string) => promise<response> = "chat"
@send external responses: (client, string) => promise<response> = "responses"
