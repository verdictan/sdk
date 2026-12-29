package verdictan.scala

final case class Response(status: Int, body: String)

final class Client(base: String, token: String) {
  private val api = new verdictan.Client(base, token)

  def request(method: String, path: String, body: Option[String] = None): Response = {
    val result = api.request(method, path, body.orNull)
    Response(result.status(), result.body())
  }

  def agents(): Response = request("GET", "agents")
  def gateways(): Response = request("GET", "gateways")
  def teams(): Response = request("GET", "teams")
  def policies(): Response = request("GET", "policies")
  def models(): Response = request("GET", "models")
  def chat(body: String): Response = request("POST", "chat/completions", Some(body))
  def responses(body: String): Response = request("POST", "responses", Some(body))
}
