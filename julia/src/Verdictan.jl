module Verdictan

using Downloads

export Client, request, agents, gateways, teams, policies, models, chat, responses

struct Client
    base::String
    token::String
    transport::Downloads.Downloader

    function Client(url::AbstractString, token::AbstractString)
        origin = match(r"\A(https?://[^/@?#\s\\]+)(?:/v1)?/?\z", url)
        isnothing(origin) && throw(ArgumentError("Invalid Verdictan URL"))
        occursin(r"\A[!-~]+\z", token) || throw(ArgumentError("Invalid Verdictan token"))
        transport = Downloads.Downloader()
        transport.easy_hook = (easy, _) ->
            Downloads.Curl.setopt(easy, Downloads.Curl.CURLOPT_FOLLOWLOCATION, false)
        new(origin[1] * "/v1/", token, transport)
    end
end

Base.show(io::IO, c::Client) = print(io, "Verdictan.Client(", repr(c.base), ")")

function request(client::Client, method::AbstractString, path::AbstractString, body=nothing)
    occursin(r"\A[A-Z]+\z", method) || throw(ArgumentError("Invalid HTTP method"))
    headers = ["Authorization" => "Bearer " * client.token, "Accept" => "application/json"]
    output = IOBuffer()
    input = isnothing(body) ? nothing : IOBuffer(body)
    isnothing(body) || push!(headers, "Content-Type" => "application/json")
    result = Downloads.request(client.base * path; method, headers, input, output,
                               timeout=60, downloader=client.transport)
    return (status=result.status, body=String(take!(output)))
end

agents(client::Client) = request(client, "GET", "agents")
gateways(client::Client) = request(client, "GET", "gateways")
teams(client::Client) = request(client, "GET", "teams")
policies(client::Client) = request(client, "GET", "policies")
models(client::Client) = request(client, "GET", "models")
chat(client::Client, body::AbstractString) = request(client, "POST", "chat/completions", body)
responses(client::Client, body::AbstractString) = request(client, "POST", "responses", body)

end
