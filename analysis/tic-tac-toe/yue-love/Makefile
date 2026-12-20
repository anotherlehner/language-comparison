YUE ?= yue
LUA ?= lua
LOVE ?= love

.PHONY: build run test
.DELETE_ON_ERROR:

build: build/conf.lua build/game.lua build/main.lua

build/%.lua: %.yue
	@mkdir -p build
	$(YUE) $< -o $@

build/test.lua: test.yue build/game.lua build/main.lua
	@mkdir -p build
	$(YUE) test.yue -o $@

run: build
	$(LOVE) build

test: build/test.lua
	LUA_PATH="./build/?.lua;;" $(LUA) build/test.lua
