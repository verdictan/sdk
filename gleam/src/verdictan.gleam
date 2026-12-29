pub type Client

pub type Response {
  Response(status: Int, body: String)
}

@external(erlang, "verdictan_erlang", "new")
pub fn new(base: String, token: String) -> Client

@external(erlang, "verdictan_erlang", "request")
pub fn request(client: Client, method: String, path: String, body: String) -> Result(Response, String)

pub fn agents(client: Client) -> Result(Response, String) {
  request(client, "GET", "agents", "")
}

pub fn gateways(client: Client) -> Result(Response, String) {
  request(client, "GET", "gateways", "")
}

pub fn teams(client: Client) -> Result(Response, String) {
  request(client, "GET", "teams", "")
}

pub fn policies(client: Client) -> Result(Response, String) {
  request(client, "GET", "policies", "")
}

pub fn models(client: Client) -> Result(Response, String) {
  request(client, "GET", "models", "")
}

pub fn chat(client: Client, body: String) -> Result(Response, String) {
  request(client, "POST", "chat/completions", body)
}

pub fn responses(client: Client, body: String) -> Result(Response, String) {
  request(client, "POST", "responses", body)
}
