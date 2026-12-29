export class Client {
  readonly #base: string;
  readonly #token: string;

  constructor(base: string, token: string) {
    const url = new URL(base);
    if (!["http:", "https:"].includes(url.protocol) || url.username || url.password ||
        url.search || url.hash || !/^\/(v1\/?)?$/.test(url.pathname)) {
      throw new Error("Invalid Verdictan URL");
    }
    this.#base = url.origin + "/v1/";
    this.#token = token;
  }

  async request(method: string, path: string, body?: string) {
    const response = await fetch(this.#base + path, {
      method, body, redirect: "manual", signal: AbortSignal.timeout(60000),
      headers: {
        Authorization: "Bearer " + this.#token,
        Accept: "application/json",
        ...(body !== undefined && {"Content-Type": "application/json"}),
      },
    });
    return { status: response.status, body: await response.text() };
  }

  agents() { return this.request("GET", "agents"); }
  gateways() { return this.request("GET", "gateways"); }
  teams() { return this.request("GET", "teams"); }
  policies() { return this.request("GET", "policies"); }
  models() { return this.request("GET", "models"); }
  chat(body: string) { return this.request("POST", "chat/completions", body); }
  responses(body: string) { return this.request("POST", "responses", body); }
}
