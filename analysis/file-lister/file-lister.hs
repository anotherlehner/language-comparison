module ListFiles where

import System.Directory (getCurrentDirectory, getDirectoryContents)
import System.IO (hPutStrLn, stderr)
import Control.Exception (catch, SomeException)
import Data.List (sort)

main :: IO ()
main = do
  putStrLn "--- Haskell Directory Contents ---"
  pathResult <- catch (Right <$> getCurrentDirectory) handleIoError
  either (logError "Failed to get current directory: ") listDirectory pathResult

listDirectory :: FilePath -> IO ()
listDirectory path = do
  putStrLn $ "Directory: " ++ path
  filesResult <- catch (Right <$> getDirectoryContents path) handleIoError
  either (logError "Failed to list contents: ") printFiles filesResult

printFiles :: [FilePath] -> IO ()
printFiles files = do
  mapM_ putStrLn (sort files)
  putStrLn "----------------------------------"

logError :: String -> String -> IO ()
logError prefix err = hPutStrLn stderr (prefix ++ err)

handleIoError :: SomeException -> IO (Either String a)
handleIoError e = return $ Left (show e)