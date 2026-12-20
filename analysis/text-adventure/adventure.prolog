:- module(dungeon_adventure, [main/0]).

:- use_module(library(http/json)).
:- use_module(library(lists)).
:- use_module(library(readutil)).

:- initialization(main, main).

%% Entry point

main :-
    load_game('data.json', State),
    say(State, welcome, ''),
    say(State, goal, ''),
    loop(State).

%% JSON loading

load_game(File, state(CurrentRoom, [], World, Messages, TreasureRoom, true)) :-
    setup_call_cleanup(
        open(File, read, Stream, [encoding(utf8)]),
        json_read_dict(Stream, Data),
        close(Stream)
    ),
    dict_pairs(Data.messages, _, MsgPairs),
    maplist(pair_to_string, MsgPairs, Messages),
    dict_pairs(Data.rooms, _, RoomPairs),
    maplist(parse_room, RoomPairs, World),
    atom_string(Data.start, CurrentRoom),
    atom_string(Data.treasure_room, TreasureRoom).

pair_to_string(KeyAtom-Val, Key-Str) :-
    atom_string(KeyAtom, Key),
    atom_string(Val, Str).

parse_room(NameAtom-RoomDict, Name-room(Desc, Exits, Items)) :-
    atom_string(NameAtom, Name),
    atom_string(RoomDict.description, Desc),
    dict_pairs(RoomDict.exits, _, ExitPairs),
    maplist(pair_to_string, ExitPairs, Exits),
    maplist(atom_string, RoomDict.items, Items).

%% String & state helpers

words(Str, Words) :-
    split_string(Str, " \t\n\r\x0c", " \t\n\r\x0c", RawWords),
    exclude(=(""), RawWords, Words).

title_case(Str, Title) :-
    string_lower(Str, Lower),
    words(Lower, Words),
    maplist(capitalize_word, Words, CapWords),
    atomics_to_string(CapWords, " ", Title).

capitalize_word(Word, Cap) :-
    sub_string(Word, 0, 1, After, First),
    sub_string(Word, 1, After, 0, Rest),
    string_upper(First, UpperFirst),
    string_concat(UpperFirst, Rest, Cap).

replace_placeholder(Template, Value, Result) :-
    split_string(Template, "", "", _),
    atomic_list_concat(Parts, '{}', Template),
    atomic_list_concat(Parts, Value, AtomResult),
    atom_string(AtomResult, Result).

set_exit([], Direction, Destination, [Direction-Destination]).
set_exit([Direction-_|Rest], Direction, Destination, [Direction-Destination|Rest]) :- !.
set_exit([Exit|Rest], Direction, Destination, [Exit|UpdatedRest]) :-
    set_exit(Rest, Direction, Destination, UpdatedRest).

update_room([RoomName-Room|Rest], RoomName, Goal, [RoomName-UpdatedRoom|Rest]) :- !,
    call(Goal, Room, UpdatedRoom).
update_room([Entry|Rest], RoomName, Goal, [Entry|UpdatedRest]) :-
    update_room(Rest, RoomName, Goal, UpdatedRest).

add_exit_to_room(Direction, Destination, room(Desc, Exits, Items), room(Desc, NewExits, Items)) :-
    set_exit(Exits, Direction, Destination, NewExits).

remove_item_from_room(Item, room(Desc, Exits, Items), room(Desc, Exits, NewItems)) :-
    select(Item, Items, NewItems), !.

add_item_to_room(Item, room(Desc, Exits, Items), room(Desc, Exits, NewItems)) :-
    append(Items, [Item], NewItems).

current_room(state(Current, _, World, _, _, _), Room) :-
    memberchk(Current-Room, World).

say(state(_, _, _, Messages, _, _), KeyAtom, Value) :-
    atom_string(KeyAtom, Key),
    memberchk(Key-Template, Messages),
    replace_placeholder(Template, Value, Output),
    writeln(Output).

%% Display & win condition

show(State) :-
    State = state(Current, _, _, _, _, _),
    current_room(State, room(Desc, Exits, Items)),
    length(Dashes, 50),
    maplist(=('-'), Dashes),
    string_chars(Divider, Dashes),
    writeln(Divider),
    say(State, location, Current),
    writeln(Desc),
    (   Exits \= []
    ->  pairs_keys(Exits, ExitKeys),
        atomics_to_string(ExitKeys, ", ", ExitsStr),
        say(State, exits, ExitsStr)
    ;   true
    ),
    (   Items \= []
    ->  atomics_to_string(Items, ", ", ItemsStr),
        say(State, items, ItemsStr)
    ;   true
    ),
    writeln(Divider).

win(State, NextState) :-
    State = state(Current, Inv, World, Msgs, Treasure, _),
    (   Current == Treasure
    ->  say(State, game_over, ''),
        say(State, win, ''),
        NextState = state(Current, Inv, World, Msgs, Treasure, false)
    ;   NextState = State
    ).

%% Movement & inventory actions

