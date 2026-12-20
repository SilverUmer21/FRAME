CXX ?= c++
BISON ?= bison
FLEX ?= flex
CLANG ?= clang
CXXFLAGS ?= -O2 -g -Wall -Wextra -Wpedantic

.DELETE_ON_ERROR:
.PHONY: all clean demo test

all: build/framec

build:
	mkdir -p $@

build/parser.cpp build/parser.hpp build/location.hh &: src/parser.y | build
	$(BISON) --warnings=error --defines=build/parser.hpp -o build/parser.cpp $<

build/lexer.cpp: src/lexer.l build/parser.hpp build/location.hh | build
	$(FLEX) -o $@ $<

build/framec: src/main.cpp src/ast.hpp build/parser.cpp build/parser.hpp build/location.hh build/lexer.cpp
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -std=c++17 -Isrc -Ibuild src/main.cpp build/parser.cpp build/lexer.cpp $(LDFLAGS) $(LDLIBS) -o $@

build/hello.ll: examples/hello.frm build/framec
	./build/framec $< --emit-llvm -o $@

build/hello: build/hello.ll
	$(CLANG) -Wno-override-module -x ir $< -o $@

demo: build/hello
	./build/hello

test: build/framec
	CLANG="$(CLANG)" sh tests/smoke.sh

clean:
	rm -rf build
