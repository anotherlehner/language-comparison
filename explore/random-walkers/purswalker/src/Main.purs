module Main where

import Prelude

import Effect (Effect)
import Effect.Console (log)
import Effect.Uncurried (EffectFn1, EffectFn3, mkEffectFn1, runEffectFn3)

foreign import data P5Sketch :: Type

-- FFI imports
foreign import newP5Impl :: EffectFn1 P5Sketch Unit -> Effect P5Sketch
foreign import setSetupImpl :: P5Sketch -> EffectFn1 P5Sketch Unit -> Effect Unit
foreign import createCanvasImpl :: EffectFn3 P5Sketch Number Number Unit
foreign import backgroundImpl :: EffectFn3 P5Sketch Number Number Unit

-- Safe PureScript helpers wrapping uncurried FFI calls
createCanvas :: P5Sketch -> Number -> Number -> Effect Unit
createCanvas p w h = runEffectFn3 createCanvasImpl p w h

background :: P5Sketch -> Number -> Number -> Effect Unit
background p color alpha = runEffectFn3 backgroundImpl p color alpha

-- Sketch Logic
mySetup :: P5Sketch -> Effect Unit
mySetup p = do
  log "Setting up canvas..."
  createCanvas p 200.0 200.0
  background p 200.0 255.0

myCallback :: P5Sketch -> Effect Unit
myCallback p = do
  log "myCallback called"
  setSetupImpl p (mkEffectFn1 mySetup)

main :: Effect Unit
main = do
  log "🍝"
  _ <- newP5Impl (mkEffectFn1 myCallback)
  log "done"