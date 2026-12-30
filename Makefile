GO ?= $(if $(wildcard .build/go/bin/go),$(CURDIR)/.build/go/bin/go,go)
TSC ?= $(if $(wildcard typescript/node_modules/.bin/tsc),typescript/node_modules/.bin/tsc,tsc)
.PHONY: build test
build: rust-build
	mkdir -p .build/java .build/groovy-classes
	$(CC) -std=c11 -Wall -Wextra -Werror -c c/verdictan.c -o .build/verdictan.o
	ar rcs .build/libverdictan.a .build/verdictan.o
	$(CC) -std=c11 tests/client.c .build/libverdictan.a -lcurl -o .build/client-c
	$(CXX) -std=c++17 tests/client.cpp .build/libverdictan.a -lcurl -o .build/client-cpp
	javac --release 17 -d .build/java java/verdictan/Client.java
	jar cf .build/verdictan.jar -C .build/java verdictan LICENSE
	javac --release 17 -cp .build/verdictan.jar -d .build/java tests/Smoke.java
	groovyc -d .build/groovy-classes groovy/verdictan/groovy/Client.groovy
	jar cf .build/verdictan-groovy.jar -C .build/groovy-classes verdictan LICENSE
	$(TSC) --strict --declaration --target es2022 --module nodenext --outDir typescript/dist typescript/index.ts
	cd go && $(GO) build -o ../.build/client-go ../tests/client.go
	swift build --package-path swift
	swiftc swift/Sources/Verdictan/Client.swift tests/main.swift -o .build/client-swift

test: build rust-test
	python3 tests/test.py

.PHONY: ruby-package
ruby-package:
	mkdir -p .build/packages
	ruby -c ruby/verdictan.rb
	cd ruby && gem build verdictan.gemspec --output ../.build/packages/verdictan-0.1.0.gem

.PHONY: package
package: test rust-package ruby-package
	mkdir -p .build/packages .build/perl
	cd typescript && npm pack --pack-destination ../.build/packages
	uv build python --out-dir "$(CURDIR)/.build/packages"
	cp LICENSE perl/Makefile.PL perl/MANIFEST perl/Verdictan.pm .build/perl/
	cd .build/perl && rm -f Verdictan-0.1.0.tar.gz && perl Makefile.PL && $(MAKE) dist && cp Verdictan-0.1.0.tar.gz ../packages/
	cp .build/verdictan.jar .build/packages/verdictan-0.1.0.jar
	cp .build/verdictan-groovy.jar .build/packages/verdictan-groovy-0.1.0.jar
	COPYFILE_DISABLE=1 tar -czf .build/packages/verdictan-native-0.1.0.tar.gz LICENSE c/verdictan.c c/verdictan.h c/bindings.c cpp/verdictan.hpp
	COPYFILE_DISABLE=1 tar -czf .build/packages/verdictan-go-0.1.0.tar.gz LICENSE -C go go.mod verdictan.go
	COPYFILE_DISABLE=1 tar -czf .build/packages/verdictan-swift-0.1.0.tar.gz LICENSE -C swift Package.swift Sources/Verdictan/Client.swift

.PHONY: rust-build rust-test rust-package
rust-build:
	cargo build --manifest-path rust/Cargo.toml --locked --example client

rust-test: rust-build
	cargo test --manifest-path rust/Cargo.toml --locked

rust-package: rust-test
	mkdir -p .build/packages
	cargo package --manifest-path rust/Cargo.toml --locked
	cp rust/target/package/verdictan-0.1.0.crate .build/packages/
include extended.mk
include more.mk

.PHONY: registry-packages swift-check
registry-packages:
	mkdir -p .build/node_modules/@verdictan.com .build/registry
	ln -sfn ../../../javascript .build/node_modules/@verdictan.com/javascript
	npm ci --prefix typescript --ignore-scripts
	npm ci --prefix tests/more --ignore-scripts
	cd rescript && rescript build
	cd typescript && npm run build
	for dir in javascript typescript coffeescript livescript rescript clojurescript; do \
		(cd $$dir && npm pack --ignore-scripts --pack-destination ../.build/registry) || exit 1; \
	done
	python3 -m venv .build/registry-env
	.build/registry-env/bin/python -m pip install 'setuptools>=77' wheel build 'Cython>=3' 'hy>=1'
	for dir in python hy cython; do \
		.build/registry-env/bin/python -m build --no-isolation --outdir .build/registry $$dir || exit 1; \
	done
	.build/registry-env/bin/python -m pip install --no-deps .build/registry/*.whl
	PATH="$(CURDIR)/.build/registry-env/bin:$$PATH" .build/registry-env/bin/python tests/test.py --registry

swift-check:
	swift build
