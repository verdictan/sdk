-module(verdictan_erlang).
-export([new/2, request/4, agents/1, gateways/1, teams/1, policies/1,
         models/1, chat/2, responses/2]).

new(Base, Token) when is_binary(Base), is_binary(Token) ->
    {match, [Origin]} = re:run(Base, <<"^(https?://[^/@?#\\s\\\\]+)(?:/v1)?/?\\z">>,
                               [{capture, [1], binary}]),
    match = re:run(Token, <<"^[!-~]+\\z">>, [{capture, none}]),
    {ok, _} = application:ensure_all_started(inets),
    {ok, _} = application:ensure_all_started(ssl),
    {<<Origin/binary, "/v1/">>, Token}.

request({Base, Token}, Verb, Path, Body) ->
    Method = case Verb of
        <<"GET">> -> get;
        <<"POST">> -> post;
        <<"PUT">> -> put;
        <<"PATCH">> -> patch;
        <<"DELETE">> -> delete;
        <<"HEAD">> -> head;
        <<"OPTIONS">> -> options
    end,
    Url = binary_to_list(<<Base/binary, Path/binary>>),
    Headers = [{"authorization", "Bearer " ++ binary_to_list(Token)},
               {"accept", "application/json"}],
    Request = case Body of
        <<>> -> {Url, Headers};
        _ -> {Url, Headers, "application/json", Body}
    end,
    Options = [{autoredirect, false}, {timeout, 60000}, {ssl, httpc:ssl_verify_host_options(true)}],
    case httpc:request(Method, Request, Options, [{body_format, binary}]) of
        {ok, {{_, Status, _}, _, Data}} -> {ok, {response, Status, Data}};
        {error, _} -> {error, <<"Verdictan request failed">>}
    end.

agents(Client) -> request(Client, <<"GET">>, <<"agents">>, <<>>).
gateways(Client) -> request(Client, <<"GET">>, <<"gateways">>, <<>>).
teams(Client) -> request(Client, <<"GET">>, <<"teams">>, <<>>).
policies(Client) -> request(Client, <<"GET">>, <<"policies">>, <<>>).
models(Client) -> request(Client, <<"GET">>, <<"models">>, <<>>).
chat(Client, Body) -> request(Client, <<"POST">>, <<"chat/completions">>, Body).
responses(Client, Body) -> request(Client, <<"POST">>, <<"responses">>, Body).
