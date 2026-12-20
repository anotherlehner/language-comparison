module ListFiles where

import Effect (Effect)
import Effect.Aff (Aff, launchAff)
import Effect.Class (liftEffect)
import Effect.Console as Console
import Data.Array as Array
import Node.FS.Async as FS
import Node.FS.Error (Error)
import Node.Process as Process

main :: Effect Unit
main = launchAff do
  currentDir <- liftEffect Process.cwd

  liftEffect $ Console.log $ "--- Contents of Current Directory (" <> currentDir <> "): ---"

  readResult <- FS.readDir currentDir (Just FS.UTF8)

  case readResult of
    Left error -> handleError error
    Right contents -> handleSuccess contents

  liftEffect $ Console.log "------------------------------------"

  where
  handleSuccess :: Array String -> Aff Unit
  handleSuccess contents = Array.traverse_ (liftEffect <<< Console.log) contents

  handleError :: Error -> Aff Unit
  handleError error = do
    liftEffect $ Console.error $ "Error reading directory: " <> show error
    liftEffect $ Process.exit 1