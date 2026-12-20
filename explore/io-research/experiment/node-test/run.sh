#!/bin/sh
# Runs the Io guessing game via Node and Io's JavaScript bridge.
cd "$(dirname "$0")" && exec node --no-warnings js/main.mjs
