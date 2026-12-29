import verdictan.kotlin.Client

fun main(args: Array<String>) {
    val api = Client(args[0], "control")
    val gateway = Client(args[1], "application")
    listOf(api.agents(), api.gateways(), api.teams(), api.policies(), gateway.models(),
        gateway.chat(args[2]), gateway.responses(args[2]), api.request("GET", "agents?limit=1"))
        .forEach { (status, body) -> println("$status $body") }
}
