.PHONY: all build test

all: build

build:
	mkdir -p build
	nim js --out:build/main.js src/main.nim
	python3 scripts/deploy.py build/main.js tic80/nim.js

build-release:
	mkdir -p build
	nim js -d:danger --opt:size --stackTrace:off --lineTrace:off --out:build/main.js src/main.nim
	python3 scripts/deploy.py build/main.js tic80/nim.js

test: build
	python3 -m unittest discover -s tests -p 'test_*.py'
	node tests/game.js
	nim js --out:build/bindings.js tests/bindings.nim
	node tests/bindings.js
