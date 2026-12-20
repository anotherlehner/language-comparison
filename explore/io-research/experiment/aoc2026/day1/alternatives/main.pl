:- use_module(library(readutil)).
:- use_module(library(lists)).

main :-
    read_string(user_input, _, Input),
    split_string(Input, " \n\r\t", " \n\r\t", Tokens),
    maplist(number_string, Ids, Tokens),
    msort(Ids, Sorted),
    clumped(Sorted, Frequencies),
    sort(2, @>=, Frequencies, [A-_, B-_, C-_|_]),
    Product is A * B * C,
    format("~d~n", [Product]).

:- initialization(main, main).
