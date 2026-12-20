| counts line id ranked product |
counts := Dictionary new.
[ line := FileStream stdin nextLine. line notNil ] whileTrue: [
    id := line asNumber.
    counts at: id put: ((counts at: id ifAbsent: [ 0 ]) + 1)
].
ranked := counts associations asSortedCollection: [ :a :b | a value > b value ].
product := ranked first key * (ranked at: 2) key * (ranked at: 3) key.
stdout nextPutAll: product printString; nl.
