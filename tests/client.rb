require_relative "../ruby/verdictan"

api = Verdictan::Client.new(ARGV[0], "control")
gateway = Verdictan::Client.new(ARGV[1], "application")
[api.agents, api.gateways, api.teams, api.policies, gateway.models,
 gateway.chat(ARGV[2]), gateway.responses(ARGV[2]), api.request("GET", "agents?limit=1")].each do |r|
  puts "#{r.status} #{r.body}"
end
