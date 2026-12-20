module RatherDoUtils exposing (..)

import Html exposing (..)
import Html.App as App
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import List exposing (map,append,concat,indexedMap)
import String
import RatherDoCore exposing (Model)

indexedPairs : List String -> List (Int,String,String)
indexedPairs list =
  let
    ps = pairs list
  in
    indexedMap (\i (a,b) -> (i,a,b)) ps

pairs : List String -> List (String,String)
pairs list =
  case list of
    [] -> []
    [a] -> []
    a::b::rest -> concat [
      (subPairs list),
      (pairs (b :: rest))
    ]

subPairs : List String -> List (String,String)
subPairs list =
  case list of
    [] -> []
    [a] -> []
    a::b::rest -> concat [
      [(a,b)],
      (subPairs (a :: rest))
    ]

alreadyVoted : Int -> List (Int,String) -> Bool
alreadyVoted i list =
  case list of
    [] -> False
    [(a,_)] -> if a == i then True else False
    (a,_)::rest ->
      if a == i then True else
        alreadyVoted i rest

numPresent : String -> List (Int,String) -> Int
numPresent x list =
  List.length (List.filter (\(i,a) -> if x == a then True else False) list)

countVotes : List (Int,String) -> List (Int,String)
countVotes votes =
  List.sortWith voteComparator (List.foldl (\(i,x) b ->
    if (numPresent x b) > 0
      then b
      else ((numPresent x votes),x) :: b) [] votes)

voteComparator : (Int,String) -> (Int,String) -> Order
voteComparator (i,a) (j,b) =
  case compare i j of
    LT -> GT
    EQ -> EQ
    GT -> LT

rankHelper : List(Int,String) -> Int -> List (Int,Int,String)
rankHelper votes index =
  case votes of
    [] -> []
    [(a,b)] -> [(index,a,b)]
    (a,b)::(c,d)::rest -> (index,a,b) :: (rankHelper ((c,d)::rest) (index+1))

rankedVotes : List (Int,String) -> List (Int,Int,String)
rankedVotes votes =
  let
    countedVotes = (countVotes votes)
    initialRank = 1
  in
    rankHelper countedVotes initialRank

viewPanel : String -> String -> List (Html a) -> Html a
viewPanel title variety body =
  -- TODO: Add a maybe for variety to make it optional
  div [ class ("panel " ++ variety) ] [
    div [ class "panel-heading" ] [
      h3 [ class "panel-title" ] [ text title ]
    ],
    div [ class "panel-body" ] body
  ]

primaryButton : a -> String -> Html a
primaryButton event buttonText =
  button [ onClick event, class "btn btn-sm btn-primary" ] [
    text buttonText
  ]

errors : Model -> Html a
errors model =
  let
    hasError = not (String.isEmpty model.error)
  in
    if hasError then
      div [ class "alert alert-danger" ] [
        p [] [ text model.error ]
      ]
    else
      div [] []
