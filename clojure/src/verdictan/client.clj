(ns verdictan.client
  (:import [verdictan Client]))

(defn client [base token] (Client. base token))

(defn request
  ([api method path] (request api method path nil))
  ([^Client api method path body]
   (let [response (.request api method path body)]
     {:status (.status response) :body (.body response)})))

(defn agents [api] (request api "GET" "agents"))
(defn gateways [api] (request api "GET" "gateways"))
(defn teams [api] (request api "GET" "teams"))
(defn policies [api] (request api "GET" "policies"))
(defn models [api] (request api "GET" "models"))
(defn chat [api body] (request api "POST" "chat/completions" body))
(defn responses [api body] (request api "POST" "responses" body))
