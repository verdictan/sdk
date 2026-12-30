[![Verdictan](https://verdictan.com/brand/logo-128.png)](https://verdictan.com/)

# Verdictan for Julia

Use the [Verdictan](https://verdictan.com/) client to list agents, gateways,
teams and policies through the control-plane API. Use a separate gateway
client to list models and send requests.

## Install from GitHub

Use Julia 1.10 or later. Run this command in your Julia project.

```julia
import Pkg
Pkg.add(url="https://github.com/verdictan/sdk.git", subdir="julia")
```

## List agents

Set `VERDICTAN_API_URL` to your regional API URL.
Set `VERDICTAN_API_TOKEN` to your control-plane token.

```julia
using Verdictan

api = Client(ENV["VERDICTAN_API_URL"], ENV["VERDICTAN_API_TOKEN"])
result = agents(api)
println(result.status)
```

The result contains the HTTP status code and the response body as a string.

See the [API documentation](https://verdictan.com/docs/api/) and the
[gateway setup guide](https://verdictan.com/docs/connect-your-application/).
[Report a problem](https://github.com/verdictan/sdk/issues).
