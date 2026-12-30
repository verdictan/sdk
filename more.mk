MORE = .build/clients
export NODE_PATH := $(CURDIR)/.build/node_modules:$(CURDIR)/tests/more/node_modules:$(NODE_PATH)
export PATH := $(CURDIR)/tests/more/node_modules/.bin:$(PATH)

.PHONY: node-clients
node-clients:
	mkdir -p $(MORE) .build/node_modules/@verdictan.com
	ln -sfn ../../../javascript .build/node_modules/@verdictan.com/javascript
	cd rescript && rescript build
	haxe -cp haxe/src -cp tests/more -main Smoke -js $(MORE)/haxe.js

.PHONY: client-check
client-check:
	python3 tests/test.py --more $(CLIENTS)

.PHONY: python-clients
python-clients:
	mkdir -p $(MORE) .build/packages
	python3 -m build --no-isolation --wheel -o .build/packages hy
	python3 -m build --no-isolation --wheel -o .build/packages cython
	python3 -m zipfile -e "$$(ls -t .build/packages/verdictan_cython-*.whl | head -1)" $(MORE)
	python3 -m zipfile -e .build/packages/verdictan_hy-0.1.0-py3-none-any.whl $(MORE)

.PHONY: beam-clients
beam-clients:
	mkdir -p $(MORE)/gleam
	erlc -Werror -o $(MORE) erlang/src/*.erl
	elixirc --ignore-module-conflict -pa $(MORE) -o $(MORE) elixir/lib/*.ex
	cp -R gleam/src $(MORE)/gleam/
	cp erlang/src/verdictan_erlang.erl $(MORE)/gleam/src/
	sed '/^verdictan_erlang = /d' gleam/gleam.toml > $(MORE)/gleam/gleam.toml
	cd $(MORE)/gleam && gleam build

export LUA_PATH := $(CURDIR)/lua/?.lua;$(CURDIR)/$(MORE)/?.lua;;
export LUA_CPATH := $(CURDIR)/$(MORE)/?.so;;
export R_LIBS := $(CURDIR)/$(MORE)/R
LUA_INCLUDE ?= $(shell pkg-config --variable=includedir lua)
LUA_LINK = $(shell test "$$(uname)" = Darwin && echo '-undefined dynamic_lookup')
.PHONY: lua-clients r-client
lua-clients:
	mkdir -p $(MORE)
	$(CC) -shared -fPIC $(LUA_LINK) -I"$(LUA_INCLUDE)" lua/transport.c c/verdictan.c -lcurl -o $(MORE)/verdictan_http.so
	fennel --compile fennel/verdictan_fennel.fnl > $(MORE)/verdictan_fennel.lua

r-client:
	mkdir -p $(MORE)/R .build/packages
	cd .build/packages && R CMD build ../../r
	R CMD INSTALL -l $(MORE)/R .build/packages/verdictan_0.1.0.tar.gz

.PHONY: native-http nim-client d-client ocaml-client
native-http:
	mkdir -p $(MORE)
	$(CC) -fPIC -c c/verdictan.c -o $(MORE)/http.o
	$(CC) -fPIC -c c/bindings.c -o $(MORE)/bindings.o
	ar rcs $(MORE)/libverdictan_http.a $(MORE)/http.o $(MORE)/bindings.o
	$(CC) -shared $(MORE)/http.o $(MORE)/bindings.o -lcurl -o $(MORE)/libverdictan_http.so

nim-client: native-http
	nim c --nimcache:$(MORE)/nimcache --parallelBuild:1 --clang.exe:$(CC) --clang.linkerexe:$(CC) --cc:clang --path:nim/src --passL:-L$(CURDIR)/$(MORE) --out:$(MORE)/nim tests/more/client.nim

d-client: native-http
	ldc2 d/source/verdictan.d tests/more/client.d $(MORE)/libverdictan_http.a -L-lcurl -of=$(MORE)/d

ocaml-client: native-http
	cp ocaml/verdictan.ml ocaml/verdictan.mli tests/more/client.ml $(MORE)/
	$(CC) -I"$$(ocamlc -where)" -c ocaml/stubs.c -o $(MORE)/stubs.o
	cd $(MORE) && ocamlc -cc $(CC) -custom verdictan.mli verdictan.ml client.ml stubs.o -cclib -lverdictan_http -ccopt -L. -cclib -lcurl -o ocaml

export VERDICTAN_HTTP_LIBRARY := $(CURDIR)/$(MORE)/libverdictan_http.so
.PHONY: fortran-client
fortran-client: native-http
	gfortran -J$(MORE) fortran/src/verdictan.f90 tests/more/client.f90 $(MORE)/libverdictan_http.a -lcurl -o $(MORE)/fortran

.PHONY: more-build more-test more-package
more-build: node-clients python-clients beam-clients lua-clients r-client nim-client d-client ocaml-client fortran-client

more-test: more-build
	python3 tests/test.py --more

more-package: more-test
	@set -e; for dir in javascript coffeescript livescript clojurescript rescript; do \
		(cd $$dir && npm pack --ignore-scripts --pack-destination ../.build/packages); \
	done
	cd haxe && zip -q ../.build/packages/verdictan-haxe-0.1.1.zip haxelib.json LICENSE src/verdictan/Client.hx
	@set -e; for dir in erlang elixir gleam powershell lua fennel nim d ocaml commonlisp fortran; do \
		case "$$dir" in \
		  erlang) files="erlang/src erlang/rebar.config" ;; \
		  elixir) files="elixir/lib elixir/mix.exs erlang/src erlang/rebar.config erlang/LICENSE" ;; \
		  gleam) files="gleam/src gleam/gleam.toml erlang/src erlang/rebar.config erlang/LICENSE" ;; \
		  powershell) files="powershell/Verdictan.psd1 powershell/Verdictan.psm1" ;; \
		  lua) files="lua/*.rockspec lua/*.lua lua/transport.c c/verdictan.h c/verdictan.c" ;; \
		  fennel) files="fennel/*.rockspec fennel/*.fnl" ;; \
		  nim) files="nim/src nim/*.nimble" ;; \
		  d) files="d/source d/dub.json" ;; \
		  ocaml) files="ocaml/dune ocaml/dune-project ocaml/*.opam ocaml/*.ml ocaml/*.mli ocaml/stubs.c" ;; \
		  commonlisp) files="commonlisp/*.asd commonlisp/*.lisp" ;; \
		  fortran) files="fortran/src fortran/fpm.toml" ;; \
		esac; \
		case "$$dir" in nim|d|ocaml|commonlisp|fortran) files="$$files c/verdictan.c c/verdictan.h c/bindings.c" ;; esac; \
		COPYFILE_DISABLE=1 tar -czf .build/packages/verdictan-$$dir-0.1.0.tar.gz $$dir/LICENSE $$files; \
	done

# Generate the Erlang files for Hex without publishing or vendoring the dependency.
.PHONY: gleam-hex-sources
gleam-hex-sources:
	mkdir -p .build/hex/gleam .build/hex/erlang packaging/gleam/src packaging/gleam/include
	cp -R gleam/src .build/hex/gleam/
	sed 's|^verdictan_erlang = .*|verdictan_erlang = { path = "../erlang" }|' gleam/gleam.toml > .build/hex/gleam/gleam.toml
	printf '%s\n' 'name = "verdictan_erlang"' 'version = "0.1.0"' 'target = "erlang"' > .build/hex/erlang/gleam.toml
	cp -R erlang/src .build/hex/erlang/
	cd .build/hex/gleam && gleam build
	cp .build/hex/gleam/build/dev/erlang/verdictan_gleam/ebin/verdictan_gleam.app packaging/gleam/src/verdictan_gleam.app.src
	mkdir -p .build/hex/export
	cp -R gleam/src .build/hex/export/
	sed '/^verdictan_erlang = /d' gleam/gleam.toml > .build/hex/export/gleam.toml
	cd .build/hex/export && gleam export hex-tarball
	tar -xOf .build/hex/export/build/verdictan_gleam-0.1.0.tar contents.tar.gz | tar -xzf - -C packaging/gleam src/verdictan.erl include/verdictan_Response.hrl

.PHONY: jsr-package platformio-package
jsr-package:
	mkdir -p .build/jsr
	cp packaging/jsr/jsr.json packaging/jsr/README.md typescript/index.ts typescript/LICENSE .build/jsr/
	cd .build/jsr && npx --yes jsr publish --dry-run --allow-dirty

platformio-package:
	mkdir -p .build/platformio/src
	cp -R packaging/platformio/. .build/platformio/
	cp LICENSE .build/platformio/
	cp c/verdictan.c c/verdictan.h c/bindings.c .build/platformio/src/
	sed 's|../c/verdictan.h|verdictan.h|' cpp/verdictan.hpp > .build/platformio/src/verdictan.hpp
	cd .build/platformio && pio pkg pack --output ../verdictan-platformio.tar.gz
