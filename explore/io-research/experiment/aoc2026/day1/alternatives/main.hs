import Data.List (sortOn)
import Data.Ord (Down(..))
import qualified Data.Map.Strict as Map

main :: IO ()
main = do
  input <- getContents
  let counts = Map.fromListWith (+) [(read token :: Integer, 1 :: Integer) | token <- words input]
      ranked = sortOn (Down . snd) (Map.toList counts)
      productOfTopThree = product (map fst (take 3 ranked))
  print productOfTopThree
