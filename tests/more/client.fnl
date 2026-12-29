(local v (require :verdictan_fennel))
(local [url base body] [...])
(local api (v.new url :control))
(local gateway (v.new base :application))
(each [_ r (ipairs [(v.agents api) (v.gateways api) (v.teams api) (v.policies api)
                    (v.models gateway) (v.chat gateway body) (v.responses gateway body)
                    (v.request api :GET "agents?limit=1" nil)])]
  (print (.. r.status " " r.body)))
