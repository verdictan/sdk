import verdictan.scala.Client

object Smoke {
  def main(args: Array[String]): Unit = {
    val api = new Client(args(0), "control")
    val gateway = new Client(args(1), "application")
    List(api.agents(), api.gateways(), api.teams(), api.policies(), gateway.models(),
      gateway.chat(args(2)), gateway.responses(args(2)), api.request("GET", "agents?limit=1"))
      .foreach(r => println(s"${r.status} ${r.body}"))
  }
}
