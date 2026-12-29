import { Client } from "../typescript/dist/index.js";

const [, , url, base, body] = process.argv;
const api = new Client(url, "control");
const gateway = new Client(base, "application");
for (const r of [await api.agents(), await api.gateways(), await api.teams(), await api.policies(),
  await gateway.models(), await gateway.chat(body), await gateway.responses(body),
  await api.request("GET", "agents?limit=1")]) {
  console.log(r.status, r.body);
}
