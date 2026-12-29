import verdictan.groovy.Client

def api = new Client(args[0], 'control')
def gateway = new Client(args[1], 'application')
[api.agents(), api.gateways(), api.teams(), api.policies(), gateway.models(),
 gateway.chat(args[2]), gateway.responses(args[2]), api.request('GET', 'agents?limit=1')].each {
    println "$it.status $it.body"
}
