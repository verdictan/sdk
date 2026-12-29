import 'dart:convert';
import 'dart:io';

typedef Response = ({int status, String body});

class Client {
  final String _prefix;
  final String _token;
  final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 60);

  Client(String url, this._token) : _prefix = _base(url) {
    if (_token.isEmpty || _token.contains(RegExp(r'[^!-~]'))) {
      throw ArgumentError('Invalid Verdictan token');
    }
  }

  static String _base(String url) {
    final uri = Uri.parse(url);
    if (!['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        !['', '/', '/v1', '/v1/'].contains(uri.path)) {
      throw ArgumentError('Invalid Verdictan URL');
    }
    return '${uri.origin}/v1/';
  }

  Future<Response> request(String method, String path, [String? body]) async {
    final uri = Uri.parse('$_prefix$path');
    if (!uri.toString().startsWith(_prefix))
      throw ArgumentError('Invalid request path');
    final req = await _http.openUrl(method, uri);
    req.followRedirects = false;
    req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_token');
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (body != null) {
      final bytes = utf8.encode(body);
      req.headers.contentType = ContentType.json;
      req.contentLength = bytes.length;
      req.add(bytes);
    }
    const timeout = Duration(seconds: 60);
    final res = await req.close().timeout(timeout, onTimeout: () {
      req.abort();
      throw const HttpException('Verdictan request timed out');
    });
    final text = await utf8.decoder.bind(res.timeout(timeout)).join();
    return (status: res.statusCode, body: text);
  }

  Future<Response> agents() => request('GET', 'agents');
  Future<Response> gateways() => request('GET', 'gateways');
  Future<Response> teams() => request('GET', 'teams');
  Future<Response> policies() => request('GET', 'policies');
  Future<Response> models() => request('GET', 'models');
  Future<Response> chat(String body) =>
      request('POST', 'chat/completions', body);
  Future<Response> responses(String body) => request('POST', 'responses', body);

  void close() => _http.close(force: true);
}
