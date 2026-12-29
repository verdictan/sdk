defmodule Verdictan.MixProject do
  use Mix.Project

  def project do
    [app: :verdictan, version: "0.1.0", elixir: "~> 1.15",
     description: "Verdictan gateway and control-plane API client",
     package: [licenses: ["MIT"], links: %{"GitHub" => "https://github.com/verdictan/sdk"}],
     deps: [{:verdictan_erlang, "~> 0.1.0"}]]
  end
end
