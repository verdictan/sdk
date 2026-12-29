[url, base, body] = System.argv()
api = Verdictan.new(url, "control")
gateway = Verdictan.new(base, "application")
results = [
  Verdictan.agents(api), Verdictan.gateways(api), Verdictan.teams(api), Verdictan.policies(api),
  Verdictan.models(gateway), Verdictan.chat(gateway, body), Verdictan.responses(gateway, body),
  Verdictan.request(api, "GET", "agents?limit=1")
]
Enum.each(results, fn {:ok, r} -> IO.puts("#{r.status} #{r.body}") end)
