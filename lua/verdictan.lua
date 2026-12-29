local send = require("verdictan_http")

local function new(base, token)
    local client = {}
    function client:request(method, path, body)
        return send(base, token, method, path, body)
    end
    function client:agents()
        return self:request("GET", "agents")
    end
    function client:gateways()
        return self:request("GET", "gateways")
    end
    function client:teams()
        return self:request("GET", "teams")
    end
    function client:policies()
        return self:request("GET", "policies")
    end
    function client:models()
        return self:request("GET", "models")
    end
    function client:chat(body)
        return self:request("POST", "chat/completions", body)
    end
    function client:responses(body)
        return self:request("POST", "responses", body)
    end
    return client
end

return {new = new}
