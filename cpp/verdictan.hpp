#pragma once
#include "../c/verdictan.h"
#include <cstdlib>
#include <memory>
#include <stdexcept>
#include <string>
#include <utility>

namespace verdictan {
struct Response {
    long status;
    std::string body;
};

class Client {
    std::string base, token;

public:
    Client(std::string base, std::string token)
        : base(std::move(base)), token(std::move(token)) {}

    Response request(const std::string& method, const std::string& path,
                     const char* body = nullptr) const {
        auto result = vd_request({base.c_str(), token.c_str()}, method.c_str(), path.c_str(), body);
        std::unique_ptr<char, decltype(&std::free)> data(result.body, std::free);
        if (result.error) throw std::runtime_error(curl_easy_strerror(result.error));
        return {result.status, std::string(data ? data.get() : "", result.size)};
    }

    Response agents() const {
        return request("GET", "agents");
    }

    Response gateways() const {
        return request("GET", "gateways");
    }

    Response teams() const {
        return request("GET", "teams");
    }

    Response policies() const {
        return request("GET", "policies");
    }

    Response models() const {
        return request("GET", "models");
    }

    Response chat(const std::string& body) const {
        return request("POST", "chat/completions", body.c_str());
    }

    Response responses(const std::string& body) const {
        return request("POST", "responses", body.c_str());
    }
};
} // namespace verdictan
