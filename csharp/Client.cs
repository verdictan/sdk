using System;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

namespace Verdictan;

public sealed record Response(int Status, string Body);

public sealed class Client
{
    private static readonly HttpClient Http = new(new SocketsHttpHandler
    {
        AllowAutoRedirect = false,
        UseCookies = false,
        PooledConnectionLifetime = TimeSpan.FromMinutes(5)
    }) { Timeout = TimeSpan.FromSeconds(60) };
    private readonly string prefix;
    private readonly AuthenticationHeaderValue auth;

    public Client(string url, string token)
    {
        var uri = new Uri(url, UriKind.Absolute);
        if (uri.Scheme is not ("http" or "https") || uri.UserInfo != "" ||
            uri.Query != "" || uri.Fragment != "" || uri.AbsolutePath is not ("/" or "/v1" or "/v1/"))
            throw new ArgumentException("Invalid Verdictan URL", nameof(url));
        ArgumentException.ThrowIfNullOrWhiteSpace(token);
        prefix = uri.GetLeftPart(UriPartial.Authority) + "/v1/";
        auth = new AuthenticationHeaderValue("Bearer", token);
    }

    public async Task<Response> RequestAsync(string method, string path, string? body = null, CancellationToken ct = default)
    {
        var uri = new Uri(prefix + path);
        if (!uri.AbsoluteUri.StartsWith(prefix, StringComparison.Ordinal) || uri.Fragment != "")
            throw new ArgumentException("Use a path relative to /v1/", nameof(path));
        using var request = new HttpRequestMessage(new HttpMethod(method), uri);
        request.Headers.Authorization = auth;
        request.Headers.Accept.ParseAdd("application/json");
        if (body != null) request.Content = new StringContent(body, Encoding.UTF8, "application/json");
        using var response = await Http.SendAsync(request, ct).ConfigureAwait(false);
        return new Response((int)response.StatusCode, await response.Content.ReadAsStringAsync(ct).ConfigureAwait(false));
    }

    public Task<Response> AgentsAsync(CancellationToken ct = default) =>
        RequestAsync("GET", "agents", null, ct);
    public Task<Response> GatewaysAsync(CancellationToken ct = default) =>
        RequestAsync("GET", "gateways", null, ct);
    public Task<Response> TeamsAsync(CancellationToken ct = default) =>
        RequestAsync("GET", "teams", null, ct);
    public Task<Response> PoliciesAsync(CancellationToken ct = default) =>
        RequestAsync("GET", "policies", null, ct);
    public Task<Response> ModelsAsync(CancellationToken ct = default) =>
        RequestAsync("GET", "models", null, ct);
    public Task<Response> ChatAsync(string body, CancellationToken ct = default) =>
        RequestAsync("POST", "chat/completions", body, ct);
    public Task<Response> ResponsesAsync(string body, CancellationToken ct = default) =>
        RequestAsync("POST", "responses", body, ct);
}
