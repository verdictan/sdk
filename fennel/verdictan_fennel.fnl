(local sdk (require :verdictan))
(fn request [client method path body] (client:request method path body))
(fn agents [client] (client:agents))
(fn gateways [client] (client:gateways))
(fn teams [client] (client:teams))
(fn policies [client] (client:policies))
(fn models [client] (client:models))
(fn chat [client body] (client:chat body))
(fn responses [client body] (client:responses body))

{:new sdk.new : request : agents : gateways : teams : policies : models : chat : responses}
