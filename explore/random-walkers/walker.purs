module Main where

import Prelude
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Effect.Random (randomRange)
import Graphics.Canvas as Canvas
import Web.HTML (window)
import Web.HTML.Window (requestAnimationFrame)

type Walker = { x :: Number, y :: Number }

drawWalker :: Canvas.Context2D -> Walker -> Effect Unit
drawWalker ctx w = do
  Canvas.setFillStyle ctx "#333333"
  Canvas.fillRect ctx { x: w.x, y: w.y, width: 2.0, height: 2.0 }

stepWalker :: Walker -> Effect Walker
stepWalker w = do
  dx <- randomRange (-2.0) 2.0
  dy <- randomRange (-2.0) 2.0
  pure { x: w.x + dx, y: w.y + dy }

loop :: Canvas.Context2D -> Walker -> Effect Unit
loop ctx walker = do
  drawWalker ctx walker
  nextWalker <- stepWalker walker
  w <- window
  _ <- requestAnimationFrame (loop ctx nextWalker) w
  pure unit

main :: Effect Unit
main = do
  mcanvas <- Canvas.getCanvasElementById "canvas"
  case mcanvas of
    Just canvas -> do
      ctx <- Canvas.getContext2D canvas
      loop ctx { x: 200.0, y: 200.0 }
    Nothing -> pure unit

