#!/usr/bin/env escript
%%! -pa .build/clients .build/clients/gleam/build/dev/erlang/verdictan_gleam/ebin
main([Url, Base, Payload]) ->
    Module = case filename:basename(escript:script_name()) of
        "gleam.erl" -> verdictan;
        _ -> verdictan_erlang
    end,
    Api = Module:new(list_to_binary(Url), <<"control">>),
    Gateway = Module:new(list_to_binary(Base), <<"application">>),
    Body = unicode:characters_to_binary(Payload),
    Results = [Module:agents(Api), Module:gateways(Api), Module:teams(Api),
               Module:policies(Api), Module:models(Gateway), Module:chat(Gateway, Body),
               Module:responses(Gateway, Body), Module:request(Api, <<"GET">>, <<"agents?limit=1">>, <<>>)],
    lists:foreach(fun({ok, {response, Status, Data}}) ->
        io:format("~B ~s~n", [Status, Data])
    end, Results).
