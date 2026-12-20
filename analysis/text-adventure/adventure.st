| world game say sayList currentRoom displayStatus hasItem enterRoom chestOpenable movePlayer titleCase transferItem showInventory processCommand input |

world := Json readFrom: (FileStream open: 'data.json' mode: FileStream read).

game := Dictionary new.
game at: 'rooms' put: (world at: 'rooms').
game at: 'messages' put: (world at: 'messages').
game at: 'current' put: (world at: 'start').
game at: 'treasure' put: (world at: 'treasure_room').
game at: 'inventory' put: OrderedCollection new.
game at: 'active' put: true.

game at: 'exit_order' put: Dictionary new.
(game at: 'exit_order') at: 'Entrance Hall' put: (OrderedCollection with: 'north').
(game at: 'exit_order') at: 'Jungle Path' put: (OrderedCollection with: 'south' with: 'east').
(game at: 'exit_order') at: 'River Bank' put: (OrderedCollection with: 'west').
(game at: 'exit_order') at: 'Storage Room' put: (OrderedCollection with: 'west').
(game at: 'exit_order') at: 'Treasure Chamber' put: OrderedCollection new.

say := [:g :key :value |
    | template text |
    template := (g at: 'messages') at: key.
    text := value isNil
        ifTrue: ['']
        ifFalse: [value asString].
    Transcript show: (template copyReplaceAll: '{}' with: text); nl
].

sayList := [:g :key :values |
    values notEmpty ifTrue: [
        say value: g value: key value: (values joinSeparatedBy: ', ')
    ]
].

currentRoom := [:g |
    (g at: 'rooms') at: (g at: 'current')
].

displayStatus := [:g |
    | room |
    room := currentRoom value: g.
    Transcript show: '--------------------------------------------------'; nl.
    say value: g value: 'location' value: (g at: 'current').
    Transcript show: (room at: 'description'); nl.
    sayList value: g value: 'exits' value: ((g at: 'exit_order') at: (g at: 'current')).
    sayList value: g value: 'items' value: (room at: 'items').
    Transcript show: '--------------------------------------------------'; nl
].

hasItem := [:items :name |
    items anySatisfy: [:item | item = name]
].

enterRoom := [:g :destination |
    g at: 'current' put: destination.
    destination = (g at: 'treasure') ifTrue: [
        say value: g value: 'game_over' value: nil.
        say value: g value: 'win' value: nil.
        g at: 'active' put: false
    ]
].

chestOpenable := [:g :exits |
    (g at: 'current') = 'Storage Room'
        and: [(hasItem value: (g at: 'inventory') value: 'Machete')
        and: [(hasItem value: (g at: 'inventory') value: 'Old Key')
        and: [(exits includesKey: 'Treasure Chamber') not]]]
].

movePlayer := [:g :direction |
    | room exits destination |
    room := currentRoom value: g.
    exits := room at: 'exits'.
    ((g at: 'current') = 'Entrance Hall' and: [direction = 'east'])
        ifTrue: [
            (hasItem value: (g at: 'inventory') value: 'Old Key')
                ifTrue: [
                    say value: g value: 'door_opens' value: nil.
                    exits at: 'east' put: 'Storage Room'.
                    ((g at: 'exit_order') at: 'Entrance Hall') add: 'east'.
                    g at: 'current' put: 'Storage Room'
                ]
                ifFalse: [
                    say value: g value: 'door_sealed' value: nil
                ]
        ]
        ifFalse: [
            (chestOpenable value: g value: exits)
                ifTrue: [
                    say value: g value: 'chest_opens' value: nil.
                    exits at: 'east' put: 'Treasure Chamber'.
                    ((g at: 'exit_order') at: 'Storage Room') add: 'east'.
                    direction = 'east'
                        ifTrue: [enterRoom value: g value: 'Treasure Chamber']
                        ifFalse: [say value: g value: 'path_open' value: nil]
                ]
                ifFalse: [
                    destination := exits at: direction ifAbsent: [nil].
                    destination notNil
                        ifTrue: [enterRoom value: g value: destination]
                        ifFalse: [say value: g value: 'cannot_go' value: direction]
                ]
        ]
].

titleCase := [:text |
    | words capitalized |
    words := text subStrings: ' '.
    capitalized := words collect: [:word |
        word isEmpty
            ifTrue: ['']
            ifFalse: [(word at: 1) asUppercase asString, (word copyFrom: 2 to: word size) asLowercase]
    ].
    capitalized joinSeparatedBy: ' '
].

transferItem := [:g :name :taking |
    | roomItems source destination item |
    roomItems := (currentRoom value: g) at: 'items'.
    source := taking ifTrue: [roomItems] ifFalse: [g at: 'inventory'].
    destination := taking ifTrue: [g at: 'inventory'] ifFalse: [roomItems].
    item := source detect: [:candidate | candidate asLowercase = name] ifNone: [nil].
    item isNil ifTrue: [
        say value: g value: (taking ifTrue: ['no_item'] ifFalse: ['not_carrying']) value: (titleCase value: name).
        ^self
    ].
    source remove: item.
    destination add: item.
    say value: g value: (taking ifTrue: ['picked_up'] ifFalse: ['dropped']) value: item
].

showInventory := [:g |
    | inv |
    inv := g at: 'inventory'.
    inv isEmpty
        ifTrue: [say value: g value: 'inventory_empty' value: nil]
        ifFalse: [sayList value: g value: 'inventory' value: inv]
].

processCommand := [:g :rawInput |
    | words action argText |
    words := rawInput asLowercase subStrings: ' '.
    words isEmpty ifTrue: [^self].
    action := words first.

    (action = 'quit' or: [action = 'exit']) ifTrue: [
        say value: g value: 'quit' value: nil.
        g at: 'active' put: false.
        ^self
    ].

    action = 'go' ifTrue: [
        words size > 1
            ifTrue: [movePlayer value: g value: (words at: 2)]
            ifFalse: [say value: g value: 'go_where' value: nil].
        ^self
    ].

    (action = 'get' or: [action = 'take' or: [action = 'drop']]) ifTrue: [
        | taking |
        taking := action ~= 'drop'.
        words size > 1
            ifTrue: [
                argText := (words copyFrom: 2 to: words size) joinSeparatedBy: ' '.
                transferItem value: g value: argText value: taking
            ]
            ifFalse: [
                say value: g value: (taking ifTrue: ['get_what'] ifFalse: ['drop_what']) value: nil
            ].
        ^self
    ].

    action = 'look' ifTrue: [
        displayStatus value: g.
        ^self
    ].

    (action = 'inventory' or: [action = 'i']) ifTrue: [
        showInventory value: g.
        ^self
    ].

    action = 'help' ifTrue: [
        say value: g value: 'help' value: nil.
        ^self
    ].

    say value: g value: 'unknown' value: rawInput
].

say value: game value: 'welcome' value: nil.
say value: game value: 'goal' value: nil.

[(game at: 'active') and: [(game at: 'current') ~= (game at: 'treasure')]] whileTrue: [
    displayStatus value: game.
    Transcript nextPutAll: ((game at: 'messages') at: 'prompt').
    Transcript flush.
    input := stdin nextLine.
    input isNil
        ifTrue: [game at: 'active' put: false]
        ifFalse: [processCommand value: game value: input trimBlanks]
].