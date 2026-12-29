from sys import argv
from verdictan_cython import Client

_, url, base, body = argv
api = Client(url, "control")
gateway = Client(base, "application")
for r in (api.agents(), api.gateways(), api.teams(), api.policies(), gateway.models(),
          gateway.chat(body), gateway.responses(body), api.request("GET", "agents?limit=1")):
    print(r.status, r.body)
