"use strict";

class Client {
  #base;
  #token;

  constructor(base, token) {
    const url = new URL(base);
    if (!["http:", "https:"].includes(url.protocol) || url.username || url.password ||
        url.search || url.hash || !["/", "/v1", "/v1/"].includes(url.pathname)) {
      throw new TypeError("Invalid Verdictan URL");
    }
    if (typeof token !== "string" || !/^[!-~]+$/.test(token)) {
      throw new TypeError("Invalid Verdictan token");
    }
    this.#base = url.origin + "/v1/";
    this.#token = token;
  }

  async request(method, path, body) {
    const url = new URL(this.#base + path);
    if (!url.href.startsWith(this.#base) || url.hash) throw new TypeError("Invalid path");
    const headers = { Authorization: "Bearer " + this.#token, Accept: "application/json" };
    if (body != null) headers["Content-Type"] = "application/json";
    const response = await fetch(url, {
      method, headers, body, redirect: "manual", signal: AbortSignal.timeout(60000),
    });
    return { status: response.status, body: await response.text() };
  }

  agents() { return this.request("GET", "agents"); }
  gateways() { return this.request("GET", "gateways"); }
  teams() { return this.request("GET", "teams"); }
  policies() { return this.request("GET", "policies"); }
  models() { return this.request("GET", "models"); }
  chat(body) { return this.request("POST", "chat/completions", body); }
  responses(body) { return this.request("POST", "responses", body); }
}

module.exports = { Client };
