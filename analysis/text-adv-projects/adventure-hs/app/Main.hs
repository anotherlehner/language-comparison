import System.IO (hFlush, stdout)
import Data.List (find, intercalate)
import Data.Char (toLower)

-- --- Data Structures ---

-- Define the structure of a room in the static world
data Room = Room
    { rId    :: Int
    , rName  :: String
    , rDesc  :: String
    , rExits :: [(String, Int)] -- Direction, RoomID
    }
    deriving (Show, Eq)

-- Define an item
data Item = Item
    { iName :: String
    , iDesc :: String
    }
    deriving (Show, Eq)

-- Define the dynamic game state (what changes as the player plays)
data GameState = GameState
    { currentRoomId :: Int
    , inventory     :: [Item]
    , roomItems     :: [(Int, [Item])] -- RoomID, List of items currently there
    }
    deriving (Show)

-- --- World Definition (Static Data) ---

-- All rooms in the game
worldRooms :: [Room]
worldRooms = [
    Room 1 "Starting Chamber"
        "You are in a dimly lit starting chamber. The air smells of dust and old parchment. There is a single exit to the north. A wooden torch lies on the ground."
        [("north", 2)],
    Room 2 "Narrow Corridor"
        "You are in a narrow corridor. The air is cool here. Exits lead south (back to the start) and west."
        [("south", 1), ("west", 3)],
    Room 3 "Treasure Room"
        "You stand in a small, damp treasure room! Sunlight filters in from a crack in the ceiling. A small, silver key is gleaming on a pedestal. The only exit is east."
        [("east", 2)]
  ]

-- All dynamic items initially placed in rooms
initialRoomItems :: [(Int, [Item])]
initialRoomItems = [
    (1, [Item "torch" "A simple wooden torch. Might illuminate your path."]),
    (3, [Item "key" "A small, silver key. It looks important."])
  ]

-- Initial game state
initialState :: GameState
initialState = GameState
    { currentRoomId = 1
    , inventory     = []
    , roomItems     = initialRoomItems
    }

-- --- Utility Functions ---

-- Find the current room definition
getCurrentRoom :: GameState -> Room
getCurrentRoom gs =
    case find (\r -> rId r == currentRoomId gs) worldRooms of
        Just r -> r
        Nothing -> error "Corrupted GameState: Room ID not found."

-- Get the items currently in the room
getItemsInCurrentRoom :: GameState -> [Item]
getItemsInCurrentRoom gs =
    case find (\(rid, _) -> rid == currentRoomId gs) (roomItems gs) of
        Just (_, items) -> items
        Nothing         -> [] -- No entry means no items

-- Update the items in a specific room
updateRoomItems :: Int -> [Item] -> GameState -> GameState
updateRoomItems targetId newItems gs =
    let
        -- Remove the old entry for the target room
        filteredItems = filter (\(rid, _) -> rid /= targetId) (roomItems gs)
        -- Add the new entry only if there are items (otherwise the entry is deleted)
        newRoomItems = if null newItems
                       then filteredItems
                       else (targetId, newItems) : filteredItems
    in
        gs { roomItems = newRoomItems }

-- --- Game Logic (Commands) ---

-- Handles the 'go' command
commandGo :: [String] -> GameState -> (GameState, String)
commandGo [] gs = (gs, "Go where? Specify a direction.")
commandGo (dir:_) gs =
    let
        room = getCurrentRoom gs
        direction = map toLower dir
    in
        case lookup direction (rExits room) of
            Just newId ->
                let newGs = gs { currentRoomId = newId }
                in (newGs, commandLook newGs) -- FIX: Changed 'look' to 'commandLook'
            Nothing ->
                (gs, "You cannot go that way. Valid exits: " ++ intercalate ", " (map fst (rExits room)))

-- Handles the 'look' command
commandLook :: GameState -> String
commandLook gs =
    let
        room = getCurrentRoom gs
        items = getItemsInCurrentRoom gs
        itemDesc = if null items
                   then "There are no items of interest here."
                   else "You see: " ++ intercalate ", " (map iName items) ++ "."
        exitDesc = "Exits: " ++ intercalate ", " (map fst (rExits room)) ++ "."
    in
        rName room ++ "\n" ++
        replicate (length (rName room)) '=' ++ "\n" ++
        rDesc room ++ "\n" ++
        itemDesc ++ "\n" ++
        exitDesc

-- Handles the 'take' command
commandTake :: [String] -> GameState -> (GameState, String)
commandTake [] gs = (gs, "Take what? Specify an item name.")
commandTake (itemName:_) gs =
    let
        roomItems = getItemsInCurrentRoom gs
        itemToTake = find (\i -> map toLower (iName i) == map toLower itemName) roomItems
    in
        case itemToTake of
            Just item ->
                let
                    -- Remove item from room
                    newRoomItems = filter (/= item) roomItems
                    newGs1 = updateRoomItems (currentRoomId gs) newRoomItems gs
                    -- Add item to inventory
                    newGs2 = newGs1 { inventory = item : inventory newGs1 }
                in
                    (newGs2, "You take the " ++ iName item ++ " and put it in your bag.")
            Nothing ->
                (gs, "I don't see a '" ++ itemName ++ "' here to take.")

-- Handles the 'inventory' command
commandInventory :: GameState -> String
commandInventory gs =
    if null (inventory gs)
    then "Your inventory is empty."
    else "You are carrying:\n" ++ intercalate "\n" (map (\i -> "- " ++ iName i ++ " (" ++ iDesc i ++ ")") (inventory gs))

-- The main command processor
processCommand :: GameState -> String -> (GameState, String)
processCommand gs input =
    let
        words' = words (map toLower input)
        (command, args) = case words' of
            []      -> ("", [])
            (c:rest) -> (c, rest)
    in
    case command of
        "go"        -> commandGo args gs
        "look"      -> (gs, commandLook gs)
        "take"      -> commandTake args gs
        "inventory" -> (gs, commandInventory gs)
        "quit"      -> (gs, "Quitting game. Goodbye!")
        "help"      -> (gs, "Available commands: go [direction], look, take [item], inventory, help, quit.")
        ""          -> (gs, "")
        _           -> (gs, "Unknown command. Try 'help'.")

-- --- Game Loop ---

-- Main game loop
gameLoop :: GameState -> IO ()
gameLoop gs = do
    putStr "> "
    hFlush stdout -- Ensure the prompt is shown immediately
    input <- getLine

    let (newGs, output) = processCommand gs input

    putStrLn ""
    putStrLn output
    putStrLn ""

    case map toLower (head (words input)) of
        "quit" -> return () -- End the recursion
        _      -> gameLoop newGs

-- Main entry point
main :: IO ()
main = do
    putStrLn "--- The Dungeon Text Adventure ---"
    putStrLn "Type 'help' for a list of commands. Type 'quit' to exit."
    putStrLn ""
    putStrLn (commandLook initialState)
    gameLoop initialState

