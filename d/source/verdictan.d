module verdictan;

import std.string : toStringz;
import std.exception : enforce;

private extern(C) {
    int vd_exchange(const char* base, const char* token, const char* method,
                    const char* path, const char* body, char** data, size_t* size);
    void vd_release(char* data);
}

struct Response {
    int status;
    string body;
}

struct Client {
    private string base;
    private string token;

    this(string url, string credential) {
        base = url;
        token = credential;
    }

    Response request(string method, string path, string body = null) const {
        char* data;
        size_t size;
        auto status = vd_exchange(base.toStringz, token.toStringz, method.toStringz,
                                  path.toStringz, body is null ? null : body.toStringz,
                                  &data, &size);
        enforce(status >= 0, "Verdictan request failed");
        scope(exit) vd_release(data);
        return Response(status, size ? data[0 .. size].idup : "");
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

    Response chat(string body) const {
        return request("POST", "chat/completions", body);
    }

    Response responses(string body) const {
        return request("POST", "responses", body);
    }
}
