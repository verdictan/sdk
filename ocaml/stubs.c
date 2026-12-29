#include <caml/alloc.h>
#include <caml/fail.h>
#include <caml/memory.h>
#include <caml/mlvalues.h>

extern int vd_exchange(const char *, const char *, const char *, const char *,
                       const char *, char **, size_t *);
extern void vd_release(char *);

CAMLprim value verdictan_request(value base, value token, value method, value path, value body) {
    CAMLparam5(base, token, method, path, body);
    CAMLlocal2(text, result);
    char *data;
    size_t size;
    int status = vd_exchange(String_val(base), String_val(token), String_val(method),
                             String_val(path), Is_block(body) ? String_val(Field(body, 0)) : NULL,
                             &data, &size);
    if (status < 0) caml_failwith("Verdictan request failed");
    text = caml_alloc_initialized_string(size, data ? data : "");
    vd_release(data);
    result = caml_alloc_tuple(2);
    Store_field(result, 0, Val_int(status));
    Store_field(result, 1, text);
    CAMLreturn(result);
}
