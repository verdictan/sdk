![Verdictan shield](https://verdictan.com/brand/logo-128.png)

# Verdictan for Node.js

Use Node.js 20 or later. Keep your tokens on the server.

1. Install the client with `npm install @verdictan.com/client`.
2. Set `VERDICTAN_API_URL` to the [regional API URL](https://verdictan.com/docs/api/).
3. Set `VERDICTAN_API_TOKEN` to a token with the `agents:list` permission.
4. Set `VERDICTAN_BASE_URL` to your [agent URL](https://verdictan.com/docs/connect-your-application/) with `/v1`.
5. Set `VERDICTAN_CLIENT_TOKEN` to the application token.

```js
import { Client } from "@verdictan.com/client";

const api = new Client(process.env.VERDICTAN_API_URL, process.env.VERDICTAN_API_TOKEN);
const gateway = new Client(process.env.VERDICTAN_BASE_URL, process.env.VERDICTAN_CLIENT_TOKEN);

const agents = await api.agents();
if (agents.status !== 200) throw new Error("Cannot list agents (" + agents.status + ")");

const models = await gateway.models();
if (models.status !== 200) throw new Error("Cannot list models (" + models.status + ")");
const model = JSON.parse(models.body).data[0]?.id;
if (model) {
  const result = await gateway.chat(JSON.stringify({
    model,
    messages: [{ role: "user", content: "What is 2 + 2?" }],
    stream: false
  }));
  console.log(result.status);
}
```

Use `api.gateways()`, `api.teams()` and `api.policies()` to list other resources.
Use `gateway.responses(body)` to send a JSON string to the Responses API.
For other operations, use `api.request("GET", "agents?limit=10")` with a path relative to `/v1/`.

The client returns the HTTP status and the complete response body as text.
Check the status before you parse the body. Network failures reject the promise.

[API documentation](https://verdictan.com/docs/api/)

[Source code](https://github.com/verdictan/sdk)
