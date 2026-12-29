package verdictan;

import js.lib.Promise;

typedef Response = {status:Int, body:String};

@:jsRequire("@verdictan.com/javascript", "Client")
extern class Client {
    public function new(url:String, token:String);
    public function request(method:String, path:String, ?body:String):Promise<Response>;
    public function agents():Promise<Response>;
    public function gateways():Promise<Response>;
    public function teams():Promise<Response>;
    public function policies():Promise<Response>;
    public function models():Promise<Response>;
    public function chat(body:String):Promise<Response>;
    public function responses(body:String):Promise<Response>;
}
