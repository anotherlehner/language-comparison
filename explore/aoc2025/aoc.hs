import System.Directory (doesFileExist)
import System.Environment (getArgs)
import Text.Read (readMaybe)
import Control.Monad (foldM)
import Data.Functor ((<&>))

data Direction = L | R deriving (Show, Eq)
type Turn = (Direction, Int)
type State = (Int, Int) -- (scale, passedZero)

parseLine :: String -> Either String Turn
parseLine (d:n) = case d of
  'L' -> parseNum L n
  'R' -> parseNum R n
  _   -> Left $ "Invalid direction: " ++ [d]
parseLine [] = Left "Empty input line"

parseNum :: Direction -> String -> Either String Turn
parseNum dir s = case readMaybe s of
  Just num -> Right (dir, num)
  Nothing  -> Left $ "Could not parse number: " ++ s

loadFile :: FilePath -> IO (Maybe [Turn])
loadFile filePath = do
  exists <- doesFileExist filePath
  if not exists
    then putStrLn ("Error: File not found: " ++ filePath) >> return Nothing
    else readFile filePath <&> lines
      >>= either (\e -> putStrLn ("Error parsing file: " ++ e) >> return Nothing) (return . Just) . traverse parseLine

updateScale :: Int -> Direction -> Int -> Int
updateScale scale dir num = (`mod` 100) . (+100) . (\s -> case dir of L -> s - num; R -> s + num) $ scale

processTurn :: State -> Turn -> IO State
processTurn (scale, passedZero) (dir, num) = do
  putStrLn $ "  Direction: " ++ show dir ++ ", Value: " ++ show num
  let newScale = updateScale scale dir num
      newPassedZero = passedZero + fromEnum (newScale == 0)
  return (newScale, newPassedZero)

enterCombination :: [Turn] -> IO ()
enterCombination turns = do
  (finalScale, finalPassedZero) <- foldM processTurn (50, 0) turns
  putStrLn $ " Scale: " ++ show finalScale ++ ", passed zero: " ++ show finalPassedZero ++ " times."

main :: IO ()
main = do
  args <- getArgs
  let inputFilePath = if null args then "input.txt" else head args
  mResultList <- loadFile inputFilePath
  case mResultList of
    Just list@(_:_) -> enterCombination list
    _               -> putStrLn "No turns processed."