#include <lua.h>
#include <lauxlib.h>
#include <stdlib.h>
#include "../c/verdictan.h"

static int request(lua_State *L) {
    vd_client client = {luaL_checkstring(L, 1), luaL_checkstring(L, 2)};
    const char *method = luaL_checkstring(L, 3);
    const char *path = luaL_checkstring(L, 4);
    vd_response response = vd_request(client, method, path, luaL_optstring(L, 5, NULL));
    if (response.error) {
        free(response.body);
        return luaL_error(L, "%s", curl_easy_strerror(response.error));
    }
    lua_createtable(L, 0, 2);
    lua_pushinteger(L, response.status);
    lua_setfield(L, -2, "status");
    lua_pushlstring(L, response.body ? response.body : "", response.size);
    free(response.body);
    lua_setfield(L, -2, "body");
    return 1;
}

int luaopen_verdictan_http(lua_State *L) {
    lua_pushcfunction(L, request);
    return 1;
}
