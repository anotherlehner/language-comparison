module Main where

import Prelude

import Data.Array as Array
import Data.Char as Char
import Data.Argonaut.Core (Json, jsonNull)
import Data.Argonaut.Core as Json
import Data.Argonaut.Parser (jsonParser)
import Data.Either (Either(..))
import Data.Maybe (Maybe(..), fromMaybe, maybe)
import Data.String (joinWith, split, toLower, toUpper, trim)
import Data.String.CodeUnits (fromCharArray, toCharArray)
import Data.String.Pattern (Pattern(..))
import Data.Tuple (Tuple(..))
import Effect (Effect)
import Effect.Console (log)
import Effect.Exception (throw)
import Effect.Ref as Ref
import Foreign.Object as Object
import Node.Encoding (Encoding(..))
import Node.EventEmitter (on_)
import Node.FS.Sync (readTextFile)
import Node.ReadLine (close, createConsoleInterface, lineH, noCompletion, prompt, setPrompt)

type Exit = Tuple String String
type Room = { description :: String, exits :: Array Exit, items :: Array String }
type State =
  { current :: String
  , inventory :: Array String
  , world :: Array (Tuple String Room)
  , messages :: Array (Tuple String String)
  , treasure :: String
  , active :: Boolean
  }

fields :: Json -> Array (Tuple String Json)
fields = maybe [] Object.toUnfoldable <<< Json.toObject

values :: Json -> Array Json
values = fromMaybe [] <<< Json.toArray

lookup :: String -> Json -> Json
lookup k j = fromMaybe jsonNull (Json.toObject j >>= Object.lookup k)

str :: Json -> String
str = fromMaybe "" <<< Json.toString

getStr :: String -> Json -> String
getStr k j = str (lookup k j)

words :: String -> Array String
words =
  Array.filter (_ /= "") <<< split (Pattern " ") <<< fromCharArray
    <<< map (\c -> if Array.elem (Char.toCharCode c) [ 9, 10, 11, 12, 13, 32 ] then ' ' else c)
    <<< toCharArray

cap :: String -> String
cap s = case Array.uncons (toCharArray (toLower s)) of
  Nothing -> ""
  Just { head, tail } -> toUpper (fromCharArray [ head ]) <> fromCharArray tail

removeFirst :: String -> Array String -> Array String
removeFirst x = go false
  where
  go done xs = case Array.uncons xs of
    Nothing -> []
    Just { head, tail } ->
      if not done && head == x then tail else [ head ] <> go (done || head == x) tail

msg :: String -> State -> String
msg k st = maybe "" (\(Tuple _ v) -> v) (Array.find (\(Tuple n _) -> n == k) st.messages)

say :: String -> String -> State -> Effect Unit
say k v st = log (joinWith v (split (Pattern "{}") (msg k st)))

say0 :: String -> State -> Effect Unit
say0 k st = say k "" st

sayList :: String -> Array String -> State -> Effect Unit
sayList k xs st = unless (Array.null xs) (say k (joinWith ", " xs) st)

stay :: String -> String -> State -> Effect State
stay k v st = say k v st $> st

stay0 :: String -> State -> Effect State
stay0 k st = stay k "" st

roomOf :: State -> Room
roomOf st =
  fromMaybe { description: "", exits: [], items: [] }
    (map (\(Tuple _ r) -> r) (Array.find (\(Tuple n _) -> n == st.current) st.world))

setExit :: String -> String -> Array Exit -> Array Exit
setExit dir tgt exits =
  if Array.any (\(Tuple d _) -> d == dir) exits then
    map (\(Tuple d dest) -> Tuple d (if d == dir then tgt else dest)) exits
  else exits <> [ Tuple dir tgt ]

updRoom :: (Room -> Room) -> State -> Array (Tuple String Room)
updRoom f st = map (\(Tuple n r) -> Tuple n (if n == st.current then f r else r)) st.world

has :: String -> State -> Boolean
has item st = Array.elem item st.inventory

playing :: State -> Boolean
playing st = st.active && st.current /= st.treasure

display :: State -> Effect Unit
display st = do
  let r = roomOf st
      bar = joinWith "" (Array.replicate 50 "-")
  log bar *> say "location" st.current st *> log r.description
  sayList "exits" (map (\(Tuple d _) -> d) r.exits) st
  sayList "items" r.items st *> log bar

