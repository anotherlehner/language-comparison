port module Main exposing (main)

import Dict exposing (Dict)
import Json.Decode as Decode exposing (Decoder, Value)
import Platform

port output : String -> Cmd msg

port prompt : String -> Cmd msg

port quit : () -> Cmd msg

port receiveLine : (String -> msg) -> Sub msg

type alias Room =
    { description : String
    , exits : Dict String String
    , items : List String
    }

type alias GameData =
    { rooms : Dict String Room
    , messages : Dict String String
    , treasureRoom : String
    , start : String
    }

type alias Model =
    { rooms : Dict String Room
    , messages : Dict String String
    , treasureRoom : String
    , current : String
    , inventory : List String
    , active : Bool
    }

type Msg
    = GotInput String

main : Program Value Model Msg
main =
    Platform.worker
        { init = init
        , update = update
        , subscriptions = subscriptions
        }

subscriptions : Model -> Sub Msg
subscriptions model =
    if model.active then
        receiveLine GotInput
    else
        Sub.none

roomDecoder : Decoder Room
roomDecoder =
    Decode.map3 Room
        (Decode.field "description" Decode.string)
        (Decode.field "exits" (Decode.dict Decode.string))
        (Decode.field "items" (Decode.list Decode.string))

gameDataDecoder : Decoder GameData
gameDataDecoder =
    Decode.map4 GameData
        (Decode.field "rooms" (Decode.dict roomDecoder))
        (Decode.field "messages" (Decode.dict Decode.string))
        (Decode.field "treasure_room" Decode.string)
        (Decode.field "start" Decode.string)

init : Value -> ( Model, Cmd Msg )
init flags =
    case Decode.decodeValue gameDataDecoder flags of
        Ok data ->
            let
                model =
                    { rooms = data.rooms
                    , messages = data.messages
                    , treasureRoom = data.treasureRoom
                    , current = data.start
                    , inventory = []
                    , active = True
                    }
                introLines =
                    [ formatMessage model.messages "welcome" ""
                    , formatMessage model.messages "goal" ""
                    ]
                        ++ statusLines model
            in
            ( model
            , Cmd.batch
                [ sendLines introLines
                , sendPrompt model
                ]
            )
        Err err ->
            let
                emptyModel =
                    { rooms = Dict.empty
                    , messages = Dict.empty
                    , treasureRoom = ""
                    , current = ""
                    , inventory = []
                    , active = False
                    }
            in
            ( emptyModel
            , Cmd.batch
                [ output ("Failed to decode data.json: " ++ Decode.errorToString err)
                , quit ()
                ]
            )

update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotInput rawInput ->
            let
                ( nextModel, lines ) =
                    processInput rawInput model
            in
            if nextModel.active && nextModel.current /= nextModel.treasureRoom then
                ( nextModel
                , Cmd.batch
                    [ sendLines (lines ++ statusLines nextModel)
                    , sendPrompt nextModel
                    ]
                )
            else
                ( { nextModel | active = False }
                , Cmd.batch
                    [ sendLines lines
                    , quit ()
                    ]
                )

sendLines : List String -> Cmd Msg
sendLines lines =
    lines
        |> List.map output
        |> Cmd.batch

sendPrompt : Model -> Cmd Msg
sendPrompt model =
    prompt (field model.messages "prompt")

field : Dict String String -> String -> String
field dict key =
    Dict.get key dict |> Maybe.withDefault ""

formatMessage : Dict String String -> String -> String -> String
formatMessage messages key value =
    field messages key
        |> String.replace "{}" value

formatListMessage : Dict String String -> String -> List String -> List String
formatListMessage messages key values =
    if List.isEmpty values then
        []
    else
        [ formatMessage messages key (String.join ", " values) ]

orderedDirections : Dict String String -> List String
orderedDirections exits =
    [ "north", "south", "east", "west" ]
        |> List.filter (\dir -> Dict.member dir exits)

splitWords : String -> List String
splitWords input =
    input
        |> String.trim
        |> String.words

titleItem : String -> String
titleItem input =
    let
        step ch ( acc, prevLetter ) =
            let
                isLetter =
                    Char.isAlpha ch
                mapped =
                    if prevLetter then
                        Char.toLower ch
                    else
                        Char.toUpper ch
            in
            ( String.cons mapped acc, isLetter )
        ( reversed, _ ) =
            String.foldl step ( "", False ) input
    in
    String.reverse reversed

currentRoom : Model -> Maybe Room
currentRoom model =
    Dict.get model.current model.rooms

statusLines : Model -> List String
statusLines model =
    case currentRoom model of
        Nothing ->
            []
        Just room ->
            let
                divider =
                    String.repeat 50 "-"
            in
            [ divider
            , formatMessage model.messages "location" model.current
            , room.description
            ]
                ++ formatListMessage model.messages "exits" (orderedDirections room.exits)
                ++ formatListMessage model.messages "items" room.items
                ++ [ divider ]

hasItem : Model -> String -> Bool
hasItem model itemName =
    List.member itemName model.inventory

setRoomExit : String -> String -> String -> Dict String Room -> Dict String Room
setRoomExit roomName direction destination rooms =
    Dict.update roomName
        (Maybe.map
            (\room ->
                { room | exits = Dict.insert direction destination room.exits }
            )
        )
        rooms

