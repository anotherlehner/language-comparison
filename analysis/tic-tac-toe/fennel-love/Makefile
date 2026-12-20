FENNEL ?= fennel
LOVE ?= love

.PHONY: build run test
.DELETE_ON_ERROR:

build: build/conf.lua build/game.lua build/main.lua

build/%.lua: %.fnl
	@mkdir -p build
	$(FENNEL) --compile $< > $@

run: build
	$(LOVE) build

test: build
	LUA_PATH="./build/?.lua;;" $(FENNEL) --globals love test.fnl
