module Main exposing (main)

import Browser
import Browser.Events exposing (onAnimationFrame)
import Random
import Svg exposing (..)
import Svg.Attributes exposing (..)

type alias Model = { x : Int, y : Int, history : List ( Int, Int ) }
type Msg = Tick | Step ( Int, Int )

main =
    Browser.element
        { init = \_ -> ( { x = 120, y = 68, history = [ ( 120, 68 ) ] }, Cmd.none )
        , update = update
        , subscriptions = \_ -> onAnimationFrame (\_ -> Tick)
        , view = view
        }

update msg model =
    case msg of
        Tick ->
            ( model, Random.generate Step (Random.pair (Random.int -1 1) (Random.int -1 1)) )

        Step ( dx, dy ) ->
            let ( nx, ny ) = ( model.x + dx, model.y + dy )
            in ( { model | x = nx, y = ny, history = ( nx, ny ) :: model.history }, Cmd.none )

view model =
    svg [ width "240", height "136", viewBox "0 0 240 136" ]
        ( rect [ width "240", height "136", fill "#1a1c2c" ] []
        :: text_ [ x "5", y "12", fill "#f4f4f4", fontSize "10", fontFamily "monospace" ] [ text "Random Walker (Elm)" ]
        :: List.map (\( px, py ) -> rect [ x (String.fromInt px), y (String.fromInt py), width "1", height "1", fill "#ff0044" ] []) model.history
        )