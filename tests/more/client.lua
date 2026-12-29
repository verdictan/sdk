local sdk = require("verdictan")
local api = sdk.new(arg[1], "control")
local gateway = sdk.new(arg[2], "application")
for _, r in ipairs({
    api:agents(), api:gateways(), api:teams(), api:policies(),
    gateway:models(), gateway:chat(arg[3]), gateway:responses(arg[3]),
    api:request("GET", "agents?limit=1")
}) do
    print(r.status .. " " .. r.body)
end
