CC ?= cc
LUNSO ?= lunsoc
FUZZ_ITERS ?= 20000
SEMA_SRCS := src/frontend/sema.lunso $(wildcard src/frontend/sema/*.lunso)
IR_SRCS := src/backend/ir.lunso $(wildcard src/backend/ir/*.lunso)
FUZZ_SEEDS := src/*.lunso src/frontend/*.lunso src/frontend/sema/*.lunso src/backend/*.lunso src/backend/ir/*.lunso $(wildcard tests/pass/*.lunso)

.PHONY: all test fuzz clean

all: build/lunsoc build/std-linux-x86_64.o

build/std-linux-x86_64.o: std/platform/linux_x86_64.s
	mkdir -p build
	$(CC) $(ASFLAGS) -c $< -o $@

build/lunsoc: src/main.lunso src/driver.lunso src/frontend/lexer.lunso src/frontend/ast.lunso src/frontend/parser.lunso src/frontend/modules.lunso $(SEMA_SRCS) $(IR_SRCS) src/backend/qbe.lunso src/backend/native.lunso build/std-linux-x86_64.o
	mkdir -p build
	LUNSO_STD_OBJ=$(CURDIR)/build/std-linux-x86_64.o $(LUNSO) --build --std $(CURDIR)/std src/main.lunso -o build/lunsoc

test: all
	python3 tests/run.py

build/fuzz: all tests/fuzz.lunso
	LUNSO_STD_OBJ=$(CURDIR)/build/std-linux-x86_64.o ./build/lunsoc --build -I $(CURDIR)/src --std $(CURDIR)/std tests/fuzz.lunso -o build/fuzz

fuzz: build/fuzz
	./build/fuzz --iters=$(FUZZ_ITERS) $(FUZZ_SEEDS)

clean:
	rm -rf build
