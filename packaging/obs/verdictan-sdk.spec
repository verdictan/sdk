Name:           verdictan-sdk
Version:        0.1.2
Release:        0
Summary:        C and C++ clients for the Verdictan gateway and API
License:        MIT
URL:            https://verdictan.com/docs/api/
Source0:        https://github.com/verdictan/sdk/archive/refs/tags/v%{version}.tar.gz#/verdictan-sdk-%{version}.tar.gz
Source1:        smoke.cpp
BuildRequires:  gcc-c++
BuildRequires:  libcurl-devel

%description
List agents, gateways, teams and policies and send model requests through
a Verdictan gateway from C and C++ applications.

%package -n libverdictan0
Summary:        Shared library for the Verdictan gateway and API

%description -n libverdictan0
Use the Verdictan HTTP transport to send requests to the gateway and API.

%package devel
Summary:        C and C++ development files for the Verdictan API
Requires:       libcurl-devel
Requires:       libverdictan0 = %{version}-%{release}

%description devel
Build C and C++ applications that use the Verdictan API and gateway.

%prep
%setup -q -n sdk-%{version}
sed -i 's|../c/verdictan.h|verdictan.h|' cpp/verdictan.hpp

%build
gcc %{optflags} -std=c11 -shared -fPIC c/verdictan.c c/bindings.c -Wl,-soname,libverdictan.so.0 -lcurl -o libverdictan.so.0
ln -s libverdictan.so.0 libverdictan.so

%check
g++ %{optflags} -std=c++11 -Icpp -Ic %{SOURCE1} -L. -lverdictan -lcurl -o smoke
LD_LIBRARY_PATH=. ./smoke

%install
install -Dm755 libverdictan.so.0 -t %{buildroot}%{_libdir}
ln -s libverdictan.so.0 %{buildroot}%{_libdir}/libverdictan.so
install -Dm644 c/verdictan.h cpp/verdictan.hpp -t %{buildroot}%{_includedir}

%post -n libverdictan0 -p /sbin/ldconfig
%postun -n libverdictan0 -p /sbin/ldconfig

%files -n libverdictan0
%license LICENSE
%{_libdir}/libverdictan.so.0

%files devel
%doc README.md
%{_libdir}/libverdictan.so
%{_includedir}/verdictan.h
%{_includedir}/verdictan.hpp

%changelog
