#include "../c/verdictan.h"
#include <assert.h>
#include <stdlib.h>
#include <stdio.h>

static void show(vd_response r) {
    assert(!r.error);
    printf("%ld %s\n", r.status, r.body ? r.body : "");
    free(r.body);
}

int main(int argc, char **argv) {
    if (curl_global_init(CURL_GLOBAL_DEFAULT)) return 1;
    vd_client api = {argv[1], "control"}, gateway = {argv[2], "application"};
    show(vd_agents(api));
    show(vd_gateways(api));
    show(vd_teams(api));
    show(vd_policies(api));
    show(vd_models(gateway));
    show(vd_chat(gateway, argv[3]));
    show(vd_responses(gateway, argv[3]));
    show(vd_request(api, "GET", "agents?limit=1", NULL));
    curl_global_cleanup();
}
