-module(verdictan).
-compile([no_auto_import, nowarn_ignored, nowarn_unused_vars, nowarn_unused_function, nowarn_nomatch, inline]).
-export([new/2, request/4, agents/1, gateways/1, teams/1, policies/1, models/1, chat/2, responses/2]).
-export_type([client/0, response/0]).

-type client() :: any().

-type response() :: {response, integer(), binary()}.

-spec new(binary(), binary()) -> client().
new(Base, Token) ->
    verdictan_erlang:new(Base, Token).

-spec request(client(), binary(), binary(), binary()) -> {ok, response()} | {error, binary()}.
request(Client, Method, Path, Body) ->
    verdictan_erlang:request(Client, Method, Path, Body).

-spec agents(client()) -> {ok, response()} | {error, binary()}.
agents(Client) ->
    verdictan_erlang:request(Client, ~"GET", ~"agents", ~"").

-spec gateways(client()) -> {ok, response()} | {error, binary()}.
gateways(Client) ->
    verdictan_erlang:request(Client, ~"GET", ~"gateways", ~"").

-spec teams(client()) -> {ok, response()} | {error, binary()}.
teams(Client) ->
    verdictan_erlang:request(Client, ~"GET", ~"teams", ~"").

-spec policies(client()) -> {ok, response()} | {error, binary()}.
policies(Client) ->
    verdictan_erlang:request(Client, ~"GET", ~"policies", ~"").

-spec models(client()) -> {ok, response()} | {error, binary()}.
models(Client) ->
    verdictan_erlang:request(Client, ~"GET", ~"models", ~"").

-spec chat(client(), binary()) -> {ok, response()} | {error, binary()}.
chat(Client, Body) ->
    verdictan_erlang:request(Client, ~"POST", ~"chat/completions", Body).

-spec responses(client(), binary()) -> {ok, response()} | {error, binary()}.
responses(Client, Body) ->
    verdictan_erlang:request(Client, ~"POST", ~"responses", Body).

