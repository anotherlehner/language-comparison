#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
wasm="$project_dir/../../io_static.wasm"
source="$project_dir/main.io"
output_dir="$project_dir/dist"

if [ "$#" -gt 1 ]; then
    echo "Usage: $0 [script-name]" >&2
    exit 1
fi
name=${1-$(basename -- "$project_dir")}
case "$name" in
    ''|.|..|*/*)
        echo "Script name must be a non-empty filename without path separators." >&2
        exit 1
        ;;
esac

if [ ! -r "$wasm" ] || [ ! -r "$source" ]; then
    echo "Expected readable files: $wasm and $source" >&2
    exit 1
fi

mkdir -p "$output_dir"
if [ -d "$output_dir/$name" ]; then
    echo "Output path is a directory: $output_dir/$name" >&2
    exit 1
fi
output=$(mktemp "$output_dir/.io-build.XXXXXXXX")
trap 'rm -f -- "$output"' 0

# Encode both inputs so the generated shell script contains the complete program.
cat > "$output" <<'LAUNCHER'
#!/bin/sh
set -eu

if ! command -v wasmtime >/dev/null 2>&1; then
    echo "This program requires wasmtime on PATH." >&2
    exit 1
fi

work_dir=$(mktemp -d "${TMPDIR:-/tmp}/io-program.XXXXXXXX")
trap 'rm -f -- "$work_dir/io.wasm" "$work_dir/main.io"; rmdir -- "$work_dir"' 0
trap 'exit 1' 1 2 15

base64 -d > "$work_dir/io.wasm" <<'IO_WASM_BASE64'
LAUNCHER
base64 < "$wasm" >> "$output"
cat >> "$output" <<'LAUNCHER'
IO_WASM_BASE64
base64 -d > "$work_dir/main.io" <<'IO_SOURCE_BASE64'
LAUNCHER
base64 < "$source" >> "$output"
cat >> "$output" <<'LAUNCHER'
IO_SOURCE_BASE64

# Expose the caller's working directory and the extracted program to Io.
wasmtime run --dir=. --dir="$work_dir" "$work_dir/io.wasm" "$work_dir/main.io" "$@"
LAUNCHER

chmod +x "$output"
mv -f -- "$output" "$output_dir/$name"
echo "Built $output_dir/$name"
