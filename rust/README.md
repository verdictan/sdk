![Verdictan shield](https://verdictan.com/brand/logo-128.png)

# Verdictan for Rust

Use this blocking client for the Verdictan control-plane API and CLI gateway.
The client uses native TLS. On Linux, install the OpenSSL development files and pkg-config.

## Install from GitHub

```sh
cargo add verdictan --git https://github.com/verdictan/sdk.git
```

## Connect to Verdictan

1. Set `VERDICTAN_API_URL` to your [regional API URL](https://verdictan.com/docs/api/).
2. Set `VERDICTAN_API_TOKEN` to a token with the `agents:list` permission.
3. Set `VERDICTAN_BASE_URL` to your [agent URL](https://verdictan.com/docs/connect-your-application/) with `/v1`.
4. Set `VERDICTAN_CLIENT_TOKEN` to your application token.

Use HTTPS for remote hosts. Use a separate client for each service.

```no_run
use std::env::var;
use verdictan::Client;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let api = Client::new(&var("VERDICTAN_API_URL")?, &var("VERDICTAN_API_TOKEN")?)?;
    let gateway = Client::new(&var("VERDICTAN_BASE_URL")?, &var("VERDICTAN_CLIENT_TOKEN")?)?;

    let agents = api.request("GET", "agents?limit=10", None)?;
    println!("Agent list status {}", agents.status);
    let models = gateway.models()?;
    if models.status == 200 {
        println!("{}", models.body);
    }
    Ok(())
}
```

Use `agents()`, `gateways()`, `teams()` and `policies()` to list control-plane resources.
Use `chat(body)` or `responses(body)` with a JSON string for a nonstreaming gateway request.
For other operations, supply a path relative to `/v1/` and an optional JSON string.

Check `Response.status` before you parse `Response.body`. HTTP errors and redirects return a response.
The client does not follow redirects. Invalid inputs and transport failures return `Err`.
