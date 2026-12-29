package verdictan.groovy

import groovy.transform.CompileStatic
import java.net.http.*
import java.time.Duration

@CompileStatic
final class Client {
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(60)).build()
    private final String base
    private final String token

    Client(String base, String token) {
        URI uri = URI.create(base)
        if (!(uri.scheme in ['https', 'http']) || !uri.host || uri.userInfo != null ||
            uri.query != null || uri.fragment != null || !(uri.path ==~ /(?:\/v1)?\/?/)) {
            throw new IllegalArgumentException('Invalid Verdictan URL')
        }
        this.base = uri.scheme + '://' + uri.rawAuthority + '/v1/'
        this.token = token
    }

    Map request(String method, String path, String body = null) {
        def builder = HttpRequest.newBuilder(URI.create(base + path))
            .timeout(Duration.ofSeconds(60))
            .header('Authorization', 'Bearer ' + token)
            .header('Accept', 'application/json')
        if (body != null) builder.header('Content-Type', 'application/json')
        def publisher = body == null ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(body)
        def response = http.send(builder.method(method, publisher).build(), HttpResponse.BodyHandlers.ofString())
        [status: response.statusCode(), body: response.body()]
    }

    Map agents() { request('GET', 'agents') }
    Map gateways() { request('GET', 'gateways') }
    Map teams() { request('GET', 'teams') }
    Map policies() { request('GET', 'policies') }
    Map models() { request('GET', 'models') }
    Map chat(String body) { request('POST', 'chat/completions', body) }
    Map responses(String body) { request('POST', 'responses', body) }
}
