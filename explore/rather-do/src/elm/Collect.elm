module Collect exposing (Msg,Msg(..), update, view)

import Html exposing (..)
import Html.App as App
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Debug
import String
import List
import Keyboard
import RatherDoCore exposing(RatherMode(..),Model)
import RatherDoUtils exposing (errors,viewPanel,primaryButton)

addNewItem : Model -> Model
addNewItem model =
  if String.isEmpty (String.trim model.inputBox) then
    model
  else
    Model (List.append model.items [model.inputBox]) "" model.mode [] ""

type Msg
  = AskTheQuestions
  | KeyMsg Keyboard.KeyCode
  | UpdateInputBox String
  | SubmitNewItem
  | ClearItems

update : Msg -> Model -> Model
update msg model =
  case msg of
    AskTheQuestions ->
      if List.length model.items < 2 then
        {model | error = "Please enter at least 2 items"}
      else
        {model | error = "", mode = Question}

    UpdateInputBox i ->
      {model | inputBox = i}

    SubmitNewItem ->
      addNewItem model

    KeyMsg c ->
      if c == 13 then
        addNewItem model
      else
        model

    ClearItems ->
      {model | error = "", items = []}

view : Model -> Html Msg
view model =
  let
    isDisabled = model.mode /= Collect
    panelType = if not isDisabled then "panel-primary" else "panel-default"
    currentItems = if (List.isEmpty model.items)
      then span [ class "noItems" ] [ text "(Enter some items below. Press enter to add them)"]
      else ul [ id "items" ] (List.map (\l -> li [ class "item" ] [ text l ]) model.items)
  in
    viewPanel "Items" panelType [
      --p [] [ text (toString model) ],
      p [] [ errors model ],
      p [] [ currentItems ],
      p [] [
        input [ type' "text", placeholder "name something",
          value model.inputBox, onInput UpdateInputBox, disabled isDisabled ] [],
        button [ onClick SubmitNewItem ] [ text "Add" ],
        button [ onClick ClearItems ] [ text "Clear Items" ]
      ],
      p [] [
        primaryButton AskTheQuestions "All done, ask me the questions!"
      ]
    ]
