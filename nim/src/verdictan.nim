{.passL: "-lverdictan_http -lcurl".}

type
  Client* = object
    base, token: string
  Response* = object
    status*: int
    body*: string

proc exchange(base, token, verb, path, body: cstring, data: ptr cstring,
              size: ptr csize_t): cint {.cdecl, importc: "vd_exchange".}
proc release(data: cstring) {.cdecl, importc: "vd_release".}

proc newClient*(base, token: string): Client =
  Client(base: base, token: token)

proc request*(client: Client, verb, path: string, body = ""): Response =
  var data: cstring
  var size: csize_t
  let payload = if body.len == 0: nil else: body.cstring
  let status = exchange(client.base, client.token, verb, path, payload, addr data, addr size)
  if status < 0:
    raise newException(IOError, "Verdictan request failed: " & $status)
  defer: release(data)
  result.status = status
  result.body = newString(int(size))
  if size > 0: copyMem(addr result.body[0], data, int(size))

proc agents*(client: Client): Response =
  client.request("GET", "agents")
proc gateways*(client: Client): Response =
  client.request("GET", "gateways")
proc teams*(client: Client): Response =
  client.request("GET", "teams")
proc policies*(client: Client): Response =
  client.request("GET", "policies")
proc models*(client: Client): Response =
  client.request("GET", "models")
proc chat*(client: Client, body: string): Response =
  client.request("POST", "chat/completions", body)
proc responses*(client: Client, body: string): Response =
  client.request("POST", "responses", body)
