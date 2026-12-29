package verdictan.kotlin

data class Response(val status: Int, val body: String)

class Client(base: String, token: String) {
    private val api = verdictan.Client(base, token)

    fun request(method: String, path: String, body: String? = null): Response =
        api.request(method, path, body).let { Response(it.status(), it.body()) }

    fun agents() = request("GET", "agents")
    fun gateways() = request("GET", "gateways")
    fun teams() = request("GET", "teams")
    fun policies() = request("GET", "policies")
    fun models() = request("GET", "models")
    fun chat(body: String) = request("POST", "chat/completions", body)
    fun responses(body: String) = request("POST", "responses", body)
}
