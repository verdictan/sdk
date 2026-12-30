![Verdictan shield](https://verdictan.com/brand/logo-128.png)

# Verdictan for PlatformIO

Use the C and C++ clients on native hosts with libcurl.

1. Install the libcurl development files.
2. Add these settings to `platformio.ini`.

```ini
[env:native]
platform = native
lib_deps = helloverdictan/Verdictan
build_flags = -lcurl
```

3. Set `VERDICTAN_API_URL` to the [regional API URL](https://verdictan.com/docs/api/).
4. Set `VERDICTAN_API_TOKEN` to a token with the `agents:list` permission.
5. Run the [example](https://github.com/verdictan/sdk/tree/main/packaging/platformio/examples/agents).

See the [C source](https://github.com/verdictan/sdk/tree/main/c) and [C++ header](https://github.com/verdictan/sdk/tree/main/cpp).
