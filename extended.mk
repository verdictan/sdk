JVM_MODULES = java kotlin scala clojure
DOTNET_MODULES = csharp fsharp visualbasic

.PHONY: jvm-build dotnet-build
jvm-build:
	@set -e; for dir in $(JVM_MODULES); do \
		mvn -B -ntp -f $$dir/pom.xml install dependency:copy-dependencies; \
	done

dotnet-build:
	@set -e; for dir in $(DOTNET_MODULES); do \
		dotnet build tests/$$dir -c Release; \
		dotnet pack $$dir -c Release --no-restore -o "$(CURDIR)/.build/packages"; \
	done

.PHONY: dart-build php-build julia-build
dart-build:
	cd dart && dart pub get && dart analyze
php-build:
	composer validate --strict && php -l php/src/Client.php
julia-build:
	julia --project=julia -e 'using Verdictan'

.PHONY: objc-build extended-build extended-test
objc-build:
	mkdir -p .build
	ruby -c Verdictan.podspec
	clang -fobjc-arc -framework Foundation objectivec/VDClient.m tests/client.m -o .build/client-objc

extended-build: jvm-build dotnet-build dart-build php-build julia-build objc-build

extended-test: extended-build
	python3 tests/test.py --extended

.PHONY: extended-package package-all dart-check
dart-check:
	cd dart && dart pub publish --dry-run

extended-package: extended-test
	mkdir -p .build/packages
	@set -e; for dir in $(JVM_MODULES); do \
		cp $$dir/target/verdictan-*.jar .build/packages/; \
		cp $$dir/pom.xml .build/packages/$$(basename $$dir/target/verdictan-*.jar .jar).pom; \
	done
	COPYFILE_DISABLE=1 tar -czf .build/packages/verdictan-php-0.1.0.tar.gz LICENSE composer.json php/src/Client.php
	COPYFILE_DISABLE=1 tar -czf .build/packages/verdictan-objectivec-0.1.0.tar.gz LICENSE Verdictan.podspec objectivec/VDClient.h objectivec/VDClient.m
	COPYFILE_DISABLE=1 tar -czf .build/packages/verdictan-julia-0.1.0.tar.gz -C julia LICENSE Project.toml src/Verdictan.jl
	COPYFILE_DISABLE=1 tar -czf .build/packages/verdictan-dart-0.1.0.tar.gz -C dart LICENSE pubspec.yaml README.md CHANGELOG.md lib/verdictan.dart example/client.dart

package-all: package extended-package more-package

.PHONY: central-packages
central-packages:
	$(MAKE) -C . jvm-build JVM_MODULES="java kotlin scala groovy"
	python3 central.py
