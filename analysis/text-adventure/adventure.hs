import Control.Monad (unless, when)
import qualified Data.ByteString.Lazy as BS
import Data.Char (isSpace, toLower, toTitle, toUpper)
import Data.List (delete, dropWhileEnd, intercalate, isPrefixOf)
import Data.Maybe (fromMaybe)
import OrderedJSON
import System.IO (hFlush, isEOF, stdout)

data Room = Room
  { description :: String
  , exits :: [(String, String)]
  , items :: [String]
  }

data Game = Game
  { place :: String
  , rooms :: [(String, Room)]
  , inventory :: [String]
  , active :: Bool
  }

field :: String -> JSON -> JSON
field k (Obj xs) = fromMaybe (error k) (lookup k xs)
field k _ = error k

text :: JSON -> String
text (Str s) = s
text _ = error "string"

object :: JSON -> [(String, JSON)]
object (Obj xs) = xs
object _ = error "object"

array :: JSON -> [JSON]
array (Arr xs) = xs
array _ = error "array"

roomFrom :: JSON -> Room
roomFrom v =
  Room
    (text (field "description" v))
    [(k, text x) | (k, x) <- object (field "exits" v)]
    (map text (array (field "items" v)))

room :: Game -> Room
room g = fromMaybe (error (place g)) (lookup (place g) (rooms g))

updateRoom :: (Room -> Room) -> Game -> Game
updateRoom f g =
  g {rooms = [(k, if k == place g then f r else r) | (k, r) <- rooms g]}

setExit :: String -> String -> [(String, String)] -> [(String, String)]
setExit key val xs =
  let updated = [(k, if k == key then val else v) | (k, v) <- xs]
  in if any ((== key) . fst) xs then updated else xs ++ [(key, val)]

openExit :: String -> String -> Game -> Game
openExit dir dest = updateRoom (\r -> r {exits = setExit dir dest (exits r)})

replace :: String -> String -> String -> String
replace from to s
  | from `isPrefixOf` s = to ++ replace from to (drop (length from) s)
  | otherwise = case s of
      [] -> []
      c : cs -> c : replace from to cs

title :: String -> String
title = go False
  where
    go _ [] = []
    go prev (c : cs) =
      (if prev then toLower c else toTitle c) : go (toLower c /= toUpper c) cs

say :: JSON -> String -> String -> IO ()
say msgs key val = putStrLn (replace "{}" val (text (field key msgs)))

sayList :: JSON -> String -> [String] -> IO ()
sayList msgs key vals = unless (null vals) (say msgs key (intercalate ", " vals))

reply :: JSON -> String -> String -> Game -> IO Game
reply msgs key val g = say msgs key val >> pure g

status :: JSON -> Game -> IO ()
status msgs g = do
  let r = room g
      bar = replicate 50 '-'
  putStrLn bar
  say msgs "location" (place g)
  putStrLn (description r)
  sayList msgs "exits" (map fst (exits r))
  sayList msgs "items" (items r)
  putStrLn bar

hasItems :: [String] -> Game -> Bool
hasItems names g = all (`elem` inventory g) names

enter :: JSON -> String -> Game -> String -> IO Game
enter msgs treasure g dest = do
  let g' = g {place = dest}
  if dest == treasure
    then do
      say msgs "game_over" ""
      say msgs "win" ""
      pure (g' {active = False})
    else pure g'

move :: JSON -> String -> Game -> String -> IO Game
move msgs treasure g dir
  | place g == "Entrance Hall" && dir == "east" =
      if hasItems ["Old Key"] g
        then do
          say msgs "door_opens" ""
          pure ((openExit "east" "Storage Room" g) {place = "Storage Room"})
        else reply msgs "door_sealed" "" g
  | place g == "Storage Room"
      && hasItems ["Machete", "Old Key"] g
      && not (any ((== "Treasure Chamber") . fst) (exits (room g))) = do
      say msgs "chest_opens" ""
      let g' = openExit "east" "Treasure Chamber" g
      if dir == "east"
        then enter msgs treasure g' "Treasure Chamber"
        else reply msgs "path_open" "" g'
  | otherwise =
      case lookup dir (exits (room g)) of
        Just dest -> enter msgs treasure g dest
        Nothing -> reply msgs "cannot_go" dir g

itemCommand :: JSON -> Game -> Bool -> [String] -> IO Game
itemCommand msgs g taking [] =
  reply msgs (if taking then "get_what" else "drop_what") "" g
itemCommand msgs g taking args = do
  let name = title (unwords args)
      (msgKey, missKey, roomFn, invFn) =
        if taking
          then ("picked_up", "no_item", delete name, (++ [name]))
          else ("dropped", "not_carrying", (++ [name]), delete name)
      present = name `elem` (if taking then items (room g) else inventory g)
  if present
    then do
      say msgs msgKey name
      let g' = updateRoom (\r -> r {items = roomFn (items r)}) g
      pure (g' {inventory = invFn (inventory g)})
    else reply msgs missKey name g

showInventory :: JSON -> Game -> IO Game
showInventory msgs g =
  case inventory g of
    [] -> reply msgs "inventory_empty" "" g
    xs -> sayList msgs "inventory" xs >> pure g

process :: JSON -> String -> Game -> String -> IO Game
process msgs treasure g input =
  case words (map toLower input) of
    [] -> pure g
    cmd : args
      | cmd `elem` ["quit", "exit"] -> do
          say msgs "quit" ""
          pure (g {active = False})
      | cmd == "go" ->
          case args of
            [] -> reply msgs "go_where" "" g
            dir : _ -> move msgs treasure g dir
      | cmd `elem` ["get", "take"] -> itemCommand msgs g True args
      | cmd == "drop" -> itemCommand msgs g False args
      | cmd == "look" -> status msgs g >> pure g
      | cmd `elem` ["inventory", "i"] -> showInventory msgs g
      | cmd == "help" -> reply msgs "help" "" g
      | otherwise -> reply msgs "unknown" input g

gameLoop :: JSON -> String -> Game -> IO ()
gameLoop msgs treasure g =
  when (active g && place g /= treasure) $ do
    status msgs g
    putStr (text (field "prompt" msgs))
    hFlush stdout
    end <- isEOF
    unless end $ do
      line <- getLine
      let trimmed = dropWhileEnd isSpace (dropWhile isSpace line)
      process msgs treasure g trimmed >>= gameLoop msgs treasure

main :: IO ()
main = do
  raw <- BS.readFile "data.json"
  let doc = parseJSON raw
      msgs = field "messages" doc
      treasure = text (field "treasure_room" doc)
      start =
        Game
          (text (field "start" doc))
          [(k, roomFrom v) | (k, v) <- object (field "rooms" doc)]
          []
          True
  say msgs "welcome" ""
  say msgs "goal" ""
  gameLoop msgs treasure start