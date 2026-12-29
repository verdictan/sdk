const [language, url, base, body] = process.argv.slice(2);
if (language === "coffeescript") require("coffeescript/register");
if (language === "livescript") require("livescript");
const { Client } = require("../../" + language);
const api = new Client(url, "control");
const gateway = new Client(base, "application");

(async () => {
  for (const r of [await api.agents(), await api.gateways(), await api.teams(), await api.policies(),
                   await gateway.models(), await gateway.chat(body), await gateway.responses(body),
                   await api.request("GET", "agents?limit=1")]) {
    console.log(r.status, r.body);
  }
})();
