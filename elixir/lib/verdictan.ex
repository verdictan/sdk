defmodule Verdictan do
  @moduledoc "Client for the Verdictan gateway and control-plane API."
  def new(base, token), do: :verdictan_erlang.new(base, token)

  def request(client, method, path, body \\ "") do
    case :verdictan_erlang.request(client, method, path, body) do
      {:ok, {:response, status, data}} -> {:ok, %{status: status, body: data}}
      {:error, _} = error -> error
    end
  end

  def agents(client), do: request(client, "GET", "agents")
  def gateways(client), do: request(client, "GET", "gateways")
  def teams(client), do: request(client, "GET", "teams")
  def policies(client), do: request(client, "GET", "policies")
  def models(client), do: request(client, "GET", "models")
  def chat(client, body), do: request(client, "POST", "chat/completions", body)
  def responses(client, body), do: request(client, "POST", "responses", body)
end
