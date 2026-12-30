#include <verdictan.hpp>
#include <iostream>

int main() {
    const char* url = std::getenv("VERDICTAN_API_URL");
    const char* token = std::getenv("VERDICTAN_API_TOKEN");
    if (!url || !token) return 2;
    try {
        auto result = verdictan::Client(url, token).agents();
        std::cout << result.status << '\n';
        return result.status == 200 ? 0 : 1;
    } catch (const std::runtime_error&) {
        return 1;
    }
}
