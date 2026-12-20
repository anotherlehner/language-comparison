#!/bin/sh
set -eu

cd "$(dirname "$0")"
exec wasmtime --dir=. ../../../io_static.wasm main.io "$@"
