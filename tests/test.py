"""Exercise each SDK against the same local HTTP fixtures."""
import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
import subprocess
import threading
import sys

clients = {
    "Rust": ["rust/target/debug/examples/client"],
    "Python": ["python3", "tests/client.py"],
    "TypeScript": ["node", "tests/client.mjs"],
    "Ruby": ["ruby", "tests/client.rb"],
    "Perl": ["perl", "tests/client.pl"],
    "Java": ["java", "-cp", ".build/java", "Smoke"],
    "Groovy": ["groovy", "-cp", ".build/verdictan-groovy.jar", "tests/client.groovy"],
    **{lang: [".build/client-" + lang] for lang in ("go", "c", "cpp", "swift")},
}
if "--registry" in sys.argv:
    registry = json.loads(Path("tests/more/clients.json").read_text())
    clients = {key: clients[key] for key in ("Python", "TypeScript")}
    for name in ("javascript", "coffeescript", "livescript", "rescript", "clojurescript", "hy", "cython"):
        clients[name] = registry[name]
if "--extended" in sys.argv:
    clients = {
        **{lang: ["dotnet", f"tests/{lang}/bin/Release/net8.0/Smoke.dll"]
           for lang in ("csharp", "fsharp", "visualbasic")},
        **{lang: ["java", "-cp", f"{lang}/target/classes:{lang}/target/test-classes:{lang}/target/dependency/*", *main]
           for lang, main in [("kotlin", ["SmokeKt"]), ("scala", ["Smoke"]),
                              ("clojure", ["clojure.main", "tests/client.clj"])]},
        "Dart": ["dart", "dart/example/client.dart"],
        "PHP": ["php", "tests/client.php"],
        "Julia": ["julia", "--project=julia", "tests/client.jl"],
        "Objective-C": [".build/client-objc"],
    }

if "--more" in sys.argv:
    registry = json.loads(Path("tests/more/clients.json").read_text())
    selected = sys.argv[sys.argv.index("--more") + 1:] or registry
    clients = {name: registry[name] for name in selected}

payload = '{"model":"café","stream":false}'
paths = ["agents", "gateways", "teams", "policies", "models", "chat/completions",
         "responses", "agents?limit=1"]
spec = Path("../api/docs/api/openapi.json")
if spec.exists():
    contract = json.loads(spec.read_text())
    for path in paths[:4]:
        assert "get" in contract["paths"]["/v1/" + path]

expected = []
for i, path in enumerate(paths):
    token = "application" if 4 <= i <= 6 else "control"
    body = payload.encode() if i in (5, 6) else b""
    expected.append(("POST" if body else "GET", "/v1/" + path, "Bearer " + token, body))

statuses = [200, 403, 302, 204, 200, 201, 429, 200]


def content(status):
    return '{"id":9007199254740993}' if status != 204 else ""


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        actual.append((self.command, self.path, self.headers.get("Authorization"), body))
        status = statuses[len(actual) - 1] if len(actual) <= len(statuses) else 400
        if self.headers.get("Accept") != "application/json" or (
            body and self.headers.get_content_type() != "application/json"
        ):
            status = 400
        self.send_response(status)
        if status == 302:
            self.send_header("Location", "/unexpected")
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(content(status).encode())

    do_POST = do_GET

    def log_message(self, *args):
        pass


paths_for_import = [] if "--registry" in sys.argv else ["python", ".build/clients"]
env = dict(os.environ, PYTHONPATH=os.pathsep.join(paths_for_import), NO_PROXY="127.0.0.1", no_proxy="127.0.0.1")
with HTTPServer(("127.0.0.1", 0), Handler) as server:
    threading.Thread(target=server.serve_forever, daemon=True).start()
    url = f"http://127.0.0.1:{server.server_port}"
    failures = []
    for name, command in clients.items():
        actual = []
        result = subprocess.run([*command, url, url + "/v1/", payload], env=env,
                                stdout=subprocess.PIPE, text=True, timeout=30)
        output = "".join(f"{s} {content(s)}\n" for s in statuses)
        if result.returncode or actual != expected or result.stdout != output:
            print(name, "failed", actual, repr(result.stdout))
            failures.append(name)
        else:
            print(name, "passed")
    server.shutdown()
    if failures:
        raise SystemExit("Failed: " + ", ".join(failures))
