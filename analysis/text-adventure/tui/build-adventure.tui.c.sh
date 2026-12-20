#!/bin/sh
set -eu

cd "$(dirname "$0")"
"${CC:-cc}" -std=c11 -Wall -Wextra adventure.tui.c -lncurses -o adventure-tui-c
printf '%s\n' "Built adventure-tui-c"
