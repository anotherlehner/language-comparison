MOONC ?= moonc
LUA ?= lua
LOVE ?= love

.PHONY: build run test
.DELETE_ON_ERROR:

build: build/conf.lua build/game.lua build/main.lua

build/%.lua: %.moon
	@mkdir -p build
	$(MOONC) -o $@ $<

build/test.lua: test.moon build/game.lua build/main.lua
	@mkdir -p build
	$(MOONC) -o $@ $<

run: build
	$(LOVE) build

test: build/test.lua
	LUA_PATH="./build/?.lua;;" $(LUA) build/test.lua
