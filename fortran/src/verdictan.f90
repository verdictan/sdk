module verdictan
  use iso_c_binding
  implicit none
  private
  public :: client, response, new_client

  type :: response
    ! Negative status values identify transport errors.
    integer :: status
    character(:), allocatable :: body
  end type

  type :: client
    private
    character(:), allocatable :: base, token
  contains
    procedure, public :: request
    procedure, public :: agents
    procedure, public :: gateways
    procedure, public :: teams
    procedure, public :: policies
    procedure, public :: models
    procedure, public :: chat
    procedure, public :: responses
  end type

  interface
    function exchange(base, token, method, path, body, data, size) bind(c, name="vd_exchange")
      import
      character(kind=c_char), intent(in) :: base(*), token(*), method(*), path(*)
      type(c_ptr), value :: body
      type(c_ptr), intent(out) :: data
      integer(c_size_t), intent(out) :: size
      integer(c_int) :: exchange
    end function

    subroutine release(data) bind(c, name="vd_release")
      import
      type(c_ptr), value :: data
    end subroutine
  end interface
contains
  function new_client(base, token) result(api)
    character(*), intent(in) :: base, token
    type(client) :: api
    api%base = base
    api%token = token
  end function

  function request(self, method, path, body) result(res)
    class(client), intent(in) :: self
    character(*), intent(in) :: method, path
    character(*), optional, intent(in) :: body
    type(response) :: res
    type(c_ptr) :: data, input
    integer(c_size_t) :: n, i
    character(kind=c_char), pointer :: bytes(:)
    character(kind=c_char,len=:), allocatable, target :: payload

    input = c_null_ptr
    if (present(body)) then
      payload = body // c_null_char
      input = c_loc(payload)
    end if
    res%status = exchange(self%base // c_null_char, self%token // c_null_char, &
                          method // c_null_char, path // c_null_char, input, data, n)
    allocate(character(len=n) :: res%body)
    if (n > 0) then
      call c_f_pointer(data, bytes, [n])
      do i = 1, n
        res%body(i:i) = bytes(i)
      end do
    end if
    call release(data)
  end function

  function agents(self) result(res)
    class(client), intent(in) :: self
    type(response) :: res
    res = self%request("GET", "agents")
  end function

  function gateways(self) result(res)
    class(client), intent(in) :: self
    type(response) :: res
    res = self%request("GET", "gateways")
  end function

  function teams(self) result(res)
    class(client), intent(in) :: self
    type(response) :: res
    res = self%request("GET", "teams")
  end function

  function policies(self) result(res)
    class(client), intent(in) :: self
    type(response) :: res
    res = self%request("GET", "policies")
  end function

  function models(self) result(res)
    class(client), intent(in) :: self
    type(response) :: res
    res = self%request("GET", "models")
  end function

  function chat(self, body) result(res)
    class(client), intent(in) :: self
    character(*), intent(in) :: body
    type(response) :: res
    res = self%request("POST", "chat/completions", body)
  end function

  function responses(self, body) result(res)
    class(client), intent(in) :: self
    character(*), intent(in) :: body
    type(response) :: res
    res = self%request("POST", "responses", body)
  end function
end module
