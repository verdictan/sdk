use verdictan::Client;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let args: Vec<_> = std::env::args().skip(1).collect();
    let [url, base, body] = args.as_slice() else {
        return Err("Supply the test API URL, gateway URL and JSON body".into());
    };
    let api = Client::new(url, "control")?;
    let gateway = Client::new(base, "application")?;
    for response in [
        api.agents()?,
        api.gateways()?,
        api.teams()?,
        api.policies()?,
        gateway.models()?,
        gateway.chat(body)?,
        gateway.responses(body)?,
        api.request("GET", "agents?limit=1", None)?,
    ] {
        println!("{} {}", response.status, response.body);
    }
    Ok(())
}
