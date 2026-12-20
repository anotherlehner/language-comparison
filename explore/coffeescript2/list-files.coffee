#!/usr/bin/env coffee

{ readdirSync, statSync } = require 'fs'
{ join } = require 'path'

cwd = process.cwd()

for entry in readdirSync(cwd).sort()
  fullPath = join cwd, entry
  try
    stats = statSync fullPath
    kind = if stats.isDirectory() then 'dir ' else 'file'
    console.log "#{kind}  #{entry}"
  catch err
    console.log "err   #{entry} (#{err.message})"

