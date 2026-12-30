![Verdictan shield](https://verdictan.com/brand/logo-128.png)

# Verdictan client libraries

Use the [Verdictan control-plane API](https://verdictan.com/docs/api/) to list resources. Use the gateway that the Verdictan CLI starts to send model requests.
The libraries use HTTP. They do not start a CLI process.

## Select a library

Each example uses the local test server and test credentials.

| Language | How to use the source | Example |
| --- | --- | --- |
| Python 3.10+ | Use the distribution name `verdictan-client`. For a local installation, run `python3 -m pip install ./python` in a virtual environment. | [Python](tests/client.py) |
| TypeScript on Node.js 20+ | Install the local `typescript/` package after the build. | [Node.js](tests/client.mjs) |
| Rust | Run `cargo add verdictan --git https://github.com/verdictan/sdk.git`. | [Rust](rust/README.md) |
| Go 1.20+ | Use a local module replacement for `github.com/verdictan/sdk/go` with the path to `go/`. | [Go](tests/client.go) |
| Java 17+ | Add `.build/verdictan.jar` to the class path. | [Java](tests/Smoke.java) |
| Groovy | Add `.build/verdictan-groovy.jar` to the class path. | [Groovy](tests/client.groovy) |
| Ruby | Load `ruby/verdictan.rb` with `require_relative`. | [Ruby](tests/client.rb) |
| Perl | Add `perl/` to the module search path. For HTTPS, install `IO::Socket::SSL` and `Net::SSLeay`. | [Perl](tests/client.pl) |
| Swift 5.9+ | Add `swift/` as a local Swift package. Import `Verdictan`. | [Swift](tests/main.swift) |
| C11 | Include `c/verdictan.h`. Link `.build/libverdictan.a` and libcurl. | [C](tests/client.c) |
| C++17 | Include `cpp/verdictan.hpp`. Keep the adjacent `c/` directory. Link the same libraries as for C. | [C++](tests/client.cpp) |

## .NET, JVM, Dart, PHP, Julia and Objective-C

Use the source links until a version is available in the registry.
The package names in this table identify the intended registry entries.

| Language | Registry | Package | Example |
| --- | --- | --- | --- |
| [C#](csharp/) | NuGet | `Verdictan.Client` | [C#](tests/csharp/Program.cs) |
| [F#](fsharp/) | NuGet | `Verdictan.FSharp` | [F#](tests/fsharp/Program.fs) |
| [Visual Basic .NET](visualbasic/) | NuGet | `Verdictan.VisualBasic` | [Visual Basic](tests/visualbasic/Program.vb) |
| [Kotlin](kotlin/) | Maven Central | `io.github.verdictan:verdictan-kotlin` | [Kotlin](kotlin/src/test/kotlin/Smoke.kt) |
| [Scala 2.13](scala/) | Maven Central | `io.github.verdictan:verdictan-scala_2.13` | [Scala](scala/src/test/scala/Smoke.scala) |
| [Clojure](clojure/) | Clojars | `org.clojars.helloverdictan/verdictan-clojure` | [Clojure](tests/client.clj) |
| [Dart](dart/) | pub.dev | `verdictan` | [Dart](dart/example/client.dart) |
| [PHP](php/) | Packagist | `verdictan/client` | [PHP](tests/client.php) |
| [Julia](julia/) | Julia General | `Verdictan` | [Julia](tests/client.jl) |
| [Objective-C](objectivec/) | CocoaPods | `Verdictan` | [Objective-C](tests/client.m) |

### Use the source

- For .NET 8, add the project for your language with `dotnet add reference`. Keep the adjacent C# project for F# and Visual Basic.
- For Kotlin, Scala and Clojure, run `make jvm-build` with Maven and JDK 17 or later. This installs the Java client and its bindings in your local Maven repository. Use version `0.1.0`.
- For Dart, follow the [Git installation instructions](dart/README.md). Call `close()` after the last request.
- For PHP 8.2 or later, install the curl extension. Run `composer install` in the SDK repository. Load `vendor/autoload.php`.
- For Julia 1.10 or later, run `import Pkg; Pkg.develop(path="julia")` from the SDK repository in your project environment.
- For Objective-C, add `pod 'Verdictan', :path => '/path/to/sdk'` to your Podfile. Use the directory that contains `Verdictan.podspec`.

## Additional clients and registry targets

The following packages are available from source. Registry publication and name availability are unconfirmed.
The examples use the local HTTP test server.

| Language | Public registry | Package | Example |
| --- | --- | --- | --- |
| [JavaScript](javascript/) | npm | `@verdictan.com/javascript` | [CommonJS](tests/more/client.cjs) |
| [CoffeeScript](coffeescript/) | npm | `@verdictan.com/coffeescript` | [CoffeeScript loader](tests/more/client.cjs) |
| [LiveScript](livescript/) | npm | `@verdictan.com/livescript` | [LiveScript loader](tests/more/client.cjs) |
| [ReScript](rescript/) | npm | `@verdictan.com/rescript` | [ReScript](rescript/test/Smoke.res) |
| [ClojureScript](clojurescript/) | npm | `@verdictan.com/clojurescript` | [ClojureScript](tests/more/client.cljs) |
| [Haxe](haxe/) | Haxelib | `verdictan` | [Haxe](tests/more/Smoke.hx) |
| [Erlang](erlang/) | Hex | `verdictan_erlang` | [Erlang](tests/more/client.erl) |
| [Elixir](elixir/) | Hex | `verdictan` | [Elixir](tests/more/client.exs) |
| [Gleam](gleam/) | Hex | `verdictan_gleam` | [Gleam module on Erlang](tests/more/gleam.erl) |
| [Hy](hy/) | PyPI | `verdictan-hy` | [Hy](tests/more/client.hy) |
| [Cython](cython/) | PyPI | `verdictan-cython` | [Python extension](tests/more/client.py) |
| [PowerShell](powershell/) | PowerShell Gallery | `Verdictan` | [PowerShell](tests/more/client.ps1) |
| [R](r/) | CRAN | `verdictan` | [R](tests/more/client.R) |
| [Lua](lua/) | LuaRocks | `verdictan` | [Lua](tests/more/client.lua) |
| [Fennel](fennel/) | LuaRocks | `verdictan-fennel` | [Fennel](tests/more/client.fnl) |
| [Nim](nim/) | Nimble | `verdictan` | [Nim](tests/more/client.nim) |
| [D](d/) | DUB | `verdictan` | [D](tests/more/client.d) |
| [OCaml](ocaml/) | opam | `verdictan` | [OCaml](tests/more/client.ml) |
| [Common Lisp](commonlisp/) | Quicklisp | `verdictan` | [SBCL](tests/more/client.lisp) |
| [Fortran](fortran/) | fpm registry | `verdictan` | [Fortran](tests/more/client.f90) |

### Select the required transport

- Use Node.js 20 or later for the first six clients in this table. Install the local `javascript/` package before you use the other five.
- Register the CoffeeScript or LiveScript loader before you import its source. Use the JavaScript target for Haxe.
- Use the Erlang package for Elixir and Gleam. The local build compiles the Erlang source with each binding.
- Install the local `python/` package for Hy and Cython.
- Use PowerShell 7.2 or later. Load `powershell/Verdictan.psd1` with `Import-Module`.
- Install the `curl` package for R.
- Build the Lua module with libcurl. Use the Lua module for Fennel.
- Run `make native-http` for Nim, D, OCaml, Common Lisp and Fortran. Add `.build/clients/` to the linker search path for `verdictan_http`. Link libcurl.
- For SBCL, set `VERDICTAN_HTTP_LIBRARY` to the absolute path of `.build/clients/libverdictan_http.so`.
- In Fortran, check for a negative status before you read the body. A negative value identifies a transport error.

## Connect to Verdictan

1. Set `VERDICTAN_API_URL` to the [API URL for your region](https://verdictan.com/docs/api/).
2. Set `VERDICTAN_API_TOKEN` to a token with the required permissions.
3. Set `VERDICTAN_BASE_URL` to the [agent URL](https://verdictan.com/docs/connect-your-application/) with `/v1`.
4. Set `VERDICTAN_CLIENT_TOKEN` to the application token.
5. Create one client for each service.

Use HTTPS for remote hosts. Use HTTP only for local tests.
Keep tokens in a secret store. Each client sends its token with every request to its configured host.

```python
import json
import os
from verdictan import Client

api = Client(os.environ["VERDICTAN_API_URL"], os.environ["VERDICTAN_API_TOKEN"])
gateway = Client(os.environ["VERDICTAN_BASE_URL"], os.environ["VERDICTAN_CLIENT_TOKEN"])

agents = api.request("GET", "agents?limit=10")
if agents.status != 200:
    raise RuntimeError(agents.status)

models = gateway.models()
if models.status != 200:
    raise RuntimeError(models.status)
available = json.loads(models.body)["data"]
if available:
    result = gateway.chat(json.dumps({
        "model": available[0]["id"],
        "messages": [{"role": "user", "content": "What is 2 + 2?"}],
        "stream": False,
    }))
    print(result.status)
```

## Select a method

| Service | Method | HTTP request |
| --- | --- | --- |
| Control plane | `agents()` | `GET /v1/agents` |
| Control plane | `gateways()` | `GET /v1/gateways` |
| Control plane | `teams()` | `GET /v1/teams` |
| Control plane | `policies()` | `GET /v1/policies` |
| Gateway | `models()` | `GET /v1/models` |
| Gateway | `chat(body)` | `POST /v1/chat/completions` |
| Gateway | `responses(body)` | `POST /v1/responses` |

For other JSON operations, use `request(method, path, body)`.
Supply an encoded path relative to `/v1/`. Include query parameters in the path.
Use only trusted paths. Encode each variable path segment separately.
For a request without a body, use `None` in Rust, `null` in Java, `NULL` in C or an empty string in Go.
In other languages, omit the body.

Supply JSON as UTF-8 text. In Perl, supply UTF-8 bytes.
The client reads the complete response into memory. Use nonstreaming requests.
Check the HTTP status before you decode the body. The client returns redirects and HTTP errors to the caller.

- In Go, use exported names such as `Agents`. Supply a context first. Check the returned error.
- In C, use the `vd_` prefix. Supply the client first. Check `error` before you read `status`. Call `free(response.body)` after each request.
- In C and C++, initialize libcurl before use. Call `curl_global_cleanup()` after the last request.
- In Swift and TypeScript, use `await`.
- In languages with exceptions, handle transport errors separately from HTTP responses.

## Run the local tests

For the first eleven clients, install the tools in the first table and the libcurl development files.
Run these commands from the directory that contains this file.

```sh
npm ci --prefix typescript
make test
```

For the second group of ten clients, use macOS with the Xcode command line tools, Python 3, Ruby, .NET 8, JDK 17 or later, Maven, Dart 3.3 or later, PHP, Composer and Julia.
Run `make extended-test` to build and test these clients.
Run `make extended-package` to include their distribution files in `.build/packages/`.
For the last 20 clients, install the compilers and runtimes for the languages in the last table.
Use a Python virtual environment with `build`, `wheel`, `setuptools>=77`, `hy` and `Cython>=3`.
Install the Lua development headers, Clang, LDC, GNU Fortran, SBCL and the R package `curl`.
Set `LUA_INCLUDE` to the directory that contains `lua.h` if pkg-config cannot locate it.

1. Run `npm ci --prefix tests/more` to install the Node.js test tools.
2. Run `make more-test` to build the clients and run the HTTP tests.
3. Run `make more-package` to prepare the npm packages, Python wheels, R package, Haxelib ZIP and source archives.

Run `make package-all` to build and test all 41 clients and prepare the local packages.
These commands do not upload packages.

The test server checks authorization, paths, query parameters, JSON bodies, redirects and error responses.
The tests do not require a Verdictan account or a model provider.

## License

The [MIT License](LICENSE) applies to these SDKs.
