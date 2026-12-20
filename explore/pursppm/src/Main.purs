module Main
  ( main
  ) where

import Prelude
import Data.Array (range)
import Data.String.Common (joinWith)
import Effect (Effect)
import Node.Encoding (Encoding(UTF8))
import Node.FS.Sync (writeTextFile)

width :: Int
width = 256

height :: Int
height = 256

maxColor :: Int
maxColor = 255

pixel :: Int -> Int -> String
pixel x y = show x <> " " <> show y <> " 128"

row :: Int -> String
row y = joinWith " " (map (\x -> pixel x y) (range 0 (width - 1)))

generatePPM :: String
generatePPM =
  let
    header = "P3\n" <> show width <> " " <> show height <> "\n" <> show maxColor <> "\n"
    body = joinWith "\n" (map row (range 0 (height - 1)))
  in
    header <> body <> "\n"

main :: Effect Unit
main = writeTextFile UTF8 "output.ppm" generatePPM
