[![Verdictan](https://verdictan.com/brand/logo-128.png)](https://verdictan.com/)

# Verdictan for R

Use the [Verdictan](https://verdictan.com/) client to list agents, gateways,
teams and policies. Use a separate gateway client to list models and send
requests.

## Install from R-universe

```r
install.packages(
  "verdictan",
  repos = c("https://verdictan.r-universe.dev", "https://cloud.r-project.org")
)
```

## List agents

Set `VERDICTAN_API_URL` to your regional API URL.
Set `VERDICTAN_API_TOKEN` to your control-plane token.

```r
library(verdictan)

api <- verdictan_client(
  Sys.getenv("VERDICTAN_API_URL"),
  Sys.getenv("VERDICTAN_API_TOKEN")
)
result <- api$agents()
print(result$status)
```

The result contains the HTTP status code and the response body as a string.

See the [API documentation](https://verdictan.com/docs/api/) and the
[gateway setup guide](https://verdictan.com/docs/connect-your-application/).
[Report a problem](https://github.com/verdictan/sdk/issues).
