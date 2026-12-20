import Html exposing (..)
import Html.App as App
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import String
import List
import Keyboard
import RatherDoUtils exposing (..)
import RatherDoCore exposing (..)
import Collect
import Question
import Report

main =
  App.program
    { init = init
    , view = view
    , update = uppies
    , subscriptions = subscriptions
    }

init : (Model, Cmd Msg)
init =
  (Model [] "" Collect [] "", Cmd.none)

-- UPDATE
type Msg
  = KeyMsg Keyboard.KeyCode
  | Col Collect.Msg
  | Que Question.Msg
  | Rep Report.Msg

uppies : Msg -> Model -> (Model, Cmd Msg)
uppies msg model =
  (update msg model, Cmd.none)

update : Msg -> Model -> Model
update msg model =
  case msg of
    Col msg ->
      Collect.update msg model

    Que msg ->
      Question.update msg model

    Rep msg ->
      Report.update msg model

    KeyMsg c ->
      -- this is hacky isnt it? Should I have to manually broker keypresses?
      if model.mode == Collect then
        Collect.update (Collect.KeyMsg c) model
      else
        model

-- SUBSCRIPTIONS
subscriptions : Model -> Sub Msg
subscriptions model =
  Keyboard.presses KeyMsg

-- VIEW
css : String -> Html Msg
css path =
  node "link" [ rel "stylesheet", href path ] []

viewHeader : Html Msg
viewHeader =
  div [ class "jumbotron" ] [
    h1 [] [ text "RatherDo" ],
    p [] [
      text "by Martylookalike -- ",
      a [ href "https://gitlab.com/clockworkmartian/rather-do" ] [
        text "gitlab.com/clockworkmartian/rather-do"
      ],
      p [] [text "Coded with Elm and Bootstrap"]
    ]
  ]

viewInstructions : Html Msg
viewInstructions =
  div [ class "well" ] [
    p [] [ text """Enter a series of items you would like to rank by answering
      questions comparing pairs of items in your list. For example, if I
      entered the list "a","b", and "c" then I would be asked which I would
      prefer like this: "a or b?", "a or c?", and "b or c?". Once the questions
      are answered the bottom panel will be show the resulting ranking."""]
  ]

viewFooter : Html Msg
viewFooter =
  div [ class "well" ] [
    p [] [ text """Thanks for playing with this silly little app. Maybe you can
      use a method like this yourself in the future if you're having a hard time
      tricking yourself into honestly ranking a list of things to decide which
      one you'd rather be doing ;)""" ]
  ]

view : Model -> Html Msg
view model =
  let
    theView =
      case model.mode of
        Collect -> App.map Col (Collect.view model)
        Question -> App.map Que (Question.view model)
        Report -> App.map Rep (Report.view model)
  in
    div [ class "container" ] [
      css "css/bootstrap.min.css", -- TEMPORARY: remove me before deploy?
      css "css/style.css",
      -- Could theoretically move the header/footer stuff to the custom
      -- html file instead of here and then load elm for just single node?
      viewHeader,
      viewInstructions,
      theView,
      viewFooter
    ]
