![Verdictan shield](https://verdictan.com/brand/logo-128.png)

# Verdictan for Dart

Use this client in a Dart application with access to `dart:io`.
It supports the Verdictan control-plane API and CLI gateway.

## Install from GitHub

Add this dependency to `pubspec.yaml`.

```yaml
dependencies:
  verdictan:
    git:
      url: https://github.com/verdictan/sdk.git
      path: dart
```

## List agents

1. Set `VERDICTAN_API_URL` to the [regional API URL](https://verdictan.com/docs/api/).
2. Set `VERDICTAN_API_TOKEN` to a token with the `agents:list` permission.

```dart
import 'dart:io';
import 'package:verdictan/verdictan.dart';

Future<void> main() async {
  final env = Platform.environment;
  final api = Client(env['VERDICTAN_API_URL']!, env['VERDICTAN_API_TOKEN']!);
  try {
    final result = await api.agents();
    if (result.status == 200) print(result.body);
  } finally {
    api.close();
  }
}
```

Use a separate client for the gateway. Supply the [agent URL](https://verdictan.com/docs/connect-your-application/) and the application token.
Use `models()` to list models. Supply a JSON string to `chat()` or `responses()` for nonstreaming requests.

The client returns the HTTP status and response body. It does not follow redirects.
