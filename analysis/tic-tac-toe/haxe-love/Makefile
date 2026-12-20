HAXE ?= haxe
LUA ?= lua
LOVE ?= love

.PHONY: build run test
.DELETE_ON_ERROR:

build: build/conf.lua build/main.lua

build/conf.lua: conf.lua
	@mkdir -p build
	cp $< $@

build/main.lua: Makefile src/Game.hx src/Main.hx src/Love.hx src/LoveGraphics.hx src/LoveKeyboard.hx src/LoveMath.hx src/LoveEvent.hx src/LuaUtf8.hx src/LuaString.hx
	@mkdir -p build
	$(HAXE) -cp src -main Main -D lua-ver=5.1 -D lua-vanilla -lua $@

run: build
	$(LOVE) build

test: build/main.lua
	$(HAXE) -cp src -cp test -main TestGame --interp
	$(LUA) test/love_test.lua