move("east", State, NextState) :-
    State = state("Entrance Hall", Inv, World, Msgs, Treasure, Active), !,
    (   memberchk("Old Key", Inv)
    ->  say(State, door_opens, ''),
        update_room(World, "Entrance Hall", add_exit_to_room("east", "Storage Room"), NewWorld),
        NextState = state("Storage Room", Inv, NewWorld, Msgs, Treasure, Active)
    ;   say(State, door_sealed, ''),
        NextState = State
    ).
move(Direction, State, NextState) :-
    State = state("Storage Room", Inv, World, Msgs, Treasure, Active),
    current_room(State, room(_, Exits, _)),
    memberchk("Machete", Inv),
    memberchk("Old Key", Inv),
    \+ memberchk("Treasure Chamber"-_, Exits), !,
    say(State, chest_opens, ''),
    update_room(World, "Storage Room", add_exit_to_room("east", "Treasure Chamber"), NewWorld),
    (   Direction == "east"
    ->  win(state("Treasure Chamber", Inv, NewWorld, Msgs, Treasure, Active), NextState)
    ;   say(State, path_open, ''),
        NextState = state("Storage Room", Inv, NewWorld, Msgs, Treasure, Active)
    ).
move(Direction, State, NextState) :-
    State = state(_, Inv, World, Msgs, Treasure, Active),
    current_room(State, room(_, Exits, _)),
    (   memberchk(Direction-Destination, Exits)
    ->  win(state(Destination, Inv, World, Msgs, Treasure, Active), NextState)
    ;   say(State, cannot_go, Direction),
        NextState = State
    ).

get_item(Name, State, NextState) :-
    title_case(Name, Item),
    State = state(Current, Inv, World, Msgs, Treasure, Active),
    current_room(State, room(_, _, Items)),
    (   memberchk(Item, Items)
    ->  say(State, picked_up, Item),
        append(Inv, [Item], NewInv),
        update_room(World, Current, remove_item_from_room(Item), NewWorld),
        NextState = state(Current, NewInv, NewWorld, Msgs, Treasure, Active)
    ;   say(State, no_item, Item),
        NextState = State
    ).

drop_item(Name, State, NextState) :-
    title_case(Name, Item),
    State = state(Current, Inv, World, Msgs, Treasure, Active),
    (   select(Item, Inv, NewInv)
    ->  say(State, dropped, Item),
        update_room(World, Current, add_item_to_room(Item), NewWorld),
        NextState = state(Current, NewInv, NewWorld, Msgs, Treasure, Active)
    ;   say(State, not_carrying, Item),
        NextState = State
    ).

show_inventory(State) :-
    State = state(_, Inv, _, _, _, _),
    (   Inv == []
    ->  say(State, inventory_empty, '')
    ;   atomics_to_string(Inv, ", ", InvStr),
        say(State, inventory, InvStr)
    ).

%% Command processing & main loop

process_command(Command, State, NextState) :-
    words(Command, RawParts),
    maplist(string_lower, RawParts, Parts),
    dispatch(Parts, Command, State, NextState).

dispatch([], _, State, State) :- !.
dispatch([Cmd|_], _, State, state(Current, Inv, World, Msgs, Treasure, false)) :-
    memberchk(Cmd, ["quit", "exit"]), !,
    State = state(Current, Inv, World, Msgs, Treasure, _),
    say(State, quit, '').
dispatch(["go", Direction|_], _, State, NextState) :- !,
    move(Direction, State, NextState).
dispatch(["go"], _, State, State) :- !,
    say(State, go_where, '').
dispatch([Verb], _, State, State) :-
    memberchk(Verb, ["get", "take"]), !,
    say(State, get_what, '').
dispatch([Verb|Items], _, State, NextState) :-
    memberchk(Verb, ["get", "take"]), !,
    atomics_to_string(Items, " ", ItemName),
    get_item(ItemName, State, NextState).
dispatch(["drop"], _, State, State) :- !,
    say(State, drop_what, '').
dispatch(["drop"|Items], _, State, NextState) :- !,
    atomics_to_string(Items, " ", ItemName),
    drop_item(ItemName, State, NextState).
dispatch(["look"], _, State, State) :- !,
    show(State).
dispatch([Cmd], _, State, State) :-
    memberchk(Cmd, ["inventory", "i"]), !,
    show_inventory(State).
dispatch(["help"], _, State, State) :- !,
    say(State, help, '').
dispatch(_, Command, State, State) :-
    say(State, unknown, Command).

loop(State) :-
    State = state(Current, _, _, Messages, Treasure, true),
    Current \== Treasure, !,
    show(State),
    memberchk("prompt"-Prompt, Messages),
    write(Prompt),
    flush_output,
    read_line_to_string(user_input, Input),
    (   Input == end_of_file
    ->  true
    ;   split_string(Input, "", " \t\n\r", [Trimmed]),
        process_command(Trimmed, State, NextState),
        loop(NextState)
    ).
loop(_).