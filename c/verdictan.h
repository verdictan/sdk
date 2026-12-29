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

// Foreign language bindings link bindings.c and verdictan.c.
// vd_exchange returns the HTTP status or a negative CURLcode.
// Pass the returned buffer to vd_release after use.
int vd_exchange(const char *base, const char *token, const char *method,
                const char *path, const char *body, char **data, size_t *size);
void vd_release(char *data);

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
