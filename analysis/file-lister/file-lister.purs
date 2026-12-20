module ListFiles where

import Effect (Effect)
import Effect.Console as Console
import Data.Array as Array
import Data.Either (either)
import Data.Maybe (Maybe(..))
import Node.Encoding (Encoding(..))
import Node.FS.Sync as FS
import Node.Process as Process

main :: Effect Unit
main = do
  dir <- Process.cwd
  Console.log $ "--- Contents of Current Directory (" <> dir <> "): ---"
  result <- FS.readDir (FS.fileOrDirectory dir) (Just UTF8)
  either handleError handleSuccess result
  Console.log "------------------------------------"
  where
  handleError err = do
    Console.error $ "Error reading directory: " <> show err
    Process.exit 1

  handleSuccess files = 
    Array.traverse_ Console.log files