#include "verdictan.h"
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

static size_t append(char *data, size_t width, size_t count, void *target) {
    vd_response *res = target;
    size_t size = width * count;
    if (size >= SIZE_MAX - res->size) return 0;
    char *buffer = realloc(res->body, res->size + size + 1);
    if (!buffer) return 0;
    memcpy(buffer + res->size, data, size);
    res->size += size;
    buffer[res->size] = 0;
    res->body = buffer;
    return size;
}

static int header(struct curl_slist **list, const char *value) {
    struct curl_slist *next = curl_slist_append(*list, value);
    if (!next) return 0;
    *list = next;
    return 1;
}

vd_response vd_request(vd_client client, const char *method, const char *path, const char *body) {
    vd_response res = {.error = CURLE_BAD_FUNCTION_ARGUMENT};
    if (!client.base || !client.token || !path || !method ||
        strpbrk(client.token, "\r\n") || strpbrk(method, "\r\n ")) return res;
    size_t prefix = !strncmp(client.base, "https://", 8) ? 8 :
                    !strncmp(client.base, "http://", 7) ? 7 : 0;
    if (!prefix) return res;
    size_t host = strcspn(client.base + prefix, "/?#@ \r\n\\");
    const char *suffix = client.base + prefix + host;
    if (!host || (*suffix && strcmp(suffix, "/") && strcmp(suffix, "/v1") &&
                  strcmp(suffix, "/v1/"))) return res;

    CURL *curl = curl_easy_init();
    if (!curl) {
        res.error = CURLE_FAILED_INIT;
        return res;
    }
    struct curl_slist *headers = NULL;
    char *url = malloc(prefix + host + strlen(path) + 5);
    char *auth = malloc(strlen(client.token) + sizeof("Authorization: Bearer "));
    res.error = CURLE_OUT_OF_MEMORY;
    if (!url || !auth) goto done;
    memcpy(url, client.base, prefix + host);
    strcpy(url + prefix + host, "/v1/");
    strcat(url, path);
    strcpy(auth, "Authorization: Bearer ");
    strcat(auth, client.token);
    if (!header(&headers, auth) || !header(&headers, "Accept: application/json") ||
        (body && !header(&headers, "Content-Type: application/json"))) goto done;

#define SET(option, value) do { \
    res.error = curl_easy_setopt(curl, option, value); \
    if (res.error != CURLE_OK) goto done; \
} while (0)
    SET(CURLOPT_URL, url);
    SET(CURLOPT_HTTPHEADER, headers);
    SET(CURLOPT_TIMEOUT, 60L);
    SET(CURLOPT_NOSIGNAL, 1L);
    SET(CURLOPT_WRITEFUNCTION, append);
    SET(CURLOPT_WRITEDATA, &res);
    if (body) SET(CURLOPT_POSTFIELDS, body);
    if (!strcmp(method, "HEAD")) SET(CURLOPT_NOBODY, 1L);
    SET(CURLOPT_CUSTOMREQUEST, method);
#undef SET
    res.error = curl_easy_perform(curl);
    if (res.error == CURLE_OK)
        res.error = curl_easy_getinfo(curl, CURLINFO_RESPONSE_CODE, &res.status);
done:
    curl_easy_cleanup(curl);
    curl_slist_free_all(headers);
    free(url);
    free(auth);
    return res;
}

vd_response vd_agents(vd_client client) {
    return vd_request(client, "GET", "agents", NULL);
}

vd_response vd_gateways(vd_client client) {
    return vd_request(client, "GET", "gateways", NULL);
}

vd_response vd_teams(vd_client client) {
    return vd_request(client, "GET", "teams", NULL);
}

vd_response vd_policies(vd_client client) {
    return vd_request(client, "GET", "policies", NULL);
}

vd_response vd_models(vd_client client) {
    return vd_request(client, "GET", "models", NULL);
}

vd_response vd_chat(vd_client client, const char *body) {
    return vd_request(client, "POST", "chat/completions", body);
}

vd_response vd_responses(vd_client client, const char *body) {
    return vd_request(client, "POST", "responses", body);
}
