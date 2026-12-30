![Verdictan shield](https://verdictan.com/brand/logo-128.png)

# Verdictan for Go

Use this client to send requests to the Verdictan gateway and control-plane API.

1. Install the module with `go get github.com/verdictan/sdk/go`.
2. Set `VERDICTAN_API_URL` to the [regional API URL](https://verdictan.com/docs/api/).
3. Set `VERDICTAN_API_TOKEN` to a token with the `agents:list` permission.

```go
package main

import (
    "context"
    "fmt"
    "log"
    "os"

    "github.com/verdictan/sdk/go"
)

func main() {
    api, err := verdictan.New(os.Getenv("VERDICTAN_API_URL"), os.Getenv("VERDICTAN_API_TOKEN"))
    if err != nil {
        log.Fatal(err)
    }
    response, err := api.Agents(context.Background())
    if err != nil {
        log.Fatal(err)
    }
    fmt.Println(response.Status, response.Body)
}
```

For gateway requests, use the [agent URL](https://verdictan.com/docs/connect-your-application/) and an application token.

[Source code](https://github.com/verdictan/sdk/tree/main/go)
