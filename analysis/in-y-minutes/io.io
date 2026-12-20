MyProto := Object clone
MyProto doSomethingWith := method(argumentObject,
    if(self size > 4, return(argumentObject sizeRelatingTo(self)))
)

write("Hello World")
writeln("Hello World")
write("A" at(0))
write(" ")
write("\t")
write("\n")
"Hello" print
writeln("Hello" asString)

x := 4
x = 5
x := y := z := 6
x := (y = 6) + 1
x := Object clone

b := true
b := false
x := nil
x := 1
x := 3.14
x := 2e-2
x := 0x0F
x := -1
x := "Hello"
x := "I'm here"
c := "A" at(0)
sp := " " at(0)
sym := "aSymbol"
arr := list(3, 2, 1)
mixed := list("abc", 2, "a")

x := 1
y := 2
b := (x == y)
b := (x != y)
b := (x isIdenticalTo(y))
b := (x > y)
b := (x < y)
b := (x >= y)
b := (x <= y)
b := b not
b := ((x < 5) and (y > 1))
b := ((x < 5) or (y > 1))
b := ((x < 5) xor (y > 1))
b := (5 >= 3 and (5 <= 12))
b := (123 hasProto(Number))
b := (123 proto == Number)
b := (123 hasSlot("sqrt"))
b := x isNil
b := (0 == 0)
b := (x > 0)
b := (x < 0)
b := ((x % 2) == 0)
b := ((x % 2) != 0)
b := (x type == "Number")

x := 6 + 3
x := 6 - 3
x := 6 * 3
x := 1 + 2 * 3
x := 5 / 3
x := 5.0 / 3.0
x := (5.0 / 3.0) floor
x := 5 % 3
x := -5
x := 5 abs
x := 3.99 round
x := 3.99 floor
x := 3.99 ceil
x := 5 factorial
x := 25 sqrt
x := 5 pow(2)
x := 5 exp
x := 100 log
x := 100 log10
x := 0.7 sin
x := 0.7 cos
x := 0.7 tan
x := 0.7 asin
x := 0.7 acos
x := 0.7 atan
x := 10 max(20)
x := 10 min(20)
piVal := Number constantsPi
r := Random value
rInt := Random value(0, 100) floor

x := 0xFF bitwiseAnd(0x0F)
x := 0xF0 bitwiseOr(0x0F)
x := 0xFF bitwiseXor(0x0F)
x := 0xFF bitwiseNot
x := 0x0F shiftLeft(4)
x := 0xF0 shiftRight(4)

x := 3.99 floor
x := 3 asString
x := 3.99 asString
x := 65 asCharacter
x := "A" at(0)
x := 15 toBase(16)

blk := block(y := 1; z := 2)
blk call
fn := block(argOne, argTwo, argOne .. " and " .. argTwo)
writeln(fn call("First", "Second"))

x := 2 sqrt
x := 2 pow(10)
x := 194 * 9
writeln(194 * 9)
x := 2 perform("sqrt")
with(list(),
    append("hello "),
    append("world")
)

x := 12
if(x > 10, writeln("ifTrue"))
if(x > 10 not, writeln("ifFalse"))
if(x > 10,
    writeln("ifTrue"),
    writeln("ifFalse")
)
msg := if(x > 10,
    if(x > 5, "A", "B"),
    "C"
)
writeln(msg)

switch := Map clone do(
    atPut("A", block(writeln("Case A")))
    atPut("B", block(writeln("Case B")))
    atPut("C", block(writeln("Case C")))
)
result := switch at("B") call

x := 4; y := 1
while(x > 0, x = x - 1; y = y * 2)
for(i, 1, x, y = y * 2)
for(i, 1, x, 2, y = y / 2)
list(5, 4, 3) foreach(a, x = x + a)

s := "This is a string"
s := "String" .. "Concatenation"
isEmpty := (s size == 0)
len := s size
ch := s at(2)
sub := s slice(2, 4)
idx := s find("a")
s foreach(i, v, writeln(v asCharacter))
filteredChars := s select(v, (v asCharacter) >= "a")

x := list(4, 3, 2, 1)
z := list(1, 2, 3, "hi")
x := list()
x append(3) append(2) append(1) append(4)
x prepend(5)
y := x removeFirst
x append(6)
y := x pop
x appendSeq(list(7, 8, 9))
isEmpty := x isEmpty
sz := x size
elem := x at(3)
hasThree := x contains(3)
subList := x slice(2, 4)
idx := x indexOf(3)
x foreach(a, writeln(a))
filtered := x select(a, a > 2)
rejected := x select(a, (a < 2) not)
doubled := x map(a, a * 2)
firstMatch := x detect(a, a > 3)
sum := x reduce(+)
maxVal := x reduce(acc, v, if(acc > v, acc, v))

r := Range clone setRange(5, 10)
rStep := Range clone setRange(5, 10, 2)
r foreach(k, writeln(k))

m := Map clone do(
    atPut("a", 4)
    atPut("b", 3)
    atPut("c", 1)
    atPut("d", 2)
)
m atPut("e", 3)
val := m at("a")
hasKey := m hasKey("a")
keys := m keys
values := m values
m foreach(k, v, writeln(k, " -> ", v))

Lobby CMRGlobal := "CMR entry"
x := Lobby getSlot("CMRGlobal")
writeln(CMRGlobal)
