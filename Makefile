#  ARA 312 — build com GNAT (sem dependências externas).
#    make        -> compila bin/ara312
#    make test   -> compila e roda os testes
#    make clean  -> remove artefatos de build

GNATMAKE ?= gnatmake
ADAFLAGS  = -Isrc -O2 -gnatwa

BIN      = bin/ara312
TEST_BIN = bin/test_ara312

.PHONY: all test clean

all: $(BIN)

$(BIN): src/*.ad[sb]
	@mkdir -p bin obj
	$(GNATMAKE) $(ADAFLAGS) -D obj src/ara312_main.adb -o $(BIN)

test: $(TEST_BIN)
	./$(TEST_BIN)

$(TEST_BIN): src/*.ad[sb] tests/test_ara312.adb
	@mkdir -p bin obj
	$(GNATMAKE) $(ADAFLAGS) -D obj tests/test_ara312.adb -o $(TEST_BIN)

clean:
	rm -rf bin obj
