(ns verdictan.client
  (:require ["@verdictan.com/javascript" :as sdk]))

(defn client [url token] (new sdk/Client url token))

(defn request
  ([api method path] (request api method path nil))
  ([api method path body]
   (.then (.request api method path body)
          (fn [response] {:status (.-status response) :body (.-body response)}))))

(defn agents [api] (request api "GET" "agents"))
(defn gateways [api] (request api "GET" "gateways"))
(defn teams [api] (request api "GET" "teams"))
(defn policies [api] (request api "GET" "policies"))
(defn models [api] (request api "GET" "models"))
(defn chat [api body] (request api "POST" "chat/completions" body))
(defn responses [api body] (request api "POST" "responses" body))
