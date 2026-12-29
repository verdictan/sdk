package verdictan;

import java.io.IOException;
import java.net.URI;
import java.net.http.*;
import java.time.Duration;
import java.nio.charset.StandardCharsets;

public final class Client {
    public record Response(int status, String body) {}

    private final HttpClient http = HttpClient.newBuilder()
        .connectTimeout(Duration.ofSeconds(60)).build();
    private final String base;
    private final String token;

    public Client(String base, String token) {
        URI url = URI.create(base);
        if (!("https".equals(url.getScheme()) || "http".equals(url.getScheme()))
                || url.getHost() == null || url.getUserInfo() != null
                || url.getQuery() != null || url.getFragment() != null
                || !url.getPath().matches("(/v1)?/?")) {
            throw new IllegalArgumentException("Invalid Verdictan URL");
        }
        this.base = url.getScheme() + "://" + url.getRawAuthority() + "/v1/";
        this.token = token;
    }

    public Response request(String method, String path, String body)
            throws IOException, InterruptedException {
        var builder = HttpRequest.newBuilder(URI.create(base + path))
            .timeout(Duration.ofSeconds(60))
            .header("Authorization", "Bearer " + token)
            .header("Accept", "application/json");
        if (body != null) builder.header("Content-Type", "application/json");
        var request = builder.method(method, body == null
            ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(body));
        var result = http.send(request.build(), HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
        return new Response(result.statusCode(), result.body());
    }

    public Response agents() throws IOException, InterruptedException {
        return request("GET", "agents", null);
    }

    public Response gateways() throws IOException, InterruptedException {
        return request("GET", "gateways", null);
    }

    public Response teams() throws IOException, InterruptedException {
        return request("GET", "teams", null);
    }

    public Response policies() throws IOException, InterruptedException {
        return request("GET", "policies", null);
    }

    public Response models() throws IOException, InterruptedException {
        return request("GET", "models", null);
    }

    public Response chat(String body) throws IOException, InterruptedException {
        return request("POST", "chat/completions", body);
    }

    public Response responses(String body) throws IOException, InterruptedException {
        return request("POST", "responses", body);
    }
}
