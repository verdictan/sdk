#pragma once
#include <curl/curl.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct {
    const char *base;
    const char *token;
} vd_client;

typedef struct {
    long status;
    char *body;
    size_t size;
    CURLcode error;
} vd_response;

// Call free(response.body) after each request, including requests that fail.
vd_response vd_request(vd_client client, const char *method, const char *path, const char *body);
vd_response vd_agents(vd_client client);
vd_response vd_gateways(vd_client client);
vd_response vd_teams(vd_client client);
vd_response vd_policies(vd_client client);
vd_response vd_models(vd_client client);
vd_response vd_chat(vd_client client, const char *body);
vd_response vd_responses(vd_client client, const char *body);

#ifdef __cplusplus
}
#endif
