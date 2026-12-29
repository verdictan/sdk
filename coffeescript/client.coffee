{Client} = require '@verdictan.com/javascript'

class Verdictan
  constructor: (url, token) -> @api = new Client url, token
  request: (method, path, body) -> @api.request method, path, body
  agents: -> @api.agents()
  gateways: -> @api.gateways()
  teams: -> @api.teams()
  policies: -> @api.policies()
  models: -> @api.models()
  chat: (body) -> @api.chat(body)
  responses: (body) -> @api.responses(body)

exports.Client = Verdictan
