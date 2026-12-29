program smoke
  use verdictan
  implicit none
  type(client) :: api, gateway
  character(1024) :: url, base, body
  call get_command_argument(1, url)
  call get_command_argument(2, base)
  call get_command_argument(3, body)
  api = new_client(trim(url), "control")
  gateway = new_client(trim(base), "application")
  call show(api%agents())
  call show(api%gateways())
  call show(api%teams())
  call show(api%policies())
  call show(gateway%models())
  call show(gateway%chat(trim(body)))
  call show(gateway%responses(trim(body)))
  call show(api%request("GET", "agents?limit=1"))
contains
  subroutine show(r)
    type(response), intent(in) :: r
    print '(I0,A,A)', r%status, " ", r%body
  end subroutine
end program
