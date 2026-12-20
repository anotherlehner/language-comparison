counts := Map clone

while(line := System stdin readLine, line != nil,
    id := line asNumber
    counts atPut(id, (counts at(id) ifNil(0)) + 1)
)

ranked := counts asList sortBy(a, b, b value compare(a value))
product := ranked at(0) key * ranked at(1) key * ranked at(2) key
System stdout write(product asString, "\n")
