proc createCanvas*(w, h: cint) {.importc.}
proc background*(gray: cint) {.importc.}
proc fill*(gray: cint) {.importc.}
proc fill*(r, g, b: cint) {.importc.}
proc circle*(x, y, d: cfloat) {.importc.}
proc textSize*(size: cfloat) {.importc.}
proc text*(str: cstring; x, y: cfloat) {.importc.}
