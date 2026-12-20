-- ratherdo.hs

module Main where
import Data.List (group, sort)

techs = ["java", "javascript", "typescript"]

showRank :: (Int,String) -> String
showRank (a, b) = "(" ++ (show a) ++ "," ++ b ++ ")"

promptPair :: (String,String) -> IO String
promptPair (a, b) = do
  putStr $ "(1) " ++ a ++ " or (2) " ++ b ++ "? "
  getLine

pairsList :: [String] -> [(String,String)]
pairsList ts = [(a,b) | a <- (init ts), b <- (tail ts), a /= b]

askAbout :: [(String,String)] -> IO [String]
askAbout ps = do
  sequence . map promptPair $ ps

combine :: (String, (String,String)) -> (String,String,String)
combine (a,(b,c)) = (a,b,c)

printRanks :: [(Int,String)] -> IO ()
printRanks = putStrLn . unlines . map showRank

extractVotes :: [(String,String,String)] -> [String]
extractVotes cache =
  foldl (\acc (a,b,c) -> (if a == "1" then b else c):acc) [] cache

collectVotes :: [String] -> [(Int,String)]
collectVotes votes =
  map (\l -> (length l, head l)) . group . sort $ votes

main :: IO ()
main = do
  let plist = pairsList techs
  responses <- askAbout plist
  let cache = map combine (zip responses plist)
  putStrLn "\nRanked by votes:"
  printRanks . reverse . sort . collectVotes . extractVotes $ cache
