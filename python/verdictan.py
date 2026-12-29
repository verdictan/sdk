from dataclasses import dataclass
from http.client import HTTPConnection, HTTPSConnection
from urllib.parse import urlsplit


@dataclass(frozen=True)
class Response:
    status: int
    body: str


class Client:
    def __init__(self, base: str, token: str):
        url = urlsplit(base.rstrip("/"))
        if (url.scheme not in ("https", "http") or not url.hostname or url.username
                or url.path not in ("", "/v1") or url.query or url.fragment):
            raise ValueError("Invalid Verdictan URL")
        self._connection = HTTPSConnection if url.scheme == "https" else HTTPConnection
        self._host = url.netloc
        self._token = token

    def request(self, method: str, path: str, body: str | None = None) -> Response:
        conn = self._connection(self._host, timeout=60)
        headers = {"Authorization": "Bearer " + self._token, "Accept": "application/json"}
        if body is not None:
            headers["Content-Type"] = "application/json"
        try:
            conn.request(method, "/v1/" + path, None if body is None else body.encode(), headers)
            result = conn.getresponse()
            return Response(result.status, result.read().decode())
        finally:
            conn.close()

    def agents(self) -> Response:
        return self.request("GET", "agents")

    def gateways(self) -> Response:
        return self.request("GET", "gateways")

    def teams(self) -> Response:
        return self.request("GET", "teams")

    def policies(self) -> Response:
        return self.request("GET", "policies")

    def models(self) -> Response:
        return self.request("GET", "models")

    def chat(self, body: str) -> Response:
        return self.request("POST", "chat/completions", body)

    def responses(self, body: str) -> Response:
        return self.request("POST", "responses", body)
