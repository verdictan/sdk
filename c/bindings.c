#include "verdictan.h"
#include <stdlib.h>

// A pointer-only interface for languages without C struct return types.
int vd_exchange(const char *base, const char *token, const char *method,
                const char *path, const char *body, char **data, size_t *size) {
    vd_response response = vd_request((vd_client){base, token}, method, path, body);
    if (response.error) {
        free(response.body);
        *data = NULL;
        *size = 0;
        return -(int)response.error;
    }
    *data = response.body;
    *size = response.size;
    return (int)response.status;
}

void vd_release(char *data) {
    free(data);
}
