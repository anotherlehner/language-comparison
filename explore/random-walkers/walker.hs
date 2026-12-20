module Main where

import Raylib.Core
  ( initWindow
  , windowShouldClose
  , closeWindow
  , setTargetFPS
  , beginDrawing
  , endDrawing
  , clearBackground
  )
import Raylib.Core.Shapes (drawRectangle)
import Raylib.Types (Color(Color))
import System.Random (randomRIO)

-- 1. Pure Haskell Walker state using logical grid coordinates
data Walker = Walker
  { wx :: Int
  , wy :: Int
  }

-- 2. Pick a random step (-1, 0, or 1) in logical grid space
stepWalker :: Walker -> IO Walker
stepWalker (Walker x y) = do
  dx <- randomRIO (-1, 1)
  dy <- randomRIO (-1, 1)
  pure $ Walker (x + dx) (y + dy)

-- 3. Define retro color palette
darkGrey :: Color
darkGrey = Color 30 30 30 255

reddish :: Color
reddish = Color 230 70 70 255

-- 4. Scale factor for retro pixel size
pixelSize :: Int
pixelSize = 4

-- 5. Render entire trail as scaled rectangles
drawTrail :: [Walker] -> IO ()
drawTrail trail = mapM_ drawStep trail
  where
    drawStep (Walker x y) =
      let screenX = x * pixelSize
          screenY = y * pixelSize
      in drawRectangle screenX screenY pixelSize pixelSize reddish

-- 6. Main loop re-rendering all points each frame
mainLoop :: Walker -> [Walker] -> IO ()
mainLoop currentWalker trail = do
  shouldClose <- windowShouldClose
  if shouldClose
    then pure ()
    else do
      nextWalker <- stepWalker currentWalker
      let nextTrail = nextWalker : trail

      beginDrawing
      clearBackground darkGrey
      drawTrail nextTrail
      endDrawing

      mainLoop nextWalker nextTrail

main :: IO ()
main = do
  let windowWidth = 800
      windowHeight = 600

  window <- initWindow windowWidth windowHeight "Nature of Code: Retro Random Walker"
  setTargetFPS 60

  -- Center walker using logical grid coordinates (window size / pixel size)
  let gridWidth = windowWidth `div` pixelSize
      gridHeight = windowHeight `div` pixelSize
      startWalker = Walker (gridWidth `div` 2) (gridHeight `div` 2)

  mainLoop startWalker [startWalker]

  closeWindow (Just window)