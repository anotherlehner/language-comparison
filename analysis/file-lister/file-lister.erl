-module(list_files).
-export([main/0]).

main() ->
    case file:cwd() of
        {ok, Path} ->
            io:format("--- Contents of Current Directory (~p): ---~n", [Path]),
            list_dir_contents(Path);
        {error, Reason} ->
            io:format("Error getting current directory: ~p~n", [Reason])
    end,
    ok.

list_dir_contents(Path) ->
    case file:list_dir(Path) of
        {ok, FileList} ->
            lists:foreach(fun(File) -> io:format("~s~n", [File]) end, FileList),
            io:format("------------------------------------~n");
        {error, Reason} ->
            io:format("Error listing directory contents: ~p~n", [Reason])
    end.
