% Prolog Adventure
%
:- dynamic at/1, room/1, path/3, location/2, locked/2.

% Initial Facts
room(crypt).
room(dungeon).
path(crypt, north, dungeon).
path(dungeon, south, crypt).

% Define item weights
weight(apple, 1).
weight(sword, 5).
weight(anvil, 50).
weight(red_key, 1).

% Initial item locations
location(apple, crypt).
location(sword, dungeon).
location(anvil, dungeon).
location(red_key, crypt).

% The red_key unlocks the door to the north of the crypt
key_for(crypt, north, red_key).
locked(crypt, north).

% Player facts
max_strength(10).

% Start position
at(crypt).

/* =========================================================================
   THE PARSER (Definite Clause Grammar)
   This translates English lists [go, north] into Logic Terms go(north).
   ========================================================================= 
   */
% Entry point: phrase(command(Output), [go, north]). -> Output = go(north).

command(quit)        --> [quit].
command(look)        --> [look].
command(look)        --> [look, around].
command(go(Dir))     --> [go], direction(Dir).
command(go(Dir))     --> direction(Dir).
command(dig(Dir, R)) --> [dig], direction(Dir), [to], [the], room_name(R).
command(dig(Dir, R)) --> [tunnel], direction(Dir), [to], [the], room_name(R).
command(take(Item))  --> [take], [the], item_name(Item).
command(take(Item))  --> [take], item_name(Item).
command(drop(Item))  --> [drop], [the], item_name(Item).
command(drop(Item))  --> [drop], item_name(Item).
command(inventory)   --> [inventory].
command(inventory)   --> [i].

direction(north) --> [n]; [north].
direction(south) --> [s]; [south].
direction(east)  --> [e]; [east].
direction(west)  --> [w]; [west].

room_name(Atom)  --> [Atom].  % Accepts any single word as a room name
item_name(Atom)  --> [Atom].  % Items

/* =========================================================================
   THE LOGIC ENGINE
   Rules that define how the world works.
   ========================================================================= */

% Helper: Calculate total weight carried
current_load(TotalWeight) :-
    findall(W, (location(Item, player), weight(Item, W)), Weights),
    sum_list(Weights, TotalWeight).

% LOOK
perform(look) :-
    at(Here),
    write('You are in the '), write(Here), nl,
    
    % --- LIST ITEMS LOOP ---
    write('You see: '), nl,
    (   location(Item, Here),       % Find an item
        write('- '), write(Item),   % Print it
        weight(Item, W),            % Get weight (optional, adds detail)
        write(' (Wt: '), write(W), write(')'), 
        nl,
        fail                        % FAIL HERE forces it to go back and find the NEXT item
    ;   true                        % When no items are left, stop failing and succeed!
    ),
    % -----------------------

    % ... inside perform(look) ...

    nl, write('Exits: '),

    % Find all exits and check their lock status
    path(Here, Dir, Room),
    (   locked(Here, Dir)
    ->  write(Dir), write('(locked) ') % Print "north(locked)"
    ;   write(Dir), write(' ')         % Print "north"
    ),
    fail. % Force backtracking to find the next exit

    perform(look) :- true. % Catch-all for when the loop finishes

% GO
/* =========================================================================
   MOVEMENT WITH LOCKS
   ========================================================================= */

perform(go(Direction)) :-
    at(Here),
    path(Here, Direction, There),
    
    % --- LOCK CHECK LOGIC ---
    (   locked(Here, Direction)
    ->  
        % The door is locked! Do we have the key?
        key_for(Here, Direction, Key),
        (   location(Key, player)
        ->  
            % YES: Unlock it automatically
            write('You use the '), write(Key), write(' to unlock the door!'), nl,
            retract(locked(Here, Direction)),
            
            % Optional: Unlock the other side too (so you can get back)
            opposite(Direction, Opp),
            (locked(There, Opp) -> retract(locked(There, Opp)) ; true)
        ;   
            % NO: Stop here.
            write('The door is locked. You need the '), write(Key), write('.'), nl,
            !, fail % Cut and Fail to stop the move
        )
    ;   
        true % Door is not locked, proceed.
    ),
    % ------------------------

    retract(at(Here)),
    assertz(at(There)),
    write('You walk '), write(Direction), write(' to the '), write(There), nl, !.

perform(go(_)) :-
    write('You cannot go that way.'), nl.

% DIG (The God Mode Command)
perform(dig(Direction, NewRoom)) :-
    at(Here),
    % 1. Check if blocked
    \+ path(Here, Direction, _),
    
    % 2. Create the Universe logic
    assertz(room(NewRoom)),
    assertz(path(Here, Direction, NewRoom)),
    
    % 3. Calculate opposite direction for the return path
    opposite(Direction, Opp),
    assertz(path(NewRoom, Opp, Here)),
    
    write('You furiously dig '), write(Direction), 
    write(' and break through into the '), write(NewRoom), write('!'), nl, !.

perform(dig(_, _)) :-
    write('The rock is too hard or there is already a tunnel there.'), nl.

perform(quit) :- write('Farewell, adventurer.'), nl.

% TAKE COMMAND
perform(take(Item)) :-
    % 1. Validity Checks
    at(Here),
    location(Item, Here),         % Is it in the room?
    weight(Item, ItemW),
    current_load(CurrentW),
    max_strength(Max),
    
    % 2. The Logic Calculation
    NewWeight is CurrentW + ItemW,
    
    % 3. Decision
    (NewWeight =< Max ->
        retract(location(Item, Here)),
        assertz(location(Item, player)),
        write('Taken. (Load: '), write(NewWeight), write('/'), write(Max), write(')'), nl
    ;
        write('It is too heavy! You are carrying too much.'), nl
    ).

perform(take(Item)) :-
    at(Here),
    \+ location(Item, Here),      % \+ means "not"
    write('I do not see a '), write(Item), write(' here.'), nl.

% DROP COMMAND
perform(drop(Item)) :-
    location(Item, player),
    at(Here),
    retract(location(Item, player)),
    assertz(location(Item, Here)),
    write('Dropped.'), nl.

perform(drop(_)) :-
    write('You are not carrying that.'), nl.

% INVENTORY COMMAND
perform(inventory) :-
    write('You are carrying:'), nl,
    location(Item, player),       % Find an item the player has
    weight(Item, W),              % Get its weight
    write('- '), write(Item), write(' (Wt: '), write(W), write(')'), nl,
    fail.                         % Force backtracking to find the next item!

perform(inventory) :- true.       % Succeed once the loop above is done.

% Helpers
opposite(north, south).
opposite(south, north).
opposite(east, west).
opposite(west, east).

/* =========================================================================
   THE GAME LOOP (REPL)
   ========================================================================= */
play :-
    write('--- PROLOG ADVENTURE ---'), nl,
    write('Commands: "go north", "look", "take", "dig north to the cave", "quit"'), nl,
    perform(look),
    repeat,            % Loop forever
    write('> '),
    read_line_to_codes(user_input, InputCodes), % Read raw keystrokes
    atom_codes(InputAtom, InputCodes),          % Convert to atom 'go north'
    tokenize_atom(InputAtom, TokenList),        % Convert to list [go, north]
    
    (   phrase(command(Action), TokenList)      % 1. Parse Input
    ->  perform(Action)                         % 2. Execute Action
    ;   write('I do not understand.'), nl, fail % 3. Handle Errors
    ),
    Action = quit,     % Stop repeating if action was quit
    !.                 % Cut to prevent backtracking
