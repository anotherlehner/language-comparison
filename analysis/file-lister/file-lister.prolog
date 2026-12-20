list_files :-
    working_directory(CWD, CWD),
    format('~n--- Listing contents of: ~w ---~n', [CWD]),
    
    catch(
        read_directory(CWD, Files),
        Exception,
        (
            format('ERROR: Failed to read directory.~n'),
            format('Reason: ~w~n', [Exception]),
            fail
        )
    ),
    
    sort(Files, SortedFiles),
    
    print_files(SortedFiles),
    
    format('------------------------------------~n', []).

print_files([]).

print_files([File | Rest]) :-
    format('~w~n', [File]),
    print_files(Rest).

:- initialization(list_files).