removeFirst : a -> List a -> List a
removeFirst target list =
    case list of
        [] ->
            []
        x :: xs ->
            if x == target then
                xs
            else
                x :: removeFirst target xs

enter : String -> Model -> ( Model, List String )
enter destination model =
    let
        nextModel =
            { model | current = destination }
    in
    if destination == model.treasureRoom then
        ( { nextModel | active = False }
        , [ formatMessage model.messages "game_over" ""
          , formatMessage model.messages "win" ""
          ]
        )
    else
        ( nextModel, [] )

move : String -> Model -> ( Model, List String )
move direction model =
    let
        exits =
            currentRoom model
                |> Maybe.map .exits
                |> Maybe.withDefault Dict.empty
    in
    if model.current == "Entrance Hall" && direction == "east" then
        if hasItem model "Old Key" then
            ( { model
                | rooms = setRoomExit "Entrance Hall" "east" "Storage Room" model.rooms
                , current = "Storage Room"
              }
            , [ formatMessage model.messages "door_opens" "" ]
            )
        else
            ( model, [ formatMessage model.messages "door_sealed" "" ] )
    else if
        (model.current == "Storage Room")
            && hasItem model "Old Key"
            && hasItem model "Machete"
            && not (Dict.member "Treasure Chamber" exits)
    then
        let
            updatedRooms =
                setRoomExit "Storage Room" "east" "Treasure Chamber" model.rooms
            updatedModel =
                { model | rooms = updatedRooms }
            chestMsg =
                formatMessage model.messages "chest_opens" ""
        in
        if direction == "east" then
            let
                ( finalModel, enterMsgs ) =
                    enter "Treasure Chamber" updatedModel
            in
            ( finalModel, chestMsg :: enterMsgs )
        else
            ( updatedModel
            , [ chestMsg
              , formatMessage model.messages "path_open" ""
              ]
            )
    else
        case Dict.get direction exits of
            Just destination ->
                enter destination model
            Nothing ->
                ( model, [ formatMessage model.messages "cannot_go" direction ] )

transferItem : String -> Bool -> Model -> ( Model, List String )
transferItem itemName taking model =
    if taking then
        let
            updatedRooms =
                Dict.update model.current
                    (Maybe.map (\room -> { room | items = removeFirst itemName room.items }))
                    model.rooms
        in
        ( { model
            | rooms = updatedRooms
            , inventory = model.inventory ++ [ itemName ]
          }
        , [ formatMessage model.messages "picked_up" itemName ]
        )
    else
        let
            updatedRooms =
                Dict.update model.current
                    (Maybe.map (\room -> { room | items = room.items ++ [ itemName ] }))
                    model.rooms
        in
        ( { model
            | rooms = updatedRooms
            , inventory = removeFirst itemName model.inventory
          }
        , [ formatMessage model.messages "dropped" itemName ]
        )

handleItem : String -> Bool -> Model -> ( Model, List String )
handleItem rawName taking model =
    let
        itemName =
            titleItem rawName
        roomItems =
            currentRoom model
                |> Maybe.map .items
                |> Maybe.withDefault []
        source =
            if taking then
                roomItems
            else
                model.inventory
    in
    if List.member itemName source then
        transferItem itemName taking model
    else
        let
            msgKey =
                if taking then
                    "no_item"
                else
                    "not_carrying"
        in
        ( model, [ formatMessage model.messages msgKey itemName ] )

itemCommand : Bool -> List String -> Model -> ( Model, List String )
itemCommand taking args model =
    if List.isEmpty args then
        let
            msgKey =
                if taking then
                    "get_what"
                else
                    "drop_what"
        in
        ( model, [ formatMessage model.messages msgKey "" ] )
    else
        handleItem (String.join " " args) taking model

showInventory : Model -> ( Model, List String )
showInventory model =
    if List.isEmpty model.inventory then
        ( model, [ formatMessage model.messages "inventory_empty" "" ] )
    else
        ( model, formatListMessage model.messages "inventory" model.inventory )

quitGame : Model -> ( Model, List String )
quitGame model =
    ( { model | active = False }
    , [ formatMessage model.messages "quit" "" ]
    )

processInput : String -> Model -> ( Model, List String )
processInput rawInput model =
    let
        trimmed =
            String.trim rawInput
    in
    if String.isEmpty trimmed then
        ( model, [] )
    else
        case splitWords (String.toLower trimmed) of
            [] ->
                ( model, [] )
            "quit" :: _ ->
                quitGame model
            "exit" :: _ ->
                quitGame model
            "go" :: args ->
                case args of
                    [] ->
                        ( model, [ formatMessage model.messages "go_where" "" ] )
                    direction :: _ ->
                        move direction model
            "get" :: args ->
                itemCommand True args model
            "take" :: args ->
                itemCommand True args model
            "drop" :: args ->
                itemCommand False args model
            "look" :: _ ->
                -- `update` automatically appends `statusLines` after every active turn,
                -- matching the original Janet/ClojureScript loop behavior.
                ( model, [] )
            "inventory" :: _ ->
                showInventory model
            "i" :: _ ->
                showInventory model
            "help" :: _ ->
                ( model, [ formatMessage model.messages "help" "" ] )
            _ ->
                ( model, [ formatMessage model.messages "unknown" rawInput ] )