type client
type response = { status : int; body : string }
val create : base:string -> token:string -> client
val request : ?body:string -> client -> string -> string -> response
val agents : client -> response
val gateways : client -> response
val teams : client -> response
val policies : client -> response
val models : client -> response
val chat : client -> string -> response
val responses : client -> string -> response
