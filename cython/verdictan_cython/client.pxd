cdef class Client:
    cdef object api
    cpdef request(self, str method, str path, str body=*)
    cpdef agents(self)
    cpdef gateways(self)
    cpdef teams(self)
    cpdef policies(self)
    cpdef models(self)
    cpdef chat(self, str body)
    cpdef responses(self, str body)
