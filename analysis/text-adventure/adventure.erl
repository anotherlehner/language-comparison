-module(adventure).

-export([
    main/0,
    load/0,
    say/2,
    say/3,
    status/1,
    set_exit/3,
    win/1,
    move/2,
    transfer/3,
    command/2,
    loop/1
]).

load() ->
    {ok, RawJson} = file:read_file(<<"data.json">>),
    Data = json:decode(RawJson),
    ExitOrderByRoom = extract_exit_key_orders(RawJson),
    Rooms = maps:get(<<"rooms">>, Data),
    OrderedRooms = maps:map(
        fun(RoomName, Room) ->
            ExitsMap = maps:get(<<"exits">>, Room, #{}),
            OrderedKeys = maps:get(RoomName, ExitOrderByRoom, maps:keys(ExitsMap)),
            OrderedExits = [
                [K, maps:get(K, ExitsMap)]
                || K <- OrderedKeys, maps:is_key(K, ExitsMap)
            ],
            Room#{<<"exits">> := OrderedExits}
        end,
        Rooms
    ),
    Data#{<<"rooms">> := OrderedRooms}.

say(State, Key) ->
    say(State, Key, <<>>).

say(#{data := Data}, Key, Value) ->
    Messages = maps:get(<<"messages">>, Data),
    Template = maps:get(Key, Messages),
    Output = string:replace(Template, <<"{}">>, Value, all),
    io:format("~ts~n", [Output]).

status(#{current := Current} = State) ->
    Room = current_room(State),
    separator(),
    say(State, <<"location">>, Current),
    io:format("~ts~n", [maps:get(<<"description">>, Room)]),

    Exits = maps:get(<<"exits">>, Room),
    if
        Exits =/= [] ->
            ExitDirs = [hd(E) || E <- Exits],
            say(State, <<"exits">>, iolist_to_binary(lists:join(<<", ">>, ExitDirs)));
        true ->
            ok
    end,

    Items = maps:get(<<"items">>, Room),
    if
        Items =/= [] ->
            say(State, <<"items">>, iolist_to_binary(lists:join(<<", ">>, Items)));
        true ->
            ok
    end,

    separator().

set_exit(State, Direction, Target) ->
    Exits = exits(State),
    NewExits =
        case has_exit(Exits, Direction) of
            true ->
                [[D, if D =:= Direction -> Target; true -> T end] || [D, T] <- Exits];
            false ->
                Exits ++ [[Direction, Target]]
        end,
    update_current_room(State, <<"exits">>, NewExits).

win(#{current := Current, data := #{<<"treasure_room">> := TreasureRoom}} = State)
  when Current =:= TreasureRoom ->
    say(State, <<"game_over">>),
    say(State, <<"win">>),
    State#{active := false};
win(State) ->
    State.

move(#{current := Current} = State, Direction) ->
    Exits = exits(State),
    HasMacheteAndKey =
        carrying(State, <<"Machete">>) andalso carrying(State, <<"Old Key">>),
    TreasureChamberOpen = has_exit_target(Exits, <<"Treasure Chamber">>),

    if
        Current =:= <<"Entrance Hall">>, Direction =:= <<"east">> ->
            case carrying(State, <<"Old Key">>) of
                true ->
                    say(State, <<"door_opens">>),
                    State1 = set_exit(State, <<"east">>, <<"Storage Room">>),
                    State1#{current := <<"Storage Room">>};
                false ->
                    say(State, <<"door_sealed">>),
                    State
            end;
        Current =:= <<"Storage Room">>, HasMacheteAndKey, not TreasureChamberOpen ->
            say(State, <<"chest_opens">>),
            State1 = set_exit(State, <<"east">>, <<"Treasure Chamber">>),
            if
                Direction =:= <<"east">> ->
                    win(State1#{current := <<"Treasure Chamber">>});
                true ->
                    say(State, <<"path_open">>),
                    State1
            end;
        true ->
            case exit_target(Exits, Direction) of
                {ok, Target} ->
                    win(State#{current := Target});
                error ->
                    say(State, <<"cannot_go">>, Direction),
                    State
            end
    end.

transfer(State, Action, Words) ->
    Name = titleize(Words),
    case Action of
        <<"drop">> -> drop(State, Name);
        <<"get">> -> take(State, Name);
        <<"take">> -> take(State, Name)
    end.

command(State, Input) ->
    BinInput = unicode:characters_to_binary(Input),
    Tokens = string:lexemes(string:lowercase(BinInput), white_space),
    case Tokens of
        [] ->
            State;
        [Action | _] when Action =:= <<"quit">>; Action =:= <<"exit">> ->
            say(State, <<"quit">>),
            State#{active := false};
        [<<"go">>] ->
            say(State, <<"go_where">>),
            State;
        [<<"go">>, Direction | _] ->
            move(State, Direction);
        [Action] when Action =:= <<"get">>; Action =:= <<"take">>; Action =:= <<"drop">> ->
            MsgKey =
                if
                    Action =:= <<"drop">> -> <<"drop_what">>;
                    true -> <<"get_what">>
                end,
            say(State, MsgKey),
            State;
        [Action | Words] when Action =:= <<"get">>; Action =:= <<"take">>; Action =:= <<"drop">> ->
            transfer(State, Action, Words);
        [<<"look">> | _] ->
            status(State),
            State;
        [Action | _] when Action =:= <<"inventory">>; Action =:= <<"i">> ->
            inventory(State),
            State;
        [<<"help">> | _] ->
            say(State, <<"help">>),
            State;
        _ ->
            say(State, <<"unknown">>, BinInput),
            State
    end.

%%--- Ordered JSON Exits Scanner --------------------------------------------

extract_exit_key_orders(Bin) ->
    case scan_value(skip_ws(Bin)) of
        {{object, RootEntries}, _Rest} ->
            case proplists:get_value(<<"rooms">>, RootEntries) of
                {object, RoomEntries} ->
                    maps:from_list([
                        {RoomName, extract_room_exit_keys(RoomVal)}
                        || {RoomName, RoomVal} <- RoomEntries
                    ]);
                _ ->
                    #{}
            end;
        _ ->
            #{}
    end.

extract_room_exit_keys({object, RoomEntries}) ->
    case proplists:get_value(<<"exits">>, RoomEntries) of
        {object, ExitEntries} -> [Key || {Key, _Val} <- ExitEntries];
        _ -> []
    end;
extract_room_exit_keys(_) ->
    [].

scan_value(<<$", Rest/binary>>) ->
    {Str, Rest1} = scan_string(Rest, <<>>),
    {{string, Str}, Rest1};
scan_value(<<${, Rest/binary>>) ->
    {Entries, Rest1} = scan_object_entries(skip_ws(Rest), []),
    {{object, Entries}, Rest1};
scan_value(<<$[, Rest/binary>>) ->
    {Elems, Rest1} = scan_array_elems(skip_ws(Rest), []),
    {{array, Elems}, Rest1};
scan_value(Bin) ->
    {primitive, skip_primitive(Bin)}.

scan_object_entries(<<$}, Rest/binary>>, Acc) ->
    {lists:reverse(Acc), Rest};
scan_object_entries(<<$", Rest/binary>>, Acc) ->
    {Key, Rest1} = scan_string(Rest, <<>>),
    <<$:, Rest2/binary>> = skip_ws(Rest1),
    {Val, Rest3} = scan_value(skip_ws(Rest2)),
    Next = skip_ws(Rest3),
    case Next of
        <<$,, Rest4/binary>> -> scan_object_entries(skip_ws(Rest4), [{Key, Val} | Acc]);
        <<$}, Rest4/binary>> -> {lists:reverse([{Key, Val} | Acc]), Rest4}
    end.

scan_array_elems(<<$], Rest/binary>>, Acc) ->
    {lists:reverse(Acc), Rest};
scan_array_elems(Bin, Acc) ->
    {Elem, Rest1} = scan_value(Bin),
    Next = skip_ws(Rest1),
    case Next of
        <<$,, Rest2/binary>> -> scan_array_elems(skip_ws(Rest2), [Elem | Acc]);
        <<$], Rest2/binary>> -> {lists:reverse([Elem | Acc]), Rest2}
    end.

scan_string(<<$", Rest/binary>>, Acc) ->
    {Acc, Rest};
scan_string(<<$\\, Esc, Rest/binary>>, Acc) ->
    scan_string(Rest, <<Acc/binary, $\\, Esc>>);
scan_string(<<C/utf8, Rest/binary>>, Acc) ->
    scan_string(Rest, <<Acc/binary, C/utf8>>).

skip_primitive(<<C, Rest/binary>>)
  when C =/= $,, C =/= $}, C =/=$], C =/= $\s, C =/=$\n, C =/= $\r, C =/=$\t ->
    skip_primitive(Rest);
skip_primitive(Rest) ->
    Rest.

skip_ws(<<C, Rest/binary>>) when C =:= $\s; C =:=$\n; C =:= $\r; C =:=$\t ->
    skip_ws(Rest);
skip_ws(Bin) ->
    Bin.

%%--- Internal Helpers --------------------------------------------------------

current_room(#{rooms := Rooms, current := Current}) ->
    maps:get(Current, Rooms).

exits(State) ->
    maps:get(<<"exits">>, current_room(State)).

items(State) ->
    maps:get(<<"items">>, current_room(State)).

carrying(#{inventory := Inventory}, Name) ->
    lists:member(Name, Inventory).

has_exit(Exits, Direction) ->
    lists:any(fun([D, _]) -> D =:= Direction end, Exits).

has_exit_target(Exits, Target) ->
    lists:any(fun([_, T]) -> T =:= Target end, Exits).

exit_target(Exits, Direction) ->
    case lists:search(fun([D, _]) -> D =:= Direction end, Exits) of
        {value, [_, Target]} -> {ok, Target};
        false -> error
    end.

update_current_room(#{rooms := Rooms, current := Current} = State, Key, Value) ->
    Room = maps:get(Current, Rooms),
    UpdatedRoom = Room#{Key := Value},
    State#{rooms := Rooms#{Current := UpdatedRoom}}.

titleize(Words) ->
    Joined = iolist_to_binary(lists:join(<<" ">>, Words)),
    re:replace(
        Joined,
        <<"\\p{L}+">>,
        fun(Match, _Captures) ->
            WordBin = iolist_to_binary(Match),
            case string:next_grapheme(WordBin) of
                [] ->
                    WordBin;
                [First | Rest] ->
                    UpperFirst = string:titlecase(First),
                    unicode:characters_to_binary([UpperFirst, Rest])
            end
        end,
        [global, {return, binary}, unicode]
    ).

drop(State, Name) ->
    case carrying(State, Name) of
        true ->
            say(State, <<"dropped">>, Name),
            State1 = update_current_room(State, <<"items">>, items(State) ++ [Name]),
            #{inventory := Inv} = State1,
            State1#{inventory := lists:delete(Name, Inv)};
        false ->