enter :: String -> State -> Effect State
enter dest st = do
  let next = st { current = dest }
  if next.current == next.treasure then do
    say0 "game_over" next *> say0 "win" next
    pure (next { active = false })
  else pure next

move :: String -> State -> Effect State
move dir st = do
  let r = roomOf st
  if st.current == "Entrance Hall" && dir == "east" then
    if has "Old Key" st then do
      say0 "door_opens" st
      pure (st { current = "Storage Room", world = updRoom (\rm -> rm { exits = setExit "east" "Storage Room" rm.exits }) st })
    else stay0 "door_sealed" st
  else if st.current == "Storage Room" && has "Machete" st && has "Old Key" st
    && not (Array.any (\(Tuple _ tgt) -> tgt == "Treasure Chamber") r.exits) then do
    say0 "chest_opens" st
    let opened = st { world = updRoom (\rm -> rm { exits = setExit "east" "Treasure Chamber" rm.exits }) st }
    if dir == "east" then enter "Treasure Chamber" opened else stay0 "path_open" opened
  else case Array.find (\(Tuple d _) -> d == dir) r.exits of
    Just (Tuple _ tgt) -> enter tgt st
    Nothing -> stay "cannot_go" dir st

itemCmd :: Boolean -> Array String -> State -> Effect State
itemCmd taking xs st
  | Array.null xs = stay0 (if taking then "get_what" else "drop_what") st
  | otherwise = do
      let item = joinWith " " (map cap xs)
          r = roomOf st
          src = if taking then r.items else st.inventory
      if Array.elem item src then do
        say (if taking then "picked_up" else "dropped") item st
        let nextItems = if taking then removeFirst item r.items else r.items <> [ item ]
            nextInv = if taking then st.inventory <> [ item ] else removeFirst item st.inventory
        pure (st { inventory = nextInv, world = updRoom (\rm -> rm { items = nextItems }) st })
      else stay (if taking then "no_item" else "not_carrying") item st

process :: String -> State -> Effect State
process input st =
  let parts = map toLower (words input)
      act = fromMaybe "" (Array.head parts)
      rest = Array.drop 1 parts
  in case act of
    "" -> pure st
    "quit" -> say0 "quit" st $> (st { active = false })
    "exit" -> say0 "quit" st $> (st { active = false })
    "go" -> maybe (stay0 "go_where" st) (\d -> move d st) (Array.head rest)
    "get" -> itemCmd true rest st
    "take" -> itemCmd true rest st
    "drop" -> itemCmd false rest st
    "look" -> display st $> st
    "inventory" -> (if Array.null st.inventory then say0 "inventory_empty" st else sayList "inventory" st.inventory st) $> st
    "i" -> (if Array.null st.inventory then say0 "inventory_empty" st else sayList "inventory" st.inventory st) $> st
    "help" -> stay0 "help" st
    _ -> stay "unknown" input st

runGame :: State -> Effect Unit
runGame initState = do
  iface <- createConsoleInterface noCompletion
  setPrompt (msg "prompt" initState) iface
  ref <- Ref.new initState
  let loop = Ref.read ref >>= \st -> when (playing st) (display st *> prompt iface)
  on_ lineH
    ( \input -> do
        st <- Ref.read ref
        when (playing st) do
          nxt <- process (trim input) st
          Ref.write nxt ref
          if playing nxt then loop else close iface
    )
    iface
  loop

main :: Effect Unit
main = do
  src <- readTextFile UTF8 "data.json"
  worldData <- either throw pure (jsonParser src)
  let
    state =
      { current: getStr "start" worldData
      , inventory: []
      , world:
          map
            ( \(Tuple name val) ->
                Tuple name
                  { description: getStr "description" val
                  , exits: map (\(Tuple d tgt) -> Tuple d (str tgt)) (fields (lookup "exits" val))
                  , items: map str (values (lookup "items" val))
                  }
            )
            (fields (lookup "rooms" worldData))
      , messages: map (\(Tuple k v) -> Tuple k (str v)) (fields (lookup "messages" worldData))
      , treasure: getStr "treasure_room" worldData
      , active: true
      }
  say0 "welcome" state *> say0 "goal" state *> runGame state