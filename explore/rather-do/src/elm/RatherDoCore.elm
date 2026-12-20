module RatherDoCore exposing (..)

type RatherMode = Collect | Question | Report

type alias Model =
  { items : List String -- the items to Question questions about
  , inputBox : String -- any partially entered item (tied to input box)
  , mode : RatherMode
  , votes : List (Int,String) -- int here is the index of the pair the vote came from
  , error : String
  }
