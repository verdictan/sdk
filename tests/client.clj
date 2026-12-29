(require '[verdictan.client :as v])

(let [[url base body] *command-line-args*
      api (v/client url "control")
      gateway (v/client base "application")]
  (doseq [{:keys [status body]}
          [(v/agents api) (v/gateways api) (v/teams api) (v/policies api)
           (v/models gateway) (v/chat gateway body) (v/responses gateway body)
           (v/request api "GET" "agents?limit=1")]]
    (println (str status " " body))))
