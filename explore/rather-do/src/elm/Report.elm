module Report exposing (Msg,update,view)

import Html exposing (..)
import Html.App as App
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Debug
import String
import List
import Keyboard
import RatherDoCore exposing (RatherMode(..),Model)
import RatherDoUtils exposing (viewPanel, rankedVotes, primaryButton)

type Msg
  = ShowItems

update : Msg -> Model -> Model
update msg model =
  case msg of
    ShowItems ->
      {model | mode = Collect, votes = []}

view : Model -> Html Msg
view model =
  let
    isDisabled = model.mode /= Report
    panelType = if not isDisabled then "panel-primary" else "panel-default"
    counted = (rankedVotes model.votes)
  in
    viewPanel "Rankings" panelType [
      -- p [] [ text (toString counted) ],
      table [ class "table" ] [
        thead [] [
          tr [] [
            th [] [ text "Rank" ],
            th [] [ text "Item" ],
            th [] [ text "Votes" ]
          ]
        ],
        tbody []
          (List.map (\(i,v,x) -> tr [] [
            th [] [ text (toString i) ],
            th [] [ text x ],
            th [] [ text (toString v) ]
          ]) counted)
      ],
      primaryButton ShowItems "Wow, cool... start over?"
    ]
