Red [
    Title: "Text Adventure"
    Needs: 'json
]

world: load/as read %data.json 'json

game: context [
    current:   world/start
    inventory: copy []
    active:    true
]

say: function [key [string! word!] /with val [string!]] [
    msg: copy select world/messages to-string key
    if not val [val: copy ""]
    print replace/all msg "{}" val
]

say-list: function [key [string! word!] values [block!]] [
    if not empty? values [
        say/with key rejoin values ; Note: join with ", " below
    ]
]

join-comma: function [values [block!]] [
    out: copy ""
    forall values [
        if not head? values [append out ", "]
        append out form values/1
    ]
    out
]

say-list: function [key [string! word!] values [block!]] [
    if not empty? values [
        say/with key join-comma values
    ]
]

current-room: function [] [
    select world/rooms game/current
]

display-status: function [] [
    room: current-room
    print pad/with "" 50 #"-"
    say/with 'location game/current
    print select room 'description
    exits: select room 'exits
    if all [exits not empty? exits] [
        say/with 'exits join-comma keys-of exits
    ]
    items: select room 'items
    if all [items not empty? items] [
        say/with 'items join-comma items
    ]
    print pad/with "" 50 #"-"
]

enter-room: function [destination [string!]] [
    game/current: destination
    if destination = world/treasure_room [
        say 'game_over
        say 'win
        game/active: false
    ]
]

has-exit?: function [exits [map! block!] dir [string!]] [
    found? select exits dir
]

has-treasure-exit?: function [exits [map! block!]] [
    ; Checks if "Treasure Chamber" is already listed as an exit target
    any [
        find/match values-of exits "Treasure Chamber"
        not none? find values-of exits "Treasure Chamber"
    ]
]

move-player: function [direction [string!]] [
    room: current-room
    exits: select room 'exits

    case [
        all [game/current = "Entrance Hall" direction = "east"] [
            either find game/inventory "Old Key" [
                say 'door_opens
                put exits "east" "Storage Room"
                game/current: "Storage Room"
            ][
                say 'door_sealed
            ]
        ]

        all [
            game/current = "Storage Room"
            find game/inventory "Machete"
            find game/inventory "Old Key"
            none? find values-of exits "Treasure Chamber"
        ][
            say 'chest_opens
            put exits "east" "Treasure Chamber"
            either direction = "east" [
                enter-room "Treasure Chamber"
            ][
                say 'path_open
            ]
        ]

        has-exit? exits direction [
            enter-room select exits direction
        ]

        true [
            say/with 'cannot_go direction
        ]
    ]
]

transfer-item: function [item-name [string!] taking? [logic!]] [
    room: current-room
    room-items: select room 'items
    either taking? [
        source: room-items
        dest: game/inventory
    ][
        source: game/inventory
        dest: room-items
    ]

    pos: find source item-name
    if none? pos [
        say/with either taking? ['no_item]['not_carrying] item-name
        exit
    ]

    append dest pos/1
    remove pos
    say/with either taking? ['picked_up]['dropped] item-name
]

to-title: function [text [string!]] [
    out: copy ""
    prev-cased?: false
    foreach ch text [
        up: uppercase copy/part at text index? ch 1
        lo: lowercase copy/part at text index? ch 1
        append out either prev-cased? [lo][up]
        prev-cased?: up <> lo
    ]
    out
]

split-words: function [line [string!]] [
    parts: copy []
    foreach w split line " " [
        trimmed: trim w
        if not empty? trimmed [append parts trimmed]
    ]
    parts
]

process-command: function [raw-line [string!]] [
    tokens: split-words lowercase trim raw-line
    if empty? tokens [exit]
    action: first tokens
    args: next tokens

    switch action [
        "quit" "exit" [
            say 'quit
            game/active: false
        ]
        "go" [
            either not empty? args [
                move-player first args
            ][
                say 'go_where
            ]
        ]
        "get" "take" "drop" [
            taking?: action <> "drop"
            either not empty? args [
                item-query: copy ""
                foreach arg args [
                    if not empty? item-query [append item-query " "]
                    append item-query arg
                ]
                transfer-item to-title item-query taking?
            ][
                say either taking? ['get_what]['drop_what]
            ]
        ]
        "look" [
            display-status
        ]
        "inventory" "i" [
            either not empty? game/inventory [
                say-list 'inventory game/inventory
            ][
                say 'inventory_empty
            ]
        ]
        "help" [
            say 'help
        ]
    ] else [
        say/with 'unknown raw-line
    ]
]

show-prompt: function [] [
    display-status
    prin select world/messages "prompt"
]

say 'welcome
say 'goal

while [all [game/active game/current <> world/treasure_room]] [
    show-prompt
    line: input
    if not empty? trim line [
        process-command line
    ]
]