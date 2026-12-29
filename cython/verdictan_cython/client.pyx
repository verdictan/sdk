from verdictan import Client as Transport

cdef class Client:
    def __init__(self, str url, str token):
        self.api = Transport(url, token)

    cpdef request(self, str method, str path, str body=None):
        return self.api.request(method, path, body)

    cpdef agents(self):
        return self.api.agents()

    cpdef gateways(self):
        return self.api.gateways()

    cpdef teams(self):
        return self.api.teams()

    cpdef policies(self):
        return self.api.policies()

    cpdef models(self):
        return self.api.models()

    cpdef chat(self, str body):
        return self.api.chat(body)

    cpdef responses(self, str body):
        return self.api.responses(body)
