require "net/http"

module Verdictan
  Response = Struct.new(:status, :body)

  class Client
    def initialize(base, token)
      @url = URI(base)
      unless @url.is_a?(URI::HTTP) && @url.host && !@url.userinfo &&
             !@url.query && !@url.fragment && ["", "/", "/v1", "/v1/"].include?(@url.path)
        raise ArgumentError, "Invalid Verdictan URL"
      end
      @token = token
    end

    def request(method, path, body = nil)
      headers = {"Authorization" => "Bearer #{@token}", "Accept" => "application/json"}
      headers["Content-Type"] = "application/json" if body
      req = Net::HTTPGenericRequest.new(method, !body.nil?, method != "HEAD", "/v1/#{path}", headers)
      result = Net::HTTP.start(@url.hostname, @url.port, use_ssl: @url.scheme == "https") do |http|
        http.max_retries = 0
        http.request(req, body)
      end
      Response.new(result.code.to_i, result.body.to_s)
    end

    def agents
      request("GET", "agents")
    end

    def gateways
      request("GET", "gateways")
    end

    def teams
      request("GET", "teams")
    end

    def policies
      request("GET", "policies")
    end

    def models
      request("GET", "models")
    end

    def chat(body)
      request("POST", "chat/completions", body)
    end

    def responses(body)
      request("POST", "responses", body)
    end
  end
end
