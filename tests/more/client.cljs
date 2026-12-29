(ns smoke (:require [verdictan.client :as v] [promesa.core :as p]))

(let [[url base body] *command-line-args*
      api (v/client url "control")
      gateway (v/client base "application")]
  (p/loop [ops [#(v/agents api) #(v/gateways api) #(v/teams api) #(v/policies api)
                #(v/models gateway) #(v/chat gateway body) #(v/responses gateway body)
                #(v/request api "GET" "agents?limit=1")]]
    (when-let [op (first ops)]
      (p/let [r (op)]
        (println (str (:status r) " " (:body r)))
        (p/recur (next ops))))))
