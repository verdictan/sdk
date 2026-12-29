(import sys verdictan-hy :as v)
(setv [_ url base body] sys.argv
      api (v.client url "control")
      gateway (v.client base "application"))
(for [r [(v.agents api) (v.gateways api) (v.teams api) (v.policies api)
         (v.models gateway) (v.chat gateway body) (v.responses gateway body)
         (v.request api "GET" "agents?limit=1")]]
  (print r.status r.body))
