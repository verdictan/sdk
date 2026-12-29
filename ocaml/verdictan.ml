type client = { base : string; token : string }
type response = { status : int; body : string }

external send : string -> string -> string -> string -> string option -> response
  = "verdictan_request"

let create ~base ~token = { base; token }
let request ?body client meth path = send client.base client.token meth path body

let agents c = request c "GET" "agents"
let gateways c = request c "GET" "gateways"
let teams c = request c "GET" "teams"
let policies c = request c "GET" "policies"
let models c = request c "GET" "models"
let chat c body = request ~body c "POST" "chat/completions"
let responses c body = request ~body c "POST" "responses"
