module Question exposing (Msg, update, view)

import Html exposing (..)
import Html.App as App
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Debug
import String
import List
import Keyboard
import RatherDoCore exposing(RatherMode(..),Model)
import RatherDoUtils exposing (errors,alreadyVoted,indexedPairs,viewPanel,primaryButton)

type Msg
  = ShowReport
  | Vote (Int,String)

update : Msg -> Model -> Model
update msg model =
  case msg of
    ShowReport ->
      -- TODO: kindof inefficient to be generating indexedPairs everywhere so
      -- at some point move indexedPairs to the model instead?
      if List.length model.votes == List.length (indexedPairs model.items) then
        {model | error = "", mode = Report}
      else
        {model | error = "Please answer all the questions before continueing"}

    Vote (i,x) ->
      if (alreadyVoted i model.votes) then
        {model | votes =
          ((i,x) :: List.filter (\(a,b) -> a /= i) model.votes)}
      else
        {model | votes = ((i,x) :: model.votes)}

radio : (Int,String,String) -> Bool -> Html Msg
radio (i,a,b) isDisabled =
  div [] [
    label [] [
      input [ type' "radio", name (a ++ b),
        onCheck (\_ -> Vote (i,a)),
        disabled isDisabled ] [],
      text (" " ++ a ++ " or ")
    ],
    label [ class "secondQuestion" ] [
      input [ type' "radio", name (a ++ b),
        onCheck (\_ -> Vote (i,b)),
        disabled isDisabled ] [],
      text (" " ++ b ++ " ?")
    ]
  ]

view : Model -> Html Msg
view model =
  let
    isDisabled = model.mode /= Question
    panelType = if not isDisabled then "panel-primary" else "panel-default"
    thePairs = (indexedPairs model.items)
  in
    viewPanel "Questions" panelType [
      p [] [ errors model ],
      -- p [] [ text (toString thePairs) ],
      ul [ class "list-group"] (List.map (\q -> li [ class "list-group-item"]
        [ radio q isDisabled ]) thePairs),
      primaryButton ShowReport "Done! Show me the rankings!"
    ]
