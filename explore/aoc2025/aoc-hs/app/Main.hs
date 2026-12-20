import System.Environment (getArgs)
import Text.Read (readMaybe)
import Control.Monad (foldM)

data Direction = L | R deriving (Show, Read)
type Turn = (Direction, Int)
type State = (Int, Int) -- (scale, passedZero)

parseLine :: String -> Maybe Turn
parseLine (d:n) = (,) <$> readMaybe [d] <*> readMaybe n
parseLine _     = Nothing

processTurn :: State -> Turn -> IO State
processTurn (scale, passedZero) (dir, num) = do
  putStrLn $ "  Direction: " ++ show dir ++ ", Value: " ++ show num
  let delta     = if dir == L then -num else num
      newScale  = (scale + delta) `mod` 100
      passed    = passedZero + if newScale == 0 then 1 else 0
  return (newScale, passed)

main :: IO ()
main = do
  args <- getArgs
  let path = if null args then "input.txt" else head args
  content <- readFile path
  
  case traverse parseLine (lines content) of
    Just turns@(_:_) -> do
      (finalScale, count) <- foldM processTurn (50, 0) turns
      putStrLn $ " Scale: " ++ show finalScale ++ ", passed zero: " ++ show count ++ " times."
    _ -> putStrLn "Error: Invalid file content or empty input."