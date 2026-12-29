#include "../cpp/verdictan.hpp"
#include <iostream>

int main(int argc, char **argv) {
    if (curl_global_init(CURL_GLOBAL_DEFAULT)) return 1;
    verdictan::Client api(argv[1], "control"), gateway(argv[2], "application");
    for (auto r : {api.agents(), api.gateways(), api.teams(), api.policies(),
                   gateway.models(), gateway.chat(argv[3]), gateway.responses(argv[3]),
                   api.request("GET", "agents?limit=1")})
        std::cout << r.status << " " << r.body << "\n";
    curl_global_cleanup();
